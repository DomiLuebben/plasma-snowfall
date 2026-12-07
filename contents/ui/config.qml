/*
 *  SPDX-FileCopyrightText: 2026 Domi
 *  SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQControls

Kirigami.FormLayout {
    id: root

    property alias cfg_Image: imagePathField.text
    property alias cfg_FillMode: fillModeCombo.currentValue
    property alias cfg_FlakeCount: flakeCountSpin.value
    property alias cfg_FallSpeed: fallSpeedSlider.value
    property alias cfg_WindStrength: windSlider.value
    property alias cfg_FlakeOpacity: opacitySlider.value
    property alias cfg_SnowColor: snowColorBtn.color
    property alias cfg_EnableAccumulation: enableAccumCheck.checked
    property alias cfg_MaxPileHeight: maxPileSpin.value
    property alias cfg_AccumulationSpeed: accumSpeedSlider.value
    property alias cfg_EnableDockPile: enableDockPileCheck.checked
    property alias cfg_DockOffsetBottom: dockOffsetSpin.value
    property alias cfg_DockWidthPercent: dockWidthSpin.value

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Hintergrundbild"
    }

    RowLayout {
        Kirigami.FormData.label: "Bilddatei:"
        Layout.fillWidth: true

        QQC2.TextField {
            id: imagePathField
            Layout.fillWidth: true
            placeholderText: "/pfad/zum/wallpaper.jpg"
        }

        QQC2.Button {
            text: "Auswählen…"
            icon.name: "document-open"
            onClicked: fileDialog.open()
        }
    }

    QQC2.ComboBox {
        id: fillModeCombo
        Kirigami.FormData.label: "Skalierung:"
        textRole: "text"
        valueRole: "value"
        model: [
            { text: "Skaliert & zugeschnitten (Crop)", value: Image.PreserveAspectCrop },
            { text: "Skaliert (Fit)", value: Image.PreserveAspectFit },
            { text: "Gestreckt (Stretch)", value: Image.Stretch },
            { text: "Gekachelt (Tile)", value: Image.Tile },
            { text: "Zentriert (Pad)", value: Image.Pad }
        ]
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Schneefall"
    }

    QQC2.SpinBox {
        id: flakeCountSpin
        Kirigami.FormData.label: "Schneeflocken:"
        from: 10
        to: 500
        stepSize: 10
    }

    RowLayout {
        Kirigami.FormData.label: "Fallgeschwindigkeit:"
        QQC2.Slider {
            id: fallSpeedSlider
            from: 0.2
            to: 3.0
            stepSize: 0.1
        }
        QQC2.Label {
            text: fallSpeedSlider.value.toFixed(1) + "×"
            Layout.minimumWidth: 36
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Windstärke:"
        QQC2.Slider {
            id: windSlider
            from: -1.5
            to: 1.5
            stepSize: 0.05
        }
        QQC2.Label {
            text: windSlider.value.toFixed(2)
            Layout.minimumWidth: 42
        }
    }

    RowLayout {
        Kirigami.FormData.label: "Deckkraft:"
        QQC2.Slider {
            id: opacitySlider
            from: 0.1
            to: 1.0
            stepSize: 0.05
        }
        QQC2.Label {
            text: Math.round(opacitySlider.value * 100) + "%"
            Layout.minimumWidth: 42
        }
    }

    KQControls.ColorButton {
        id: snowColorBtn
        Kirigami.FormData.label: "Schneefarbe:"
        showAlphaChannel: false
    }

    Kirigami.Separator {
        Kirigami.FormData.isSection: true
        Kirigami.FormData.label: "Schnee-Anhäufung & Dock"
    }

    QQC2.CheckBox {
        id: enableAccumCheck
        Kirigami.FormData.label: "Schneedecke:"
        text: "Schnee am unteren Rand auftürmen"
    }

    QQC2.SpinBox {
        id: maxPileSpin
        Kirigami.FormData.label: "Max. Schneehöhe (px):"
        enabled: enableAccumCheck.checked
        from: 4
        to: 150
        stepSize: 2
    }

    RowLayout {
        Kirigami.FormData.label: "Wachstumsrate:"
        enabled: enableAccumCheck.checked
        QQC2.Slider {
            id: accumSpeedSlider
            from: 0.2
            to: 4.0
            stepSize: 0.1
        }
        QQC2.Label {
            text: accumSpeedSlider.value.toFixed(1) + "×"
            Layout.minimumWidth: 36
        }
    }

    QQC2.CheckBox {
        id: enableDockPileCheck
        Kirigami.FormData.label: "Dock-Schnee:"
        enabled: enableAccumCheck.checked
        text: "Schnee auf Höhe der Dock-Oberkante auftürmen"
    }

    QQC2.SpinBox {
        id: dockOffsetSpin
        Kirigami.FormData.label: "Dock-Höhe ab unten (px):"
        enabled: enableAccumCheck.checked && enableDockPileCheck.checked
        from: 10
        to: 300
        stepSize: 2
    }

    QQC2.SpinBox {
        id: dockWidthSpin
        Kirigami.FormData.label: "Dock-Breite (%):"
        enabled: enableAccumCheck.checked && enableDockPileCheck.checked
        from: 10
        to: 100
        stepSize: 2
    }

    FileDialog {
        id: fileDialog
        title: "Wallpaper-Bild auswählen"
        nameFilters: ["Bilder (*.png *.jpg *.jpeg *.webp *.bmp)", "Alle Dateien (*)"]
        onAccepted: {
            var p = selectedFile.toString();
            if (p.startsWith("file://"))
                p = p.substring(7);
            imagePathField.text = p;
        }
    }
}
