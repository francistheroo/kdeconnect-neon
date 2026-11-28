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
        implicitWidth: Kirigami.Units.iconSizes.huge
        implicitHeight: Kirigami.Units.iconSizes.huge

        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Kirigami.Units.gridUnit
    }

    Kirigami.Heading {
        text: i18nc("@title", "Welcome to Ubuntu Connect")
        horizontalAlignment: Qt.AlignHCenter

        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.largeSpacing
    }

    Controls.Label {
        text: i18nc("@info", "Connect your phone and other devices to Ubuntu Connect.")
        horizontalAlignment: Qt.AlignHCenter
        wrapMode: Text.WordWrap

        Layout.fillWidth: true
        Layout.topMargin: Kirigami.Units.largeSpacing
    }

    FormCard.FormHeader {
        title: i18nc("@title:context", "KDE Connect Android App")

        Layout.topMargin: Kirigami.Units.gridUnit
    }

    FormCard.FormCard {
        FormCard.FormButtonDelegate {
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
        FormCard.FormButtonDelegate {
            text: i18n("Apple Store")
            onClicked: Qt.openUrlExternally("https://apps.apple.com/us/app/kde-connect/id1580245991")
        }
    }
}
