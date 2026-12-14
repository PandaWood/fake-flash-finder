// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Button {
    id: control

    property string iconName: ""

    implicitHeight: Theme.controlHeight
    // Outlined buttons match PrimaryButton's padding, so a footer pair looks even.
    leftPadding: text === "" ? Theme.spaceS : flat ? Theme.spaceL : Theme.px(21)
    rightPadding: text === "" ? Theme.spaceS : flat ? Theme.spaceL : Theme.px(21)
    font.pixelSize: Theme.fontBody
    font.weight: Font.Medium
    hoverEnabled: true

    readonly property color fg: Theme.text

    contentItem: RowLayout {
        spacing: Theme.spaceS
        Icon {
            visible: control.iconName !== ""
            name: control.iconName
            size: 16
            color: control.fg
            Layout.alignment: Qt.AlignVCenter
        }
        Text {
            visible: control.text !== ""
            text: control.text
            font: control.font
            color: control.fg
            Layout.alignment: Qt.AlignVCenter
        }
    }

    background: Rectangle {
        radius: Theme.radiusSmall
        color: control.down ? Theme.surfaceAlt
             : control.hovered ? Theme.surfaceHover
             : control.flat ? "transparent" : Theme.surface
        border.color: control.flat && !control.visualFocus ? "transparent"
                    : control.visualFocus ? Theme.accent : Theme.borderStrong
        border.width: 1
        opacity: control.enabled ? 1 : 0.45
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
    }
}
