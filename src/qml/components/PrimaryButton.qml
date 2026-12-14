// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Button {
    id: control

    property string iconName: ""
    property bool iconAfter: false      // e.g. "Continue ›"

    implicitHeight: Theme.controlHeight
    leftPadding: Theme.px(21)
    rightPadding: Theme.px(21)
    font.pixelSize: Theme.fontBody
    font.weight: Font.DemiBold
    hoverEnabled: true

    // A button that erases something is red, so it never looks like "Continue".
    property bool destructive: false
    readonly property color baseColor: destructive ? Theme.dangerFill : Theme.accentFill
    readonly property color hoverColor: destructive ? Theme.dangerFillHover : Theme.accentFillHover

    contentItem: RowLayout {
        spacing: Theme.spaceS
        Icon {
            visible: control.iconName !== "" && !control.iconAfter
            name: control.iconName
            size: 16
            strokeWidth: 2
            color: Theme.textOnAccent
        }
        Text {
            text: control.text
            font: control.font
            color: Theme.textOnAccent
            Layout.alignment: Qt.AlignVCenter
        }
        Icon {
            visible: control.iconName !== "" && control.iconAfter
            name: control.iconName
            size: 16
            strokeWidth: 2
            color: Theme.textOnAccent
        }
    }

    background: Rectangle {
        radius: Theme.radiusSmall
        color: control.hovered && control.enabled ? control.hoverColor : control.baseColor
        opacity: control.enabled ? (control.down ? 0.85 : 1) : 0.4
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: parent.radius + 3
            color: "transparent"
            border.color: control.baseColor
            border.width: 2
            opacity: 0.35
            visible: control.visualFocus
        }
    }
}
