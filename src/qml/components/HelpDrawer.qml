// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

Drawer {
    id: root

    property string appVersion: ""
    property string f3Version: ""

    edge: Qt.RightEdge
    width: Math.min(Theme.px(420), parent ? parent.width * 0.9 : 420)
    height: parent ? parent.height : 600
    modal: true
    Overlay.modal: Rectangle { color: Qt.rgba(0, 0, 0, Theme.dark ? 0.5 : 0.25) }

    background: Rectangle {
        color: Theme.surface
        Rectangle { width: 1; height: parent.height; color: Theme.border }
    }

    component Section: ColumnLayout {
        property alias heading: h.text
        property alias body: b.text
        spacing: Theme.spaceXs + 2
        Layout.fillWidth: true
        Text {
            id: h
            color: Theme.text
            font.pixelSize: Theme.px(16)
            font.weight: Font.DemiBold
            Layout.fillWidth: true
        }
        Text {
            id: b
            color: Theme.textBody
            font.pixelSize: Theme.px(14)    // a step up: long reading text in a narrow panel
            wrapMode: Text.Wrap
            textFormat: Text.StyledText
            lineHeight: 1.25
            linkColor: Theme.accent
            onLinkActivated: (link) => Qt.openUrlExternally(link)
            Layout.fillWidth: true
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.margins: Theme.spaceXl
            Layout.bottomMargin: Theme.spaceL
            Text {
                text: qsTr("Help")
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }
            SecondaryButton {
                flat: true
                iconName: "x"
                Accessible.name: qsTr("Close help")
                onClicked: root.close()
            }
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            ColumnLayout {
                width: parent.width
                spacing: Theme.spaceXl

                Item { implicitHeight: 1; Layout.fillWidth: true }

                Section {
                    Layout.leftMargin: Theme.spaceXl
                    Layout.rightMargin: Theme.spaceXl
                    heading: qsTr("What this app does")
                    body: qsTr("Counterfeit flash drives and memory cards report more capacity than they really have. "
                             + "Files written past the real capacity are silently lost. This app uses "
                             + "<a href=\"https://github.com/AltraMayor/f3\">F3 (Fight Flash Fraud)</a> to find out "
                             + "how much of a drive actually works.")
                }
                Section {
                    Layout.leftMargin: Theme.spaceXl
                    Layout.rightMargin: Theme.spaceXl
                    heading: qsTr("Quick probe")
                    body: qsTr("Uses <b>f3probe</b> to write and read a sample of blocks directly on the device. "
                             + "It usually takes a few minutes, works on USB drives only, and needs your administrator password. "
                             + "Data on the drive is backed up in memory and restored afterwards, but a power loss "
                             + "or unplugging the drive during the probe can lose it. <b>Back up first.</b><br><br>"
                             + "<b>Use less memory</b> makes the probe slower but able to run on machines with little RAM. "
                             + "<b>Destructive mode</b> skips restoring blocks: it is faster but erases data on the drive.")
                }
                Section {
                    Layout.leftMargin: Theme.spaceXl
                    Layout.rightMargin: Theme.spaceXl
                    heading: qsTr("Full test")
                    body: qsTr("Uses <b>f3write</b> to fill the drive's free space with test files, then <b>f3read</b> "
                             + "to verify every byte. It is slow (often an hour or more for large drives) but checks all "
                             + "free space and measures real read and write speeds. Existing files are not touched. "
                             + "The drive is mounted automatically if needed, and test files are removed at the end "
                             + "unless you choose to keep them.")
                }
                Section {
                    Layout.leftMargin: Theme.spaceXl
                    Layout.rightMargin: Theme.spaceXl
                    heading: qsTr("Fixing a counterfeit drive")
                    body: qsTr("After a quick probe finds a counterfeit, <b>f3fix</b> can rewrite the partition table so "
                             + "that only the real capacity is used. This erases the partition table. "
                             + "Afterwards, create a new filesystem on the drive with a disk manager.")
                }
                Section {
                    Layout.leftMargin: Theme.spaceXl
                    Layout.rightMargin: Theme.spaceXl
                    heading: qsTr("About")
                    body: qsTr("Fake Flash Finder %1 · f3 %2<br>"
                             + "By Peter van der Woude · "
                             + "<a href=\"mailto:pandawoude@gmail.com\">pandawoude@gmail.com</a><br><br>"
                             + "Based on <a href=\"https://github.com/zwpwjwtz/f3-qt\">F3 Qt</a> "
                             + "by Tianze Wang. "
                             + "Tests are run by <a href=\"https://github.com/AltraMayor/f3\">F3</a> "
                             + "by Michel Machado.<br><br>"
                             + "Licensed under the GNU GPL v3 or later. This program comes with ABSOLUTELY NO WARRANTY.")
                              .arg(root.appVersion)
                              .arg(root.f3Version !== "" ? root.f3Version : qsTr("not found"))
                }
                Item { implicitHeight: Theme.spaceXl; Layout.fillWidth: true }
            }
        }
    }
}
