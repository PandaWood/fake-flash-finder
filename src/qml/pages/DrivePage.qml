// SPDX-License-Identifier: GPL-3.0-or-later
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Shapes
import F3Qt

Item {
    id: page

    required property DriveModel drives
    property string selectedPath: ""
    property bool hasSelection: false

    signal driveSelected(string path)
    signal continueRequested()

    readonly property bool empty: drives.count === 0

    // One of the reassurances shown while waiting for a drive.
    component Reassurance: Rectangle {
        id: tile
        property string iconName
        property string title
        property string text
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.fillHeight: true
        implicitHeight: tileCol.implicitHeight + Theme.px(15) * 2
        radius: Theme.radius
        color: Theme.dark ? Theme.surfaceAlt : Theme.bg
        ColumnLayout {
            id: tileCol
            anchors.fill: parent
            anchors.margins: Theme.px(15)
            spacing: Theme.spaceS - Theme.px(1)
            Icon { name: tile.iconName; size: 21; color: Theme.success }
            Text {
                text: tile.title
                color: Theme.text
                font.pixelSize: Theme.fontBody
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            Text {
                text: tile.text
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.Wrap
                lineHeight: 1.1
                Layout.fillWidth: true
            }
            Item { Layout.fillHeight: true }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.pageMarginX
        anchors.rightMargin: Theme.pageMarginX
        anchors.topMargin: Theme.pageMarginTop
        anchors.bottomMargin: Theme.pageMarginBottom
        spacing: Theme.px(19)

        ColumnLayout {
            spacing: Theme.px(5)
            Layout.fillWidth: true
            Text {
                text: qsTr("Choose a drive to test")
                color: Theme.text
                font.pixelSize: Theme.fontPageTitle
                font.weight: Font.Bold
            }
            Text {
                text: qsTr("Only USB drives and memory cards are shown.")
                color: Theme.textMuted
                font.pixelSize: Theme.fontBody
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
        }

        ButtonGroup { id: driveGroup }

        ListView {
            id: list
            visible: !page.empty
            Layout.fillWidth: true
            Layout.fillHeight: true
            // As tall as the cards, so the hint sits right below them.
            Layout.maximumHeight: contentHeight
            Layout.minimumHeight: Math.min(contentHeight, Theme.px(110))
            model: page.drives
            spacing: Theme.spaceM
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            delegate: DriveCard {
                required property string path
                required property string name
                required sizeText
                required transport
                required volumeLabel
                required volumeFsType
                required readOnly

                width: ListView.view.width
                driveName: name
                devicePath: path
                ButtonGroup.group: driveGroup
                checked: path === page.selectedPath
                onClicked: page.driveSelected(path)
                onDoubleClicked: {
                    page.driveSelected(path);
                    page.continueRequested();
                }
            }

            add: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animNormal } }
        }

        Item { visible: !page.empty; Layout.fillHeight: true }

        // Waiting for a drive
        Item {
            id: waiting
            visible: page.empty
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: waitCol.implicitHeight + Theme.px(23) * 2

            Shape {
                anchors.fill: parent
                layer.enabled: true   // multisampled; see Icon.qml
                layer.samples: 4
                ShapePath {
                    strokeColor: Theme.borderStrong
                    strokeWidth: 1.5
                    strokeStyle: ShapePath.DashLine
                    dashPattern: [4, 3]
                    fillColor: Theme.surface
                    PathRectangle {
                        x: 0.75; y: 0.75
                        width: waiting.width - 1.5
                        height: waiting.height - 1.5
                        radius: Theme.radiusLarge
                    }
                }
            }

            ColumnLayout {
                id: waitCol
                anchors.centerIn: parent
                width: parent.width - Theme.pageMarginX * 2 + Theme.px(6)
                spacing: Theme.px(19)

                ColumnLayout {
                    spacing: Theme.px(8)
                    Layout.alignment: Qt.AlignHCenter

                    Item {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: Theme.px(102); implicitHeight: Theme.px(102)
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width; height: width; radius: width / 2
                            color: Theme.accentHalo
                            SequentialAnimation on scale {
                                running: waiting.visible && page.drives.lsblkAvailable
                                loops: Animation.Infinite
                                NumberAnimation { from: 0.92; to: 1.0; duration: 1400; easing.type: Easing.InOutSine }
                                NumberAnimation { from: 1.0; to: 0.92; duration: 1400; easing.type: Easing.InOutSine }
                            }
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: Theme.px(82); height: width; radius: width / 2
                            color: Theme.accentSoft
                            Icon {
                                anchors.centerIn: parent
                                name: "usb"
                                size: 43
                                strokeWidth: 1.4
                                color: Theme.accent
                            }
                        }
                    }
                    Text {
                        text: page.drives.lsblkAvailable ? qsTr("Plug in a USB drive or memory card")
                                                         : qsTr("Drive detection unavailable")
                        color: Theme.text
                        font.pixelSize: Theme.px(18)
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                        Layout.topMargin: Theme.px(4)
                    }
                    Text {
                        text: page.drives.lsblkAvailable
                              ? qsTr("It will show up here within a few seconds")
                              : qsTr("The lsblk tool was not found. Install util-linux to detect drives.")
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontBody
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }
                }

                RowLayout {
                    visible: page.drives.lsblkAvailable
                    spacing: Theme.spaceM + Theme.px(1)
                    Layout.fillWidth: true

                    Reassurance {
                        iconName: "shield"
                        title: qsTr("External disks only")
                        text: qsTr("Internal disks are not listed, so they can't be picked by mistake.")
                    }
                    Reassurance {
                        iconName: "lock"
                        title: qsTr("Files are kept")
                        text: qsTr("Testing doesn't change your files. If anything needs to be erased, you will be prompted.")
                    }
                    Reassurance {
                        iconName: "clock"
                        title: qsTr("How long will it take?")
                        text: qsTr("A quick probe takes about 1–15 mins. A full test can take hours.")
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Item { Layout.fillWidth: true }
            PrimaryButton {
                text: qsTr("Continue")
                iconName: "forward"
                iconAfter: true
                enabled: page.hasSelection
                onClicked: page.continueRequested()
            }
        }
    }
}
