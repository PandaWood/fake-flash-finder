// SPDX-License-Identifier: GPL-3.0-or-later
// A selectable card describing one detected drive.
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

AbstractButton {
    id: root

    property string driveName: ""
    property string devicePath: ""
    property string sizeText: ""
    property string transport: ""
    property string volumeLabel: ""
    property string volumeFsType: ""
    property bool readOnly: false

    // Only worth a tag when it changes what can be done with the drive.
    readonly property string tag: readOnly ? qsTr("Read-only")
                                : volumeFsType === "" ? qsTr("No filesystem") : ""

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitHeight: row.implicitHeight + Theme.spaceL * 2

    background: Rectangle {
        radius: Theme.radius
        color: root.checked ? Theme.accentSoft : root.hovered ? Theme.surfaceHover : Theme.surface
        border.color: root.checked || root.visualFocus ? Theme.accent : Theme.border
        border.width: root.checked ? 2 : 1
        Behavior on color { ColorAnimation { duration: Theme.animFast } }
        Behavior on border.color { ColorAnimation { duration: Theme.animFast } }
    }

    contentItem: Item {
        implicitHeight: row.implicitHeight
        RowLayout {
            id: row
            anchors.fill: parent
            anchors.leftMargin: Theme.px(20)
            anchors.rightMargin: Theme.px(20)
            spacing: Theme.spaceL

            Rectangle {
                implicitWidth: Theme.px(52); implicitHeight: Theme.px(52)
                radius: Theme.radius
                color: root.checked ? Theme.accent : Theme.surfaceAlt
                Icon {
                    anchors.centerIn: parent
                    name: root.transport === "mmc" ? "sd" : "usb"
                    size: 29
                    strokeWidth: 1.6
                    color: root.checked ? Theme.textOnAccent : Theme.textMuted
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.px(5)
                Text {
                    text: root.driveName
                    color: Theme.text
                    font.pixelSize: Theme.fontHeading + Theme.px(0.5)
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: {
                        const parts = [root.transport === "mmc" ? qsTr("Memory card") : qsTr("USB drive")];
                        if (root.volumeFsType !== "")
                            parts.push(root.volumeLabel !== "" ? qsTr("%1 (%2)").arg(root.volumeLabel).arg(root.volumeFsType)
                                                               : root.volumeFsType);
                        parts.push(root.devicePath);
                        return parts.join("  ·  ");
                    }
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            ColumnLayout {
                spacing: Theme.px(5)
                Text {
                    text: root.sizeText
                    color: Theme.text
                    font.pixelSize: Theme.px(18)
                    font.weight: Font.Bold
                    font.features: { "tnum": 1 }
                    Layout.alignment: Qt.AlignRight
                }
                Rectangle {
                    visible: root.tag !== ""
                    Layout.alignment: Qt.AlignRight
                    radius: height / 2
                    color: Theme.neutralSoft
                    implicitWidth: tagLabel.implicitWidth + Theme.spaceL
                    implicitHeight: tagLabel.implicitHeight + Theme.px(5)
                    Text {
                        id: tagLabel
                        anchors.centerIn: parent
                        text: root.tag
                        color: Theme.textBody
                        font.pixelSize: Theme.fontCaption - Theme.px(0.5)
                        font.weight: Font.DemiBold
                    }
                }
            }

            Rectangle {
                implicitWidth: Theme.px(23); implicitHeight: Theme.px(23); radius: height / 2
                color: root.checked ? Theme.accent : "transparent"
                border.color: root.checked ? Theme.accent : Theme.borderStrong
                border.width: root.checked ? 0 : 1.5
                Icon {
                    anchors.centerIn: parent
                    visible: root.checked
                    name: "check"
                    size: 15
                    strokeWidth: 2.4
                    color: Theme.textOnAccent
                }
            }
        }
    }
}
