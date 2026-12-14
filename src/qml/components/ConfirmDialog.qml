// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Dialog {
    id: root

    property string message: ""
    property string confirmText: qsTr("Continue")
    property string cancelText: qsTr("Cancel")
    property bool danger: false     // shows an alert icon; the message explains what is lost
    property bool destructive: false    // the confirm button erases a drive: red
    property bool showCancel: true

    modal: true
    anchors.centerIn: Overlay.overlay
    width: Math.min(Theme.px(460), (parent ? parent.width : 460) - Theme.spaceXxl * 2)
    padding: Theme.spaceXl
    topPadding: Theme.spaceXl

    Overlay.modal: Rectangle { color: Qt.rgba(0, 0, 0, Theme.dark ? 0.55 : 0.35) }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animFast }
        NumberAnimation { property: "scale"; from: 0.96; to: 1; duration: Theme.animNormal; easing.type: Easing.OutCubic }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.animFast }
    }

    background: Rectangle {
        color: Theme.surface
        radius: Theme.radius + 2
        border.color: Theme.border
    }

    header: null
    footer: null

    contentItem: ColumnLayout {
        spacing: Theme.spaceL

        RowLayout {
            spacing: Theme.spaceM
            Rectangle {
                implicitWidth: Theme.px(36); implicitHeight: Theme.px(36); radius: Theme.px(18)
                color: root.danger ? Theme.neutralSoft : Theme.accentSoft
                Icon {
                    anchors.centerIn: parent
                    name: root.danger ? "alert" : "info"
                    size: 20
                    color: root.danger ? Theme.textBody : Theme.accent
                }
            }
            Text {
                text: root.title
                color: Theme.text
                font.pixelSize: Theme.fontTitle - Theme.px(2)
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
        }

        Text {
            text: root.message
            color: Theme.textBody
            font.pixelSize: Theme.fontBody
            wrapMode: Text.Wrap
            textFormat: Text.StyledText
            lineHeight: 1.2
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.topMargin: Theme.spaceS
            spacing: Theme.spaceS
            Item { Layout.fillWidth: true }
            SecondaryButton {
                visible: root.showCancel
                text: root.cancelText
                onClicked: root.reject()
            }
            PrimaryButton {
                destructive: root.destructive
                text: root.confirmText
                onClicked: root.accept()
            }
        }
    }
}
