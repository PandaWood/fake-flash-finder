// SPDX-License-Identifier: GPL-3.0-or-later
// Inline message with a tone: "info" (tips), "success", "caution" (bad drive),
// "neutral" (nothing happened) or "danger" (the app itself failed).
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property string tone: "info"
    property string iconName: tone === "success" ? "check"
                            : tone === "caution" ? "shieldAlert"
                            : tone === "danger" ? "alert" : "info"
    property string title: ""
    property string text: ""

    readonly property color toneColor: tone === "success" ? Theme.success
                                     : tone === "caution" ? Theme.caution
                                     : tone === "neutral" ? Theme.neutral
                                     : tone === "danger" ? Theme.danger : Theme.accent
    readonly property color toneSoft: tone === "success" ? Theme.successSoft
                                    : tone === "caution" ? Theme.cautionSoft
                                    : tone === "neutral" ? Theme.neutralSoft
                                    : tone === "danger" ? Theme.dangerSoft : Theme.accentSoft

    color: toneSoft
    radius: Theme.radius
    implicitHeight: row.implicitHeight + Theme.px(13) * 2

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.topMargin: Theme.px(13)
        anchors.bottomMargin: Theme.px(13)
        anchors.leftMargin: Theme.spaceL
        anchors.rightMargin: Theme.spaceL
        spacing: Theme.spaceM

        Icon {
            name: root.iconName
            color: root.toneColor
            size: 18
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: Theme.px(1)
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.px(2)
            Text {
                visible: root.title !== ""
                text: root.title
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            Text {
                visible: root.text !== ""
                text: root.text
                color: Theme.textBody
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.Wrap
                textFormat: Text.PlainText
                Layout.fillWidth: true
            }
        }
    }
}
