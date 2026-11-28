import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import QtMultimedia

Item {
    id: root
    property string contactName: qsTr("Contact name")
    property string phoneNumber: qsTr("Mobile phone")
    property bool incoming: true
    property bool muted: false
    property bool ringing: true
    property bool ringtoneEnabled: true
    property url ringtoneSource: "file:///usr/share/sounds/freedesktop/stereo/phone-incoming-call.oga"
    property string statusText: incoming ? qsTr("Incoming call") : qsTr("Calling…")
    signal answerRequested()
    signal rejectRequested()
    signal muteRequested()
    signal endCallRequested()

    SoundEffect {
        id: ringtone
        source: root.ringtoneSource
        loops: SoundEffect.Infinite
        volume: 0.75
        Component.onCompleted: {
            if (root.incoming && root.ringing && root.ringtoneEnabled && !root.muted)
                play()
        }
    }

    onRingingChanged: {
        if (root.ringing && root.incoming && root.ringtoneEnabled && !root.muted)
            ringtone.play()
        else
            ringtone.stop()
    }
    onMutedChanged: {
        if (root.muted)
            ringtone.stop()
        else if (root.incoming && root.ringing && root.ringtoneEnabled)
            ringtone.play()
    }
    onIncomingChanged: {
        if (!root.incoming)
            ringtone.stop()
        else if (root.ringing && root.ringtoneEnabled && !root.muted)
            ringtone.play()
    }
    implicitWidth: 350
    implicitHeight: 330

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: "#121629"
        border.color: "#26345b"
        border.width: 1
        Rectangle {
            width: parent.width * 0.72
            height: width
            radius: width / 2
            x: parent.width * 0.43
            y: -height * 0.62
            color: "#00c8ff"
            opacity: 0.055
        }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 9
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                radius: 12
                color: "#073a35"
                implicitWidth: stateLabel.implicitWidth + 20
                implicitHeight: stateLabel.implicitHeight + 8
                QQC2.Label {
                    id: stateLabel
                    anchors.centerIn: parent
                    text: root.incoming ? qsTr("INCOMING CALL") : qsTr("OUTGOING CALL")
                    color: "#36e6a2"
                    font.pixelSize: 11
                    font.bold: true
                }
            }
            Item { Layout.fillHeight: true; Layout.minimumHeight: 2 }
            QQC2.Label {
                Layout.alignment: Qt.AlignHCenter
                text: "☎"
                color: "#35dfff"
                font.pixelSize: 40
            }
            QQC2.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.statusText
                color: "#ffffff"
                font.pixelSize: 21
                font.bold: true
            }
            QQC2.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.contactName
                color: "#39dcff"
                font.pixelSize: 17
                font.bold: true
            }
            QQC2.Label {
                Layout.alignment: Qt.AlignHCenter
                text: root.phoneNumber
                color: "#aebbd5"
                font.pixelSize: 15
            }
            Item { Layout.fillHeight: true; Layout.minimumHeight: 4 }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 18
                ColumnLayout {
                    spacing: 4
                    QQC2.Button {
                        Layout.alignment: Qt.AlignHCenter
                        text: "↙"
                        palette.button: "#351b2b"
                        palette.buttonText: "#ff6684"
                        onClicked: { root.ringing = false; root.incoming ? root.rejectRequested() : root.endCallRequested() }
                    }
                    QQC2.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.incoming ? qsTr("Reject") : qsTr("End")
                        color: "#ffffff"
                    }
                }
                ColumnLayout {
                    spacing: 4
                    QQC2.Button {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.muted ? "×" : "♪"
                        palette.button: "#352c19"
                        palette.buttonText: "#ffd36b"
                        onClicked: { root.muted = !root.muted; root.muteRequested() }
                    }
                    QQC2.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.muted ? qsTr("Unmute") : qsTr("Mute")
                        color: "#ffffff"
                    }
                }
                ColumnLayout {
                    spacing: 4
                    QQC2.Button {
                        Layout.alignment: Qt.AlignHCenter
                        text: "☎"
                        palette.button: "#123b32"
                        palette.buttonText: "#43e6a4"
                        enabled: root.incoming
                        onClicked: { root.ringing = false; root.answerRequested() }
                    }
                    QQC2.Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.incoming ? qsTr("Answer") : qsTr("Connected")
                        color: "#ffffff"
                    }
                }
            }
        }
    }
}
