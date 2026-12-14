// SPDX-License-Identifier: GPL-3.0-or-later
// Radio-style card used to pick a test type.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

AbstractButton {
    id: root

    property string iconName: ""
    property string title: ""
    property string description: ""
    property string duration: ""
    // What the test means for the user, e.g. [{ icon: "check", text: "Files are kept", good: true }]
    property var points: []
    property string note: ""          // why the option is unavailable; shown when disabled
    property bool recommended: false

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitHeight: content.implicitHeight + Theme.px(18) * 2

    background: Rectangle {
        radius: Theme.radius
        color: !root.enabled ? Theme.surfaceAlt
             : root.checked ? Theme.accentSoft
             : root.hovered ? Theme.surfaceHover : Theme.surface
        border.color: root.checked || root.visualFocus ? Theme.accent : Theme.border
        border.width: root.checked ? 2 : 1
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
    }

    contentItem: Item {
        implicitHeight: content.implicitHeight
        ColumnLayout {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.px(18)
            spacing: Theme.px(11)

            RowLayout {
                spacing: Theme.px(11)
                Layout.fillWidth: true
                opacity: root.enabled ? 1 : 0.55
                Rectangle {
                    implicitWidth: Theme.px(39); implicitHeight: Theme.px(39)
                    radius: Theme.px(10)
                    color: root.checked ? Theme.accent : Theme.surfaceAlt
                    Icon {
                        anchors.centerIn: parent
                        name: root.iconName
                        size: 21
                        color: root.checked ? Theme.textOnAccent : Theme.textMuted
                    }
                }
                ColumnLayout {
                    spacing: Theme.px(1)
                    Layout.fillWidth: true
                    Text {
                        text: root.title
                        color: Theme.text
                        font.pixelSize: Theme.fontHeading + Theme.px(0.5)
                        font.weight: Font.DemiBold
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                    Text {
                        text: root.duration
                        visible: root.duration !== ""
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                    }
                }
                Rectangle {
                    visible: root.recommended && root.enabled
                    Layout.alignment: Qt.AlignTop
                    radius: height / 2
                    color: Theme.successSoft
                    implicitWidth: recLabel.implicitWidth + Theme.spaceM * 2 - Theme.px(4)
                    implicitHeight: recLabel.implicitHeight + Theme.px(6)
                    Text {
                        id: recLabel
                        anchors.centerIn: parent
                        text: qsTr("Recommended")
                        color: Theme.successText
                        font.pixelSize: Theme.fontCaption - Theme.px(0.5)
                        font.weight: Font.DemiBold
                    }
                }
            }

            Text {
                text: root.description
                color: Theme.textBody
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.Wrap
                lineHeight: 1.15
                Layout.fillWidth: true
                opacity: root.enabled ? 1 : 0.55
            }

            ColumnLayout {
                visible: root.enabled && root.points.length > 0
                spacing: Theme.spaceS - Theme.px(1)
                Layout.fillWidth: true
                Repeater {
                    model: root.points
                    delegate: RowLayout {
                        id: point
                        required property var modelData
                        spacing: Theme.spaceS
                        Layout.fillWidth: true
                        Icon {
                            name: point.modelData.icon
                            size: 15
                            strokeWidth: point.modelData.icon === "check" ? 2.2 : 1.8
                            color: point.modelData.good ? Theme.success : Theme.textMuted
                        }
                        Text {
                            text: point.modelData.text
                            color: Theme.text
                            font.pixelSize: Theme.fontSmall
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                    }
                }
            }

            RowLayout {
                visible: !root.enabled && root.note !== ""
                spacing: Theme.spaceS
                Layout.fillWidth: true
                Icon {
                    name: "info"
                    size: 15
                    color: Theme.textBody
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: Theme.px(1)
                }
                Text {
                    text: root.note
                    color: Theme.textBody
                    font.pixelSize: Theme.fontSmall
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
            }
        }
    }
}
