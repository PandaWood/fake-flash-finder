// SPDX-License-Identifier: GPL-3.0-or-later
// A labelled switch with an explanation line.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

AbstractButton {
    id: root

    property string title: ""
    property string description: ""

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitHeight: row.implicitHeight + Theme.spaceM * 2

    background: Rectangle {
        radius: Theme.radiusSmall
        color: root.hovered ? Theme.surfaceHover : "transparent"
        border.color: root.visualFocus ? Theme.accent : "transparent"
    }

    contentItem: Item {
        implicitHeight: row.implicitHeight
        RowLayout {
            id: row
            anchors.fill: parent
            anchors.leftMargin: Theme.spaceM
            anchors.rightMargin: Theme.spaceM
            spacing: Theme.spaceL
            opacity: root.enabled ? 1 : 0.45

            ColumnLayout {
                spacing: Theme.px(2)
                Layout.fillWidth: true
                Text {
                    text: root.title
                    color: Theme.text
                    font.pixelSize: Theme.fontBody
                    font.weight: Font.Medium
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                }
                Text {
                    text: root.description
                    visible: text !== ""
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
            }

            // Switch track
            Rectangle {
                implicitWidth: Theme.px(36); implicitHeight: Theme.px(20); radius: Theme.px(10)
                color: root.checked ? Theme.accent : Theme.borderStrong
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                Rectangle {
                    implicitWidth: Theme.px(16); implicitHeight: Theme.px(16); radius: Theme.px(8)
                    y: 2
                    x: root.checked ? parent.width - width - 2 : 2
                    color: "#ffffff"
                    Behavior on x { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}
