// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import F3Qt

ApplicationWindow {
    id: window

    width: Theme.px(820)    // the tallest page (Test, full test) just fits
    height: Theme.px(640)
    minimumWidth: Theme.px(760)
    minimumHeight: Theme.px(600)
    visible: true
    title: qsTr("Fake Flash Finder")   // same as the display name, so Qt adds nothing
    color: Theme.bg
    font.pixelSize: Theme.fontBody

    enum Page { Drives, Test, Progress, Result }
    property int page: Main.Page.Drives

    // Selection: a detected drive, by device path.
    property string selectedPath: ""
    property int driveRevision: 0
    readonly property var selectedDrive: {
        window.driveRevision;   // re-evaluate whenever the model resets
        const i = drives.indexOfPath(window.selectedPath);
        return i >= 0 ? drives.get(i) : null;
    }


    // Set by "Stop and quit": the app quits once the test has stopped and
    // cleaned up after itself.
    property bool quitWhenStopped: false

    F3Controller {
        id: f3
        onStateChanged: {
            if (window.quitWhenStopped && f3.state !== F3Controller.Running) {
                Qt.quit();
                return;
            }
            if (f3.state === F3Controller.Running)
                window.page = Main.Page.Progress;
            else if (f3.state !== F3Controller.Idle)
                window.page = Main.Page.Result;
        }
    }

    DriveModel {
        id: drives
        onModelReset: window.driveRevision++
    }

    // If the selected drive is unplugged before a test starts, go back.
    onSelectedDriveChanged: {
        if (window.selectedDrive === null && window.page === Main.Page.Test)
            window.page = Main.Page.Drives;
    }

    onClosing: (close) => {
        if (f3.state !== F3Controller.Running)
            return;
        close.accepted = false;
        if (window.quitWhenStopped)
            return;     // already stopping; quits by itself
        if (f3.cancellable)
            quitDialog.open();
        else
            busyDialog.open();
    }

    ConfirmDialog {
        id: quitDialog
        title: qsTr("Stop the test and quit?")
        message: qsTr("The test is still running. Test files written so far will be removed.")
        confirmText: qsTr("Stop and quit")
        danger: true
        onAccepted: {
            if (f3.state !== F3Controller.Running) {
                Qt.quit();      // finished while the dialog was open
                return;
            }
            window.quitWhenStopped = true;
            f3.cancel();
        }
    }

    ConfirmDialog {
        id: busyDialog
        title: qsTr("Please wait for this step to finish")
        message: qsTr("The drive is being accessed directly. Quitting now could leave data on it unrecovered. "
                    + "The app will be ready to close as soon as this step completes.")
        confirmText: qsTr("OK")
        showCancel: false
    }

    HelpDrawer {
        id: help
        appVersion: f3.appVersion
        f3Version: f3.f3Version
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: Theme.px(64)
            color: Theme.surface
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width; height: 1
                color: Theme.border
            }

            RowLayout {
                anchors.fill: parent
                // Same edges as the page content; the flat Help button's own
                // padding is taken off so its label lines up too.
                anchors.leftMargin: Theme.pageMarginX - Theme.px(4)    // the icon has its own margin
                anchors.rightMargin: Theme.pageMarginX - Theme.spaceL
                spacing: Theme.spaceS

                Image {
                    source: "icons/app.svg"
                    sourceSize.width: Theme.px(40)
                    sourceSize.height: Theme.px(40)
                    Layout.preferredWidth: Theme.px(40)
                    Layout.preferredHeight: Theme.px(40)
                }
                ColumnLayout {
                    spacing: 0
                    Text {
                        text: qsTr("Fake Flash Finder")
                        color: Theme.text
                        font.pixelSize: Theme.fontHeading
                        font.weight: Font.Bold
                    }
                    Text {
                        text: qsTr("Flash drive authenticity tester")
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontCaption
                    }
                }

                Item { Layout.fillWidth: true }

                StepHeader {
                    current: window.page
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                SecondaryButton {
                    flat: true
                    iconName: "help"
                    text: qsTr("Help")
                    onClicked: help.open()
                }
            }
        }

        // Missing f3 tools: nothing else will work.
        Banner {
            visible: !f3.hasF3 && !f3.hasProbe
            tone: "danger"
            title: qsTr("F3 is not installed")
            text: qsTr("Install the f3 package (for example: sudo apt install f3), then restart this app.")
            Layout.fillWidth: true
            Layout.margins: Theme.spaceL
            Layout.bottomMargin: 0
        }

        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: window.page

            DrivePage {
                objectName: "drivePage"
                drives: drives
                selectedPath: window.selectedPath
                hasSelection: window.selectedDrive !== null
                onDriveSelected: (path) => window.selectedPath = path
                onContinueRequested: window.page = Main.Page.Test
            }

            TestPage {
                objectName: "testPage"
                controller: f3
                drive: window.selectedDrive
                onBackRequested: window.page = Main.Page.Drives
            }

            ProgressPage {
                objectName: "progressPage"
                controller: f3
                drive: window.selectedDrive
            }

            ResultPage {
                objectName: "resultPage"
                controller: f3
                drive: window.selectedDrive
                onDoneRequested: {
                    f3.reset();
                    window.page = Main.Page.Drives;
                }
                onRetryRequested: {
                    f3.reset();
                    window.page = Main.Page.Test;
                }
            }
        }
    }
}
