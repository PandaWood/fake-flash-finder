// SPDX-License-Identifier: GPL-3.0-or-later
// Horizontal progress indicator for the four steps of the flow.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: root

    property int current: 0
    readonly property var labels: [qsTr("Drive"), qsTr("Test"), qsTr("Run"), qsTr("Results")]

    spacing: Theme.spaceS

    Repeater {
        model: root.labels
        delegate: RowLayout {
            id: step
            required property int index
            required property string modelData
            spacing: Theme.spaceS
            readonly property bool done: step.index < root.current
            readonly property bool active: step.index === root.current

            Rectangle {
                implicitWidth: Theme.px(22); implicitHeight: Theme.px(22); radius: Theme.px(11)
                color: step.done || step.active ? Theme.accent : "transparent"
                border.color: step.done || step.active ? Theme.accent : Theme.borderStrong
                border.width: 1.5
                Text {
                    anchors.centerIn: parent
                    visible: !step.done
                    text: step.index + 1
                    color: step.active ? Theme.textOnAccent : Theme.textMuted
                    font.pixelSize: Theme.fontCaption
                    font.weight: Font.DemiBold
                }
                Icon {
                    anchors.centerIn: parent
                    visible: step.done
                    name: "check"
                    size: 14
                    strokeWidth: 2.4
                    color: Theme.textOnAccent
                }
            }
            Text {
                text: step.modelData
                color: step.active ? Theme.text : Theme.textMuted
                font.pixelSize: Theme.fontSmall
                font.weight: step.active ? Font.DemiBold : Font.Normal
            }
            Rectangle {
                visible: step.index < root.labels.length - 1
                implicitWidth: Theme.px(26); implicitHeight: 2
                color: step.done ? Theme.accent : Theme.border
            }
        }
    }
}
