// SPDX-License-Identifier: GPL-3.0-or-later
// A small labelled figure, e.g. "Write speed / 18.4 MB/s".
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property string label: ""
    property string value: ""
    property color valueColor: Theme.text

    color: Theme.dark ? Theme.surfaceAlt : Theme.bg
    radius: Theme.radius
    implicitHeight: col.implicitHeight + Theme.px(11) * 2
    implicitWidth: Theme.px(140)

    ColumnLayout {
        id: col
        anchors.fill: parent
        anchors.topMargin: Theme.px(11)
        anchors.bottomMargin: Theme.px(11)
        anchors.leftMargin: Theme.spaceM + Theme.px(1)
        anchors.rightMargin: Theme.spaceM + Theme.px(1)
        spacing: Theme.px(3)
        Text {
            text: root.label
            color: Theme.textMuted
            font.pixelSize: Theme.fontCaption
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
        Text {
            text: root.value !== "" ? root.value : "—"
            color: root.valueColor
            font.pixelSize: Theme.px(16)
            font.weight: Font.Bold
            font.features: { "tnum": 1 }
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }
}
