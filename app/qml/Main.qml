/*
 * SPDX-FileCopyrightText: 2015 Aleix Pol Gonzalez <aleixpol@kde.org>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kdeconnect
import org.kde.config as KConfig

Kirigami.ApplicationWindow {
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
    // Ubuntu Connect neon workspace background.
    background: Rectangle {
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#070b18" }
            GradientStop { position: 0.52; color: "#10132b" }
            GradientStop { position: 1.0; color: "#080d1c" }
        }
        Rectangle {
            width: parent.width * 0.42
            height: width
            radius: width / 2
            x: parent.width * 0.58
            y: -height * 0.55
            color: "#1827b8"
            opacity: 0.10
        }
        Rectangle {
            width: parent.width * 0.34
            height: width
            radius: width / 2
            x: -width * 0.48
            y: parent.height * 0.58
            color: "#00c8ff"
            opacity: 0.08
        }
    }
    property int columnWidth: Kirigami.Units.gridUnit * 13
    minimumWidth: Kirigami.Units.gridUnit * 15
    minimumHeight: Kirigami.Units.gridUnit * 15
    wideScreen: width > columnWidth * 5
    pageStack.globalToolBar.canContainHandles: true
    pageStack.globalToolBar.showNavigationButtons: applicationWindow().pageStack.currentIndex > 0 ? Kirigami.ApplicationHeaderStyle.ShowBackButton : 0

    KConfig.WindowStateSaver {
        configGroupName: "MainWindow"
    }

    Component {
        id: deviceComp
        DevicePage {}
    }

    function openDevice(deviceId, pluginConfig) {
        pageStack.clear();
        let device = devicesModel.deviceForId(deviceId);
        if (!device) {
            console.warn("Could not find", deviceId);
            return;
        }
        let devicePage = pageStack.push(deviceComp, {
            currentDevice: device
        });

        if (pluginConfig) {
            let settingsPage = devicePage.openSettings();
            settingsPage.openConfiguration(pluginConfig, pluginConfig)
        }
    }

    DevicesModel {
        id: devicesModel
    }

    globalDrawer: Kirigami.OverlayDrawer {
        id: drawer
        edge: Qt.application.layoutDirection === Qt.RightToLeft ? Qt.RightEdge : Qt.LeftEdge
        modal: Kirigami.Settings.isMobile || (applicationWindow().width < Kirigami.Units.gridUnit * 50 && !collapsed) // Only modal when not collapsed, otherwise collapsed won't show.
        width: Kirigami.Units.gridUnit * 16
        onModalChanged: drawerOpen = !modal

        Behavior on width {
            NumberAnimation {
                duration: Kirigami.Units.longDuration
                easing.type: Easing.InOutQuad
            }
        }
        Kirigami.Theme.colorSet: Kirigami.Theme.Window
        background: Rectangle {
            color: "#0b1224"
            border.color: "#263b62"
            border.width: 1
        }

        handleClosedIcon.source: modal ? null : "sidebar-expand-left"
        handleOpenIcon.source: modal ? null : "sidebar-collapse-left"
        handleVisible: modal

        leftPadding: 0
        rightPadding: 0
        topPadding: 0
        bottomPadding: 0

        contentItem: ColumnLayout {
            spacing: 0
            QQC2.ToolBar {
                Layout.fillWidth: true
                Layout.preferredHeight: pageStack.globalToolBar.preferredHeight
                palette.window: "#0b1224"
                palette.windowText: "#edf5ff"
                palette.button: "#14213a"
                palette.buttonText: "#edf5ff"
                background: Rectangle {
                    color: "#0b1224"
                    border.color: "#263b62"
                    border.width: 1
                }

                contentItem: RowLayout {
                    spacing: 0

                    Kirigami.Heading {
                        text: i18nd("kdeconnect-app", "Devices")
                        color: "#edf5ff"
                        elide: Qt.ElideRight

                        Layout.fillWidth: true
                        Layout.leftMargin: Kirigami.Units.largeSpacing
                    }

                    QQC2.ToolButton {
                        palette.button: "#14213a"
                        palette.buttonText: "#edf5ff"
                        background: Rectangle {
                            radius: 8
                            color: parent.down ? "#16405a" : (parent.hovered ? "#183653" : "#14213a")
                            border.color: parent.hovered ? "#39dcff" : "#30466b"
                        }
                        text: i18nc("@action:button", "Refresh")
                        icon.name: 'view-refresh-symbolic'
                        display: QQC2.AbstractButton.IconOnly
                        Accessible.name: i18nc("@action:button accessible", "Refresh Devices")

                        QQC2.ToolTip.text: text
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QQC2.ToolTip.visible: hovered

                        Keys.onDownPressed: event => {
                            devices.currentIndex = 0;
                            event.accepted = false // Pass to KeyNavigation.down
                        }
                        KeyNavigation.down: devices

                        onClicked: {
                            //refresh
                            DaemonDbusInterface.forceOnNetworkChange();
                        }
                    }
                }
            }
            QQC2.ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                ListView {
                    id: devices
                    Layout.fillWidth: true
                    clip: true
                    activeFocusOnTab: true
                    keyNavigationEnabled: true
                    Accessible.role: Accessible.List

                    section {
                        property: "status"
                        delegate: Kirigami.ListSectionHeader {
                            width: ListView.view.width
                            color: "#66dfff"
                            background: Rectangle { color: "#101a30" }
                            text: switch (parseInt(section)) {
                            case DevicesModel.Paired:
                                return i18nd("kdeconnect-app", "Remembered");
                            case DevicesModel.Reachable:
                                return i18nd("kdeconnect-app", "Available");
                            case (DevicesModel.Reachable | DevicesModel.Paired):
                                return i18nd("kdeconnect-app", "Connected");
                            }
                        }
                    }
                    Kirigami.PlaceholderMessage {
                        text: i18nd("kdeconnect-app", "No devices found")
                        icon.color: "#39dcff"
                        icon.name: 'edit-none-symbolic'
                        anchors.centerIn: parent
                        width: parent.width - (Kirigami.Units.largeSpacing * 4)
                        visible: devices.count === 0
                    }
                    model: DevicesSortProxyModel {
                        sourceModel: devicesModel
                    }
                    delegate: QQC2.ItemDelegate {
                        id: delegate
                        palette.window: "#0b1224"
                        palette.windowText: "#edf5ff"
                        palette.text: "#edf5ff"
                        palette.button: "#101a30"
                        palette.buttonText: "#edf5ff"
                        palette.highlight: "#123b55"
                        palette.highlightedText: "#ffffff"
                        background: Rectangle {
                            radius: 10
                            color: delegate.highlighted ? "#12344d" : (delegate.hovered ? "#142943" : "#0e172a")
                            border.width: delegate.highlighted || delegate.hovered ? 1 : 0
                            border.color: delegate.highlighted ? "#39dcff" : "#273b5c"
                        }
                        icon.name: iconName
                        text: Kirigami.MnemonicData.richTextLabel
                        Accessible.name: Kirigami.MnemonicData.plainTextLabel ?? model.name // fallback needed for KF < 6.12
                        width: ListView.view.width
                        highlighted: (pageStack.items[0] as DevicePage)?.currentDevice === device
                        Accessible.role: Accessible.PageTab
                        Accessible.description: toolTip

                        Kirigami.MnemonicData.enabled: enabled && visible
                        Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.MenuItem
                        Kirigami.MnemonicData.label: model.name

                        Shortcut {
                            sequence: delegate.Kirigami.MnemonicData.sequence
                            onActivated: clicked()
                        }

                        contentItem: Kirigami.IconTitleSubtitle {
                            title: delegate.text
                            subtitle: toolTip
                            selected: delegate.highlighted
                            icon: icon.fromControlsIcon(delegate.icon)
                        }

                        onClicked: {
                            pageStack.clear();
                            pageStack.push(deviceComp, {
                                currentDevice: device
                            });
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
                Layout.fillWidth: true
            }

            QQC2.ToolBar {
                Layout.fillWidth: true
                Layout.preferredHeight: pageStack.globalToolBar.preferredHeight
                position: QQC2.ToolBar.Footer
                palette.window: "#0b1224"
                palette.windowText: "#edf5ff"
                palette.button: "#14213a"
                palette.buttonText: "#edf5ff"
                background: Rectangle {
                    color: "#0b1224"
                    border.color: "#263b62"
                    border.width: 1
                }

                contentItem: RowLayout {
                    spacing: Kirigami.Units.smallSpacing
                    QQC2.Label {
                        color: "#a9bdd8"
                        text: announcedNameProperty.value
                        elide: Qt.ElideRight

                        Layout.fillWidth: true
                        Layout.leftMargin: Kirigami.Units.largeSpacing

                        DBusProperty {
                            id: announcedNameProperty
                            object: DaemonDbusInterface
                            read: "announcedName"
                            defaultValue: ""
                        }
                    }

                    QQC2.ToolButton {
                        palette.button: "#14213a"
                        palette.buttonText: "#edf5ff"
                        background: Rectangle {
                            radius: 8
                            color: parent.down ? "#16405a" : (parent.hovered ? "#183653" : "#14213a")
                            border.color: parent.hovered ? "#39dcff" : "#30466b"
                        }
                        text: i18nc("@action:button", "Settings")
                        icon.name: "settings-configure"
                        display: QQC2.AbstractButton.IconOnly

                        QQC2.ToolTip.text: text
                        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        QQC2.ToolTip.visible: hovered

                        Keys.onUpPressed: event => {
                            devices.currentIndex = devices.count-1;
                            event.accepted = false; // Pass to KeyNavigation.up
                        }
                        KeyNavigation.up: devices

                        onClicked: pageStack.pushDialogLayer(Qt.resolvedUrl("Settings.qml"), {}, {
                            title: i18n("Settings")
                        })
                    }
                }
            }
        }
    }

    contextDrawer: Kirigami.ContextDrawer {
        id: contextDrawer
    }

    pageStack.initialPage: Qt.resolvedUrl("WelcomePage.qml")
    pageStack.Keys.onEscapePressed: {
        if (pageStack.currentIndex) {
            pageStack.removePage(pageStack.currentIndex)
        }
    }

    Component.onCompleted: devices.forceActiveFocus()
}
