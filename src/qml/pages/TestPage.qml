// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import F3Qt

Item {
    id: page

    required property F3Controller controller
    property var drive: null            // map from DriveModel.get(), or null

    signal backRequested()

    readonly property bool probeAvailable: drive !== null
                                           && controller.hasProbe && drive.transport === "usb"
    readonly property bool fullAvailable: controller.hasF3
                                          && drive !== null && drive.volumePath !== "" && !drive.readOnly

    property string mode: "probe"     // "probe" or "full"
    property bool optionsOpen: false
    function pickDefaultMode() {
        page.mode = page.probeAvailable ? "probe" : "full";
        page.optionsOpen = false;
        minMemory.checked = false;
        destructive.checked = false;
        useCached.checked = false;
        keepFiles.checked = false;
    }
    onDriveChanged: if (!visible) pickDefaultMode()
    onVisibleChanged: if (visible) pickDefaultMode()

    // Why an option can't be used. Empty when it can.
    readonly property string probeNote: {
        if (!controller.hasProbe) return qsTr("f3probe is not installed.");
        if (drive && drive.transport !== "usb") return qsTr("The quick probe only works with USB drives.");
        return "";
    }
    readonly property string fullNote: {
        if (!controller.hasF3) return qsTr("f3write and f3read are not installed.");
        if (drive && drive.readOnly) return qsTr("The drive is read-only.");
        if (drive && drive.volumePath === "")
            return qsTr("The drive has no filesystem to write test files to. Use the quick probe, or format it first.");
        return "";
    }

    function start() {
        if (page.mode === "probe") {
            if (destructive.checked) {
                destructiveDialog.open();
                return;
            }
            page.controller.startProbe(page.drive.path, page.drive.mountedPartitions,
                                       minMemory.checked, false);
        } else {
            page.controller.startFullTest(page.drive.volumePath, page.drive.volumeMountPoint,
                                          useCached.checked, keepFiles.checked);
        }
    }

    ConfirmDialog {
        id: destructiveDialog
        title: qsTr("Erase this drive?")
        message: qsTr("Destructive mode does not restore the blocks it writes. "
                    + "<b>All data on %1 will be permanently lost.</b>")
                 .arg(page.drive ? page.drive.name + " (" + page.drive.path + ")" : "")
        confirmText: qsTr("Erase and probe")
        danger: true
        destructive: true
        onAccepted: page.controller.startProbe(page.drive.path, page.drive.mountedPartitions,
                                               minMemory.checked, true)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.pageMarginX
        anchors.rightMargin: Theme.pageMarginX
        anchors.topMargin: Theme.pageMarginTop
        anchors.bottomMargin: Theme.pageMarginBottom
        spacing: Theme.px(16)

        // Content scrolls when the window is too small for it; the
        // action buttons below stay in view.
        ScrollView {
            id: scroller
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: 0   // size comes from the space left, not the content
            contentWidth: availableWidth
            contentHeight: body.implicitHeight
            clip: true

            // At least as tall as the view, so spacers can fill it.
            Item {
                id: body
                width: scroller.availableWidth
                implicitHeight: Math.max(column.implicitHeight, scroller.availableHeight)

                ColumnLayout {
                    id: column
                    anchors.fill: parent
                    spacing: Theme.px(16)

                    ColumnLayout {
                        spacing: Theme.px(5)
                        Layout.fillWidth: true
                        Text {
                            text: qsTr("How thorough should the test be?")
                            color: Theme.text
                            font.pixelSize: Theme.fontPageTitle
                            font.weight: Font.Bold
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                        RowLayout {
                            spacing: Theme.spaceS
                            Icon {
                                name: page.drive && page.drive.transport === "mmc" ? "sd" : "usb"
                                size: 15
                                color: Theme.textMuted
                            }
                            Text {
                                text: page.drive ? qsTr("%1 · %2").arg(page.drive.name).arg(page.drive.sizeText) : ""
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontBody
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: false    // as tall as the taller card, no more
                        spacing: Theme.spaceM + Theme.px(1)

                        OptionCard {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.fillHeight: true
                            iconName: "bolt"
                            title: qsTr("Quick probe")
                            duration: qsTr("About 1–15 mins")
                            description: qsTr("Checks whether the drive really holds as much as it claims. The best first test.")
                            points: [
                                destructive.checked
                                    ? { icon: "alert", text: qsTr("Erases the drive (destructive mode)"), good: false }
                                    : { icon: "check", text: qsTr("Files on the drive are kept"), good: true },
                                { icon: "lock", text: qsTr("Asks for your password"), good: false }
                            ]
                            note: page.probeNote
                            recommended: true
                            enabled: page.probeAvailable
                            checked: page.mode === "probe"
                            onClicked: page.mode = "probe"
                        }
                        OptionCard {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.fillHeight: true
                            iconName: "shield"
                            title: qsTr("Full test")
                            duration: qsTr("Can take hours")
                            description: qsTr("Fills the free space and reads every byte back. Also measures real speed.")
                            points: [
                                { icon: "check", text: qsTr("Files on the drive are kept"), good: true },
                                { icon: "check", text: qsTr("No password needed"), good: true }
                            ]
                            note: page.fullNote
                            enabled: page.fullAvailable
                            checked: page.mode === "full"
                            onClicked: page.mode = "full"
                        }
                    }

                    // More options: folded away, since the defaults suit nearly everyone.
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: optionsCol.implicitHeight
                        radius: Theme.radius
                        color: Theme.surface
                        border.color: Theme.border

                        ColumnLayout {
                            id: optionsCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            spacing: 0

                            AbstractButton {
                                id: optionsToggle
                                Layout.fillWidth: true
                                implicitHeight: Theme.px(46)
                                leftPadding: Theme.px(18)
                                rightPadding: Theme.px(18)
                                hoverEnabled: true
                                focusPolicy: Qt.StrongFocus
                                onClicked: page.optionsOpen = !page.optionsOpen
                                Accessible.name: qsTr("More options")
                                background: Rectangle {
                                    radius: Theme.radius
                                    color: optionsToggle.hovered ? Theme.surfaceHover : "transparent"
                                    border.color: optionsToggle.visualFocus ? Theme.accent : "transparent"
                                }
                                contentItem: RowLayout {
                                    spacing: Theme.spaceM - Theme.px(2)
                                    Icon {
                                        name: page.optionsOpen ? "chevronDown" : "forward"
                                        size: 16
                                        strokeWidth: 2
                                        color: Theme.textMuted
                                    }
                                    Text {
                                        text: qsTr("More options")
                                        color: Theme.text
                                        font.pixelSize: Theme.fontBody
                                        font.weight: Font.Medium
                                    }
                                    Text {
                                        text: page.mode === "probe" ? qsTr("Less memory, destructive mode")
                                                                    : qsTr("Reuse test files, keep test files")
                                        color: Theme.textMuted
                                        font.pixelSize: Theme.fontSmall
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            ColumnLayout {
                                visible: page.optionsOpen
                                spacing: 0
                                Layout.fillWidth: true
                                Layout.leftMargin: Theme.spaceS
                                Layout.rightMargin: Theme.spaceS
                                Layout.bottomMargin: Theme.spaceS

                                ToggleRow {
                                    id: minMemory
                                    visible: page.mode === "probe"
                                    Layout.fillWidth: true
                                    title: qsTr("Use less memory")
                                    description: qsTr("Slower, for computers with little free RAM.")
                                }
                                ToggleRow {
                                    id: destructive
                                    visible: page.mode === "probe"
                                    Layout.fillWidth: true
                                    title: qsTr("Destructive mode")
                                    description: qsTr("Faster and uses less memory, but erases all data on the drive.")
                                }
                                ToggleRow {
                                    id: useCached
                                    visible: page.mode === "full"
                                    Layout.fillWidth: true
                                    title: qsTr("Use test files already on the drive")
                                    description: qsTr("Skip writing and only check files left by an earlier full test.")
                                }
                                ToggleRow {
                                    id: keepFiles
                                    visible: page.mode === "full"
                                    Layout.fillWidth: true
                                    title: qsTr("Keep test files on the drive")
                                    description: qsTr("Leave the .h2w files in place so the drive can be checked again later.")
                                }
                            }
                        }
                    }

                    Banner {
                        Layout.fillWidth: true
                        tone: "info"
                        title: page.mode === "probe" && destructive.checked
                               ? qsTr("Everything on this drive will be erased")
                               : qsTr("Keep the drive plugged in until it's done")
                        text: page.mode === "probe" && destructive.checked
                              ? qsTr("Destructive mode doesn't put back what it overwrites. Copy anything important off first.")
                              : page.mode === "probe" && page.drive && page.drive.mountedPartitions.length > 0
                                ? qsTr("It's unmounted before the probe starts. A fake drive can already have damaged files on it, "
                                     + "so copy anything important off first.")
                                : qsTr("A fake drive can already have damaged files on it. Copy anything important off first.")
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceS
            SecondaryButton {
                iconName: "back"
                text: qsTr("Back")
                onClicked: page.backRequested()
            }
            Item { Layout.fillWidth: true }
            PrimaryButton {
                text: page.mode === "probe" ? qsTr("Start quick probe") : qsTr("Start full test")
                enabled: page.mode === "probe" ? page.probeAvailable : page.fullAvailable
                onClicked: page.start()
            }
        }
    }
}
