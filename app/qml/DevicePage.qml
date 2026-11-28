/*
 * SPDX-FileCopyrightText: 2015 Aleix Pol Gonzalez <aleixpol@kde.org>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

import QtQuick
import QtCore
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtQuick.Dialogs
import QtQml.Models
import org.kde.kirigami as Kirigami
import org.kde.kdeconnect

Kirigami.ScrollablePage {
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
    property QtObject currentDevice
    title: currentDevice.name

    background: Rectangle {
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#080d1d" }
            GradientStop { position: 0.52; color: "#11152c" }
            GradientStop { position: 1.0; color: "#080b18" }
        }
        Rectangle {
            width: parent.width * 0.46
            height: width
            radius: width / 2
            x: parent.width * 0.68
            y: -height * 0.58
            color: "#00bfff"
            opacity: 0.07
        }
    }

    BatteryInfo {
        id: batteryInfo
        device: root.currentDevice
    }

    ConnectivityInfo {
        id: connectivityInfo
        device: root.currentDevice
    }

    function openSettings()
    {
        return pageStack.push(
            Qt.resolvedUrl("PluginSettings.qml"),
            {device: currentDevice.id()}
        );
    }

    actions: [
        Kirigami.Action {
            icon.name: "network-disconnect"
            onTriggered: removePairedDeviceDialog.open()
            text: i18nd("kdeconnect-app", "Remove paired device")
            visible: root.currentDevice && root.currentDevice.isPaired
        },
        Kirigami.Action {
            icon.name: "hands-free"
            text: i18nd("kdeconnect-app", "Send Ping")
            visible: root.currentDevice && root.currentDevice.isPaired && root.currentDevice.isReachable
            onTriggered: {
                root.currentDevice.pluginCall("ping", "sendPing");
            }
        },
        Kirigami.Action {
            icon.name: "settings-configure"
            text: i18n("Plugin Settings")
            visible: root.currentDevice && root.currentDevice.isPaired && root.currentDevice.isReachable
            onTriggered: {
                root.openSettings();
            }
        }
    ]

    ListView {
        id: pluginsListView

        section.property: "section"
        section.delegate: Kirigami.ListSectionHeader {
            width: ListView.view.width
            color: "#66dfff"
            background: Rectangle { color: "#101a30" }
            topPadding: 10
            bottomPadding: 4
            text: switch (section) {
                case "action":
                    return i18nc("@title:group device page section header", "Actions");
                case "control":
                    return i18nc("@title:group device page section header", "Controls");
                case "info":
                    return i18nc("@title:group device page section header", "Information");
            }
        }
        Accessible.role: Accessible.List
        spacing: 8
        leftMargin: 8
        rightMargin: 8

        model: DelegateModel{
            id: pluginModel
            model: pluginsListView.plugins
            groups: [
                DelegateModelGroup {name: "loadedPlugins"}
            ]
            filterOnGroup: "loadedPlugins"
            property int numberPluginsLoaded: pluginsListView.plugins.filter(plugin => !plugin.hidden && (plugin.loaded || plugin.section === "info")).length ?? 0
            onNumberPluginsLoadedChanged: update()

            function update() {
                for (let i = 0; i < items.count; ++i) {
                    let item = items.get(i);
                    item.inLoadedPlugins = !item.model.hidden && (item.model.loaded || (item.model.section === "info" && root.currentDevice.isPaired))
                }
            }

            delegate: QQC2.ItemDelegate {
                id: pluginDelegate
                text: Kirigami.MnemonicData.richTextLabel
                Accessible.name: Kirigami.MnemonicData.plainTextLabel ?? modelData.name // fallback needed for KF < 6.12
                Accessible.role: modelData.clickable ? Accessible.Button : Accessible.StaticText
                icon.name: modelData.iconName
                highlighted: false
                icon.color: modelData.clickable ? "#39dcff" : "#8290ad"
                width: pluginsListView.width - pluginsListView.leftMargin - pluginsListView.rightMargin
                height: 48
                leftPadding: 14
                rightPadding: 14
                palette.text: "#edf5ff"
                palette.highlightedText: "#ffffff"
                background: Rectangle {
                    radius: 10
                    color: pluginDelegate.down ? "#183b53" : (pluginDelegate.hovered ? "#172b45" : "#101a30")
                    border.width: modelData.clickable ? 1 : 0
                    border.color: pluginDelegate.hovered ? "#39dcff" : "#263653"
                }
                enabled: true
                hoverEnabled: modelData.clickable
                focusPolicy: modelData.clickable ? Qt.StrongFocus : Qt.NoFocus
                onClicked: {
                    if (modelData.clickable) {
                        modelData.onClick()
                    }
                }

                Kirigami.MnemonicData.enabled: modelData.clickable && visible
                Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.MenuItem
                Kirigami.MnemonicData.label: modelData.name

                Shortcut {
                    sequence: pluginDelegate.Kirigami.MnemonicData.sequence
                    onActivated: clicked()
                }

                MouseArea {
                    anchors.fill: parent
                    visible: !modelData.clickable
                    enabled: visible
                    acceptedButtons: Qt.AllButtons
                    hoverEnabled: true
                    preventStealing: true
                }
            }
        }

        property list<QtObject> plugins: [
            PluginItem {
                name: i18nd("kdeconnect-app", "Multimedia control")
                interfaceFactory: MprisDbusInterfaceFactory
                component: "mpris.qml"
                pluginName: "mprisremote"
                section: "control"
                device: root.currentDevice
            },
            PluginItem {
                name: i18nd("kdeconnect-app", "Remote input")
                interfaceFactory: RemoteControlDbusInterfaceFactory
                component: "mousepad.qml"
                pluginName: "remotecontrol"
                section: "control"
                device: root.currentDevice
            },
            PluginItem {
                name: i18nd("kdeconnect-app", "Run command")
                interfaceFactory: RemoteCommandsDbusInterfaceFactory
                component: "runcommand.qml"
                pluginName: "remotecommands"
                section: "control"
                device: root.currentDevice
            },
            PluginItem {
                name: i18nd("kdeconnect-app", "Presentation Remote")
                interfaceFactory: RemoteKeyboardDbusInterfaceFactory
                component: "presentationRemote.qml"
                pluginName: "remotecontrol"
                section: "control"
                device: root.currentDevice
                hidden: root.currentDevice.type === "phone" || root.currentDevice.type === "tablet"
            },
            PluginItem {
                name: i18nd("kdeconnect-app", "Volume control")
                interfaceFactory: RemoteSystemVolumeDbusInterfaceFactory
                component: "volume.qml"
                pluginName: "remotesystemvolume"
                section: "control"
                device: root.currentDevice
            },
            PluginItem {
                readonly property QtObject sms: SmsDbusInterfaceFactory.create(root.currentDevice.id())
                pluginName: "sms"
                name: i18n("Open SMS Messages")
                onClick: () => sms.launchApp();
                section: "control"
                device: root.currentDevice
            },
            PluginItem {
                pluginName: "contacts"
                name: i18n("Sync Contacts")
                onClick: () => root.currentDevice.pluginCall("contacts", "synchronizeRemoteWithLocal")
                section: "action"
                device: root.currentDevice
            },
            PluginItem {
                readonly property var lockIface: LockDeviceDbusInterfaceFactory.create(root.currentDevice.id())
                pluginName: "lockdevice"
                name: lockIface.isLocked ? i18nd("kdeconnect-app", "Unlock") : i18nd("kdeconnect-app", "Lock")
                onClick: () => lockIface.isLocked = !lockIface.isLocked;
                section: "action"
                device: root.currentDevice
            },
            PluginItem {
                readonly property var findmyphoneIface: FindMyPhoneDbusInterfaceFactory.create(root.currentDevice.id())
                pluginName: "findmyphone"
                name: i18nd("kdeconnect-app", "Find Device")
                section: "action"
                onClick: () => findmyphoneIface.ring()
                device: root.currentDevice
            },
            PluginItem {
                readonly property var clipboardIface: ClipboardDbusInterfaceFactory.create(root.currentDevice.id())
                pluginName: "clipboard"
                name: i18nd("kdeconnect-app", "Send Clipboard")
                onClick: () => clipboardIface.sendClipboard()
                section: "action"
                device: root.currentDevice
            },
            PluginItem {
                pluginName: "share"
                name: i18nd("kdeconnect-app", "Share File")
                onClick: () => fileDialog.open()
                section: "action"
                device: root.currentDevice
            },
            PluginItem {
                readonly property QtObject sftp: SftpDbusInterfaceFactory.create(root.currentDevice.id())
                pluginName: "sftp"
                name: i18n("Browse this device")
                onClick: () => sftp.startBrowsing();
                section: "action"
                device: root.currentDevice
            },
            PluginItem {
                readonly property QtObject virtualMonitor: VirtualmonitorDbusInterfaceFactory.create(root.currentDevice.id())
                pluginName: "virtualmonitor"
                name: virtualMonitor.active ? i18n("Stop virtual monitor session") : i18n("Use device as an external monitor")
                onClick: () => {
                    if (virtualMonitor.active) {
                        virtualMonitor.stop();
                    } else {
                        virtualMonitor.requestVirtualMonitor();
                        if (virtualMonitor.lastError.length > 0) {
                            showPassiveNotification(virtualMonitor.lastError)
                        }
                    }
                }
                section: "action"
                device: root.currentDevice
            },
            PluginItem {
                pluginName: "battery"
                name: batteryInfo.displayString
                iconNameOverride: batteryInfo.iconName
                hidden: !batteryInfo.hasBattery
                section: "info"
                device: root.currentDevice
            },
            PluginItem {
                pluginName: "connectivity_report"
                name: connectivityInfo.displayString
                iconNameOverride: connectivityInfo.iconName
                hidden: !connectivityInfo.available
                section: "info"
                device: root.currentDevice
            },
            PluginItem {
                name: i18nd("kdeconnect-app", "Address: %1 via %2", root.currentDevice.reachableAddresses, root.currentDevice.activeProviderNames)
                hidden: !root.currentDevice.isReachable
                section: "info"
                device: root.currentDevice
            }
        ]

        Kirigami.PlaceholderMessage {
            // FIXME: not accessible. screen readers won't read this. Idem for the other PlaceholderMessages
            //        https://invent.kde.org/frameworks/kirigami/-/merge_requests/1482
            text: i18nd("kdeconnect-app", "This device is not paired.")
            anchors.centerIn: parent
            visible: root.currentDevice && root.currentDevice.isReachable && !root.currentDevice.isPaired && !root.currentDevice.isPairRequestedByPeer && !root.currentDevice.isPairRequested
            helpfulAction: Kirigami.Action {
                text: i18ndc("kdeconnect-app", "Request pairing with a given device", "Pair")
                icon.name:"network-connect"
                onTriggered: root.currentDevice.requestPairing()
            }
        }

        Kirigami.PlaceholderMessage {
            text: i18nd("kdeconnect-app", "Pair requested\nKey: " + root.currentDevice.verificationKey)
            anchors.centerIn: parent
            visible: root.currentDevice && root.currentDevice.isReachable && root.currentDevice.isPairRequested
            QQC2.BusyIndicator {
                Layout.alignment: Qt.AlignHCenter
            }
        }

        Kirigami.PlaceholderMessage {
            text: i18n("Pair requested\nKey: " + root.currentDevice.verificationKey)
            visible: root.currentDevice && root.currentDevice.isPairRequestedByPeer
            anchors.centerIn: parent
            spacing: Kirigami.Units.largeSpacing
            RowLayout {
                QQC2.Button {
                    text: i18nd("kdeconnect-app", "Accept")
                    icon.name:"dialog-ok"
                    onClicked: root.currentDevice.acceptPairing()
                }

                QQC2.Button {
                    text: i18nd("kdeconnect-app", "Reject")
                    icon.name:"dialog-cancel"
                    onClicked: root.currentDevice.cancelPairing()
                }
            }
        }

        Kirigami.PlaceholderMessage {
            // FIXME: not accessible. screen readers won't read this.
            //        https://invent.kde.org/frameworks/kirigami/-/merge_requests/1482
            visible: root.currentDevice && !root.currentDevice.isReachable
            text: i18nd("kdeconnect-app", "This device is not reachable")
            anchors.centerIn: parent
        }
    }

    QQC2.Dialog {
        id: removePairedDeviceDialog
        title: i18nd("kdeconnect-app", "Remove paired device?")
        modal: true
        anchors.centerIn: parent
        standardButtons: QQC2.Dialog.Yes | QQC2.Dialog.Cancel

        contentItem: QQC2.Label {
            text: i18nd("kdeconnect-app", "This will remove the pairing with %1. You will need to pair this device again to reconnect.", root.currentDevice ? root.currentDevice.name : "")
            wrapMode: Text.WordWrap
        }

        onAccepted: {
            if (root.currentDevice && root.currentDevice.isPaired) {
                root.currentDevice.unpair()
            }
            pageStack.pop(0)
        }
    }

    FileDialog {
        id: fileDialog
        readonly property var shareIface: root.currentDevice ? ShareDbusInterfaceFactory.create(root.currentDevice.id()) : null
        title: i18nd("kdeconnect-app", "Please choose a file")
        currentFolder: StandardPaths.standardLocations(StandardPaths.HomeLocation)[0]
        fileMode: FileDialog.OpenFiles
        onAccepted: shareIface.shareUrls(fileDialog.selectedFiles)
    }
}
