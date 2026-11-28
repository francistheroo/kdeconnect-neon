/*
 * SPDX-FileCopyrightText: 2024 Darshan Phaldesai <dev.darshanphaldesai@gmail.org>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

FormCard.FormCardPage {
    id: root
    palette.window: "#080d1d"
    palette.windowText: "#edf5ff"
    palette.base: "#0d1628"
    palette.alternateBase: "#111d33"
    palette.text: "#edf5ff"
    palette.button: "#14213a"
    palette.buttonText: "#edf5ff"
    palette.highlight: "#123b55"
    palette.highlightedText: "#ffffff"
    palette.link: "#39dcff"
    palette.placeholderText: "#8295b2"
    background: Rectangle {
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#080d1d" }
            GradientStop { position: 0.55; color: "#11152e" }
            GradientStop { position: 1.0; color: "#080b18" }
        }
        Rectangle {
            width: parent.width * 0.65
            height: width
            radius: width / 2
            x: parent.width * 0.48
            y: -height * 0.62
            color: "#5034d8"
            opacity: 0.10
        }
    }


    Kirigami.Icon {
        source: "kdeconnect"
        color: "#39dcff"
        implicitWidth: Kirigami.Units.iconSizes.huge
        implicitHeight: Kirigami.Units.iconSizes.huge

        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Kirigami.Units.gridUnit
    }

    Kirigami.Heading {
        text: i18nc("@title", "Welcome to Ubuntu Connect")
        horizontalAlignment: Qt.AlignHCenter
        color: "#f3f7ff"

        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.largeSpacing
    }

    Controls.Label {
        text: i18nc("@info", "Connect your phone and other devices to Ubuntu Connect.")
        horizontalAlignment: Qt.AlignHCenter
        color: "#b9c9e2"
        wrapMode: Text.WordWrap

        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.largeSpacing
    }

    FormCard.FormHeader {
        title: i18nc("@title:context", "KDE Connect Android App")

        Layout.topMargin: Kirigami.Units.gridUnit
    }

    FormCard.FormCard {
        palette.window: "#101a30"
        palette.base: "#101a30"
        palette.text: "#edf5ff"
        background: Rectangle {
            radius: 12
            color: "#101a30"
            border.color: "#2b4267"
        }
        FormCard.FormButtonDelegate {
            palette.button: "#101a30"
            palette.buttonText: "#edf5ff"
            text: i18nc("Android Application Store", "F-Droid")
            onClicked: Qt.openUrlExternally("https://f-droid.org/repository/browse/?fdid=org.kde.kdeconnect_tp")
        }

        FormCard.FormDelegateSeparator {}

        FormCard.FormButtonDelegate {
            text: i18nc("Android Application Store", "Play Store")
            onClicked: Qt.openUrlExternally("https://play.google.com/store/apps/details?id=org.kde.kdeconnect_tp")
        }
    }

    FormCard.FormHeader {
        title: i18nc("@title:context", "KDE Connect iOS App")
    }

    FormCard.FormCard {
        palette.window: "#101a30"
        palette.base: "#101a30"
        palette.text: "#edf5ff"
        background: Rectangle {
            radius: 12
            color: "#101a30"
            border.color: "#2b4267"
        }
        FormCard.FormButtonDelegate {
            palette.button: "#101a30"
            palette.buttonText: "#edf5ff"
            text: i18n("Apple Store")
            onClicked: Qt.openUrlExternally("https://apps.apple.com/us/app/kde-connect/id1580245991")
        }
    }
}
