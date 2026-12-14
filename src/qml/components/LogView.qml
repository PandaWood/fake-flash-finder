// SPDX-License-Identifier: GPL-3.0-or-later
// Collapsible view of the raw f3 output.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ColumnLayout {
    id: root

    property string text: ""
    property bool expanded: false
    property string showText: qsTr("Show technical details")
    property string hideText: qsTr("Hide technical details")
    // F3 counts in binary units but labels them GB, so its sizes look smaller
    // than the ones shown in the app.
    property string note: qsTr("F3 counts 1 GB as 1,073,741,824 bytes, so its sizes look about 7% smaller than in the rest of the app.")

    spacing: Theme.spaceS

    SecondaryButton {
        flat: true
        iconName: "terminal"
        text: root.expanded ? root.hideText : root.showText
        onClicked: root.expanded = !root.expanded
        Layout.leftMargin: -leftPadding    // icon lines up with the page edge
    }

    Text {
        visible: root.expanded && root.note !== ""
        text: root.note
        color: Theme.textMuted
        font.pixelSize: Theme.fontCaption
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }

    Rectangle {
        visible: root.expanded
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: Theme.px(120)
        color: Theme.dark ? "#0b0d11" : "#1b1f27"
        radius: Theme.radiusSmall

        ScrollView {
            id: scroll
            anchors.fill: parent
            anchors.margins: Theme.spaceS
            clip: true

            TextArea {
                id: area
                readOnly: true
                selectByMouse: true
                text: root.text.trim()
                color: "#c9d1d9"
                font.family: Theme.monoFamily
                font.pixelSize: Theme.fontSmall
                wrapMode: TextEdit.NoWrap
                background: null
                onTextChanged: Qt.callLater(() => area.cursorPosition = area.length)
            }
        }
    }
}
