/*
 *  SPDX-FileCopyrightText: 2026 Domi
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    readonly property string configuredImage: root.configuration.Image ?? "/home/domi/Bilder/wallpaper_gemini4.jpg"
    readonly property int configuredFillMode: root.configuration.FillMode ?? Image.PreserveAspectCrop
    readonly property int flakeCount: Math.max(10, Math.min(500, root.configuration.FlakeCount ?? 140))
    readonly property real fallSpeed: Math.max(0.1, root.configuration.FallSpeed ?? 1.0)
    readonly property real windStrength: root.configuration.WindStrength ?? 0.35
    readonly property real flakeOpacity: Math.max(0.05, Math.min(1.0, root.configuration.FlakeOpacity ?? 0.82))
    readonly property color snowColor: root.configuration.SnowColor ?? "#ffffff"

    readonly property bool enableAccumulation: root.configuration.EnableAccumulation ?? false
    readonly property int maxPileHeight: Math.max(4, root.configuration.MaxPileHeight ?? 36)
    readonly property real accumulationSpeed: Math.max(0.1, root.configuration.AccumulationSpeed ?? 1.0)

    readonly property bool enableDockPile: root.configuration.EnableDockPile ?? false
    readonly property int dockOffsetBottom: Math.max(0, root.configuration.DockOffsetBottom ?? 76)
    readonly property int dockWidthPercent: Math.max(10, Math.min(100, root.configuration.DockWidthPercent ?? 62))

    function resolvedImageUrl(path) {
        if (!path || path.length === 0)
            return "";
        if (path.startsWith("file://") || path.startsWith("http://") || path.startsWith("https://") || path.startsWith("qrc:/"))
            return path;
        return "file://" + path;
    }

    // Fallback winter night background if no image is selected
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0b1320" }
            GradientStop { position: 1.0; color: "#1a273b" }
        }
    }

    Image {
        id: bgImage
        anchors.fill: parent
        source: root.resolvedImageUrl(root.configuredImage)
        fillMode: root.configuredFillMode
        asynchronous: true
        smooth: true
        cache: true
    }

    Canvas {
        id: snowCanvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative

        property var flakes: []
        property var bottomBins: []
        property var dockBins: []
        property int bottomBinCount: 120
        property int dockBinCount: 80
        property real elapsed: 0.0
        property int frameCounter: 0

        function randomFlake(startAtTop) {
            var w = Math.max(1, width);
            var h = Math.max(1, height);
            var layerRoll = Math.random();
            var layer = layerRoll < 0.45 ? 0 : (layerRoll < 0.82 ? 1 : 2);
            var radius = layer === 0 ? (1.0 + Math.random() * 1.1)
                       : layer === 1 ? (1.8 + Math.random() * 1.4)
                       :               (2.8 + Math.random() * 1.8);
            var baseSpeed = layer === 0 ? (28 + Math.random() * 20)
                          : layer === 1 ? (48 + Math.random() * 28)
                          :               (72 + Math.random() * 38);
            var alpha = layer === 0 ? (0.35 + Math.random() * 0.25)
                      : layer === 1 ? (0.55 + Math.random() * 0.25)
                      :               (0.75 + Math.random() * 0.25);

            return {
                x: Math.random() * w,
                y: startAtTop ? (-10 - Math.random() * 60) : (Math.random() * h),
                r: radius,
                vy: baseSpeed,
                vxBase: (Math.random() - 0.5) * 14,
                phase: Math.random() * Math.PI * 2,
                freq: 0.6 + Math.random() * 1.4,
                amp: 8 + Math.random() * 18,
                layer: layer,
                alpha: alpha
            };
        }

        function initBins() {
            var b = [];
            for (var i = 0; i < bottomBinCount; i++)
                b.push(0.0);
            bottomBins = b;

            var d = [];
            for (var j = 0; j < dockBinCount; j++)
                d.push(0.0);
            dockBins = d;
        }

        function syncFlakeCount() {
            var target = root.flakeCount;
            var list = flakes;
            if (!list)
                list = [];
            while (list.length < target)
                list.push(randomFlake(false));
            if (list.length > target)
                list.length = target;
            flakes = list;
        }

        function depositSnow(bins, normX, amount, maxH) {
            var n = bins.length;
            if (n === 0)
                return;
            var idx = Math.floor(normX * n);
            if (idx < 0) idx = 0;
            if (idx >= n) idx = n - 1;

            var weights = [0.2, 0.55, 1.0, 0.55, 0.2];
            for (var k = -2; k <= 2; k++) {
                var j = idx + k;
                if (j >= 0 && j < n) {
                    var edgeTaper = 1.0;
                    // Gentle taper at the very ends of a bin array (useful for dock edges)
                    if (j < 3) edgeTaper = (j + 1) / 4.0;
                    else if (j > n - 4) edgeTaper = (n - j) / 4.0;
                    bins[j] = Math.min(maxH * edgeTaper, bins[j] + amount * weights[k + 2]);
                }
            }
        }

        function smoothBins(bins, maxH) {
            var n = bins.length;
            if (n < 3) return;
            var next = new Array(n);
            for (var i = 0; i < n; i++) {
                var left = i > 0 ? bins[i - 1] : bins[i];
                var right = i < n - 1 ? bins[i + 1] : bins[i];
                var v = left * 0.16 + bins[i] * 0.68 + right * 0.16;
                // Subtle natural settling
                if (v > maxH * 0.92)
                    v -= 0.015;
                next[i] = Math.max(0, v);
            }
            for (var j = 0; j < n; j++)
                bins[j] = next[j];
        }

        function stepSimulation(dt) {
            if (width <= 0 || height <= 0)
                return;
            if (!bottomBins || bottomBins.length !== bottomBinCount)
                initBins();
            if (!flakes || flakes.length !== root.flakeCount)
                syncFlakeCount();

            elapsed += dt;
            frameCounter++;

            var w = width;
            var h = height;
            var gust = Math.sin(elapsed * 0.35) * 14 * root.windStrength;
            var wind = root.windStrength * 28 + gust;

            var dockW = w * (root.dockWidthPercent / 100.0);
            var dockLeft = (w - dockW) * 0.5;
            var dockRight = dockLeft + dockW;
            var dockTopY = h - root.dockOffsetBottom;
            var maxDockH = Math.max(4, root.maxPileHeight * 0.72);

            for (var i = 0; i < flakes.length; i++) {
                var f = flakes[i];
                var sway = Math.sin(elapsed * f.freq + f.phase) * f.amp;
                f.y += f.vy * root.fallSpeed * dt;
                f.x += (wind * (0.5 + f.layer * 0.35) + f.vxBase + sway * 0.45) * dt;

                // Wrap horizontally
                if (f.x < -12) f.x = w + 10;
                else if (f.x > w + 12) f.x = -10;

                // Check dock top-edge accumulation
                if (root.enableAccumulation && root.enableDockPile && dockTopY > 20 && dockTopY < h - 5) {
                    if (f.x >= dockLeft && f.x <= dockRight) {
                        var dNorm = (f.x - dockLeft) / dockW;
                        var dIdx = Math.min(dockBinCount - 1, Math.max(0, Math.floor(dNorm * dockBinCount)));
                        var dSurfaceY = dockTopY - dockBins[dIdx];
                        if (f.y >= dSurfaceY && f.y <= dockTopY + 5 && f.layer >= 1) {
                            // 45% of mid/near flakes stick to the dock, the rest fall past
                            if (Math.random() < 0.45) {
                                depositSnow(dockBins, dNorm, (0.28 + f.r * 0.14) * root.accumulationSpeed, maxDockH);
                                flakes[i] = randomFlake(true);
                                continue;
                            }
                        }
                    }
                }

                // Check bottom screen accumulation
                if (root.enableAccumulation) {
                    var bNorm = Math.min(0.9999, Math.max(0.0, f.x / w));
                    var bIdx = Math.min(bottomBinCount - 1, Math.max(0, Math.floor(bNorm * bottomBinCount)));
                    var bSurfaceY = h - bottomBins[bIdx];
                    if (f.y >= bSurfaceY) {
                        depositSnow(bottomBins, bNorm, (0.30 + f.r * 0.15) * root.accumulationSpeed, root.maxPileHeight);
                        flakes[i] = randomFlake(true);
                        continue;
                    }
                }

                if (f.y > h + 12) {
                    flakes[i] = randomFlake(true);
                }
            }

            if (root.enableAccumulation && frameCounter % 4 === 0) {
                smoothBins(bottomBins, root.maxPileHeight);
                if (root.enableDockPile)
                    smoothBins(dockBins, maxDockH);
            }
        }

        function drawSnowDrift(ctx, bins, startX, spanW, baseY, maxH, alphaScale) {
            var n = bins.length;
            if (n < 2) return;

            var hasSnow = false;
            for (var k = 0; k < n; k++) {
                if (bins[k] > 0.3) {
                    hasSnow = true;
                    break;
                }
            }
            if (!hasSnow) return;

            var step = spanW / (n - 1);
            ctx.beginPath();
            ctx.moveTo(startX, baseY);
            ctx.lineTo(startX, baseY - bins[0]);

            for (var i = 0; i < n - 1; i++) {
                var x1 = startX + i * step;
                var y1 = baseY - bins[i];
                var x2 = startX + (i + 1) * step;
                var y2 = baseY - bins[i + 1];
                var midX = (x1 + x2) * 0.5;
                var midY = (y1 + y2) * 0.5;
                ctx.quadraticCurveTo(x1, y1, midX, midY);
            }

            ctx.lineTo(startX + spanW, baseY - bins[n - 1]);
            ctx.lineTo(startX + spanW, baseY);
            ctx.closePath();

            var grad = ctx.createLinearGradient(0, baseY - maxH, 0, baseY);
            grad.addColorStop(0.0, Qt.rgba(root.snowColor.r, root.snowColor.g, root.snowColor.b, 0.94 * alphaScale));
            grad.addColorStop(0.65, Qt.rgba(0.90, 0.95, 1.0, 0.88 * alphaScale));
            grad.addColorStop(1.0, Qt.rgba(0.82, 0.90, 0.98, 0.80 * alphaScale));
            ctx.fillStyle = grad;
            ctx.fill();
        }

        Component.onCompleted: {
            initBins();
            syncFlakeCount();
        }

        onWidthChanged: syncFlakeCount()
        onHeightChanged: syncFlakeCount()

        Connections {
            target: root
            function onFlakeCountChanged() {
                snowCanvas.syncFlakeCount();
            }
        }

        FrameAnimation {
            id: anim
            running: true
            onTriggered: {
                var dt = Math.min(0.05, Math.max(0.001, frameTime));
                snowCanvas.stepSimulation(dt);
                snowCanvas.requestPaint();
            }
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);

            var c = root.snowColor;

            // Draw snowdrifts first so foreground flakes can drift in front
            if (root.enableAccumulation) {
                if (root.enableDockPile) {
                    var dockW = width * (root.dockWidthPercent / 100.0);
                    var dockLeft = (width - dockW) * 0.5;
                    var dockTopY = height - root.dockOffsetBottom;
                    var maxDockH = Math.max(4, root.maxPileHeight * 0.72);
                    drawSnowDrift(ctx, dockBins, dockLeft, dockW, dockTopY + 3, maxDockH, 0.92);
                }
                drawSnowDrift(ctx, bottomBins, 0, width, height, root.maxPileHeight, 0.95);
            }

            // Draw snowflakes
            for (var i = 0; i < flakes.length; i++) {
                var f = flakes[i];
                var a = Math.min(1.0, f.alpha * root.flakeOpacity);

                if (f.layer === 2) {
                    // Soft outer glow for close flakes
                    ctx.fillStyle = Qt.rgba(c.r, c.g, c.b, a * 0.28);
                    ctx.beginPath();
                    ctx.arc(f.x, f.y, f.r * 1.65, 0, Math.PI * 2);
                    ctx.fill();
                }

                ctx.fillStyle = Qt.rgba(c.r, c.g, c.b, a);
                ctx.beginPath();
                ctx.arc(f.x, f.y, f.r, 0, Math.PI * 2);
                ctx.fill();
            }
        }
    }
}
