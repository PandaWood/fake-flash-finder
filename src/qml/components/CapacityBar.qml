// SPDX-License-Identifier: GPL-3.0-or-later
// Compares what a drive claims with what it really holds: a full bar for the
// claimed size, and below it the real part in green with the rest marked as
// missing.
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    property real ratio: 1            // real / claimed, 0..1
    property string claimLabel: ""
    property string claimValue: ""
    property string realLabel: ""
    property string realValue: ""
    property string missingText: ""   // shown inside the missing part, e.g. "56 GB missing"

    readonly property bool bad: ratio < 1

    spacing: Theme.spaceM + Theme.px(1)

    property real shown: 0
    Component.onCompleted: shown = Math.max(0, root.ratio)
    onRatioChanged: shown = Math.max(0, root.ratio)
    Behavior on shown { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

    component BarRow: RowLayout {
        id: barRow
        property string label
        property string value
        property color valueColor: Theme.text
        default property alias bar: barSlot.data
        Layout.fillWidth: true
        spacing: Theme.spaceL
        Text {
            text: barRow.label
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            Layout.preferredWidth: Theme.px(98)
        }
        Item {
            id: barSlot
            Layout.fillWidth: true
            implicitHeight: Theme.px(23)
        }
        Text {
            text: barRow.value
            color: barRow.valueColor
            font.pixelSize: Theme.fontHeading
            font.weight: Font.Bold
            font.features: { "tnum": 1 }
            horizontalAlignment: Text.AlignRight
            Layout.preferredWidth: Theme.px(74)
        }
    }

    BarRow {
        label: root.claimLabel
        value: root.claimValue
        Rectangle {
            anchors.fill: parent
            radius: Theme.px(6)
            color: Theme.dark ? "#2f3542" : "#dfe3ea"
        }
    }

    BarRow {
        label: root.realLabel
        value: root.realValue
        valueColor: root.bad ? Theme.caution : Theme.text
        Rectangle {
            id: track
            anchors.fill: parent
            radius: Theme.px(6)
            color: root.bad ? Theme.cautionTrack : Theme.surfaceAlt
            clip: true

            Rectangle {
                width: parent.width * root.shown
                height: parent.height
                radius: parent.radius
                color: Theme.success
            }
            Text {
                visible: root.bad && root.missingText !== "" && x + implicitWidth < track.width
                x: track.width * root.ratio + Theme.spaceM
                anchors.verticalCenter: parent.verticalCenter
                text: root.missingText
                color: Theme.cautionText
                font.pixelSize: Theme.fontCaption
                font.weight: Font.DemiBold
            }
        }
    }
}
