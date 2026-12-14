// SPDX-License-Identifier: GPL-3.0-or-later
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Shapes
import F3Qt

Item {
    id: page

    required property F3Controller controller
    property var drive: null            // the drive being tested, for its name and size

    readonly property int stage: controller.stage
    readonly property bool indeterminate: controller.progress < 0
    readonly property string mode: controller.mode

    readonly property string driveName: drive ? drive.name : controller.target

    // The steps of this kind of run, and which controller stages belong to each.
    readonly property var steps: {
        if (mode === "fix")
            return [{ text: qsTr("Rewrite the partition table"), stages: [F3Controller.Fixing] }];
        if (mode === "probe")
            return [{ text: qsTr("Get the drive ready"), stages: [F3Controller.Unmounting] },
                    { text: qsTr("Check the real capacity"), stages: [F3Controller.Probing] }];
        return [{ text: qsTr("Open the drive"), stages: [F3Controller.Mounting] },
                { text: qsTr("Write test files"), stages: [F3Controller.Writing] },
                { text: qsTr("Read them back and check every byte"), stages: [F3Controller.Reading] },
                { text: qsTr("Clean up"), stages: [F3Controller.CleaningUp, F3Controller.Unmounting] }];
    }
    readonly property int currentStep: {
        for (let i = steps.length - 1; i >= 0; --i)
            if (steps[i].stages.indexOf(stage) >= 0)
                return i;
        return -1;
    }

    readonly property string hint: {
        switch (stage) {
        case F3Controller.Fixing:
            return qsTr("Keep the drive plugged in. This only takes a moment.");
        default:
            return "";
        }
    }

    // Clock time the current run started, e.g. "14:02".
    property string startedText: ""
    Connections {
        target: page.controller
        function onStateChanged() {
            if (page.controller.state === F3Controller.Running)
                page.startedText = Qt.formatTime(new Date(), Qt.locale().timeFormat(Locale.ShortFormat));
        }
    }

    // A ring that fills with progress, or spins when there is no percentage.
    component ProgressRing: Item {
        id: ring
        property real value: 0          // 0..1
        property bool spinning: false
        readonly property real thickness: Theme.px(13)
        readonly property real r: (width - thickness) / 2

        property real shown: value
        Behavior on shown { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
        onSpinningChanged: if (!spinning) arc.rotation = 0

        Shape {
            anchors.fill: parent
            layer.enabled: true   // multisampled; see Icon.qml
            layer.samples: 4
            ShapePath {
                strokeColor: Theme.dark ? Theme.surfaceAlt : "#e8edf7"
                strokeWidth: ring.thickness
                fillColor: "transparent"
                PathAngleArc {
                    centerX: ring.width / 2; centerY: ring.height / 2
                    radiusX: ring.r; radiusY: ring.r
                    startAngle: 0; sweepAngle: 360
                }
            }
        }
        Shape {
            id: arc
            anchors.fill: parent
            layer.enabled: true   // multisampled; see Icon.qml
            layer.samples: 4
            ShapePath {
                strokeColor: Theme.accent
                strokeWidth: ring.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: ring.width / 2; centerY: ring.height / 2
                    radiusX: ring.r; radiusY: ring.r
                    startAngle: -90
                    sweepAngle: ring.spinning ? 80 : 360 * Math.max(0.001, Math.min(1, ring.shown))
                }
            }
            RotationAnimation on rotation {
                running: ring.spinning && ring.visible
                loops: Animation.Infinite
                from: 0; to: 360
                duration: 1400
            }
        }
    }

    // One line of the step list.
    component StepRow: RowLayout {
        id: stepRow
        required property int index
        required property var modelData
        readonly property bool done: index < page.currentStep
        readonly property bool active: index === page.currentStep
        spacing: Theme.spaceM - Theme.px(1)
        Layout.fillWidth: true

        Item {
            implicitWidth: Theme.px(21); implicitHeight: Theme.px(21)
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: stepRow.done ? Theme.successSoft : stepRow.active ? Theme.accent : "transparent"
                border.color: stepRow.done || stepRow.active ? "transparent" : Theme.borderStrong
                border.width: 1.5
            }
            Rectangle {   // halo around the active step
                visible: stepRow.active
                anchors.centerIn: parent
                width: parent.width + Theme.px(8); height: width; radius: width / 2
                color: "transparent"
                border.color: Theme.accentSoft
                border.width: Theme.px(4)
            }
            Rectangle {
                visible: stepRow.active
                anchors.centerIn: parent
                width: Theme.px(6); height: width; radius: width / 2
                color: Theme.textOnAccent
            }
            Icon {
                visible: stepRow.done
                anchors.centerIn: parent
                name: "check"
                size: 13
                strokeWidth: 2.6
                color: Theme.success
            }
        }
        Text {
            text: stepRow.modelData.text
            color: stepRow.active ? Theme.text : Theme.textMuted
            font.pixelSize: Theme.fontBody
            font.weight: stepRow.active ? Font.DemiBold : Font.Normal
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }
        Text {
            visible: stepRow.done
            text: qsTr("Done")
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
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

            // At least as tall as the view, so spacers and the log can fill it.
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
                            text: page.mode === "fix" ? qsTr("Fixing %1").arg(page.driveName)
                                                      : qsTr("Testing %1").arg(page.driveName)
                            color: Theme.text
                            font.pixelSize: Theme.fontPageTitle
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: {
                                const size = page.drive ? page.drive.sizeText : "";
                                if (page.mode === "full")
                                    return [qsTr("Full test"), size, qsTr("you can keep using your computer meanwhile")]
                                           .filter(s => s !== "").join(" · ");
                                if (page.mode === "probe")
                                    return [qsTr("Quick probe"), size, qsTr("keep the drive plugged in")]
                                           .filter(s => s !== "").join(" · ");
                                return qsTr("Making the drive use only its real capacity");
                            }
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontBody
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: progressRow.implicitHeight + Theme.px(26) * 2
                        radius: Theme.radiusLarge
                        color: Theme.surface
                        border.color: Theme.border

                        RowLayout {
                            id: progressRow
                            anchors.fill: parent
                            anchors.topMargin: Theme.px(26)
                            anchors.bottomMargin: Theme.px(26)
                            anchors.leftMargin: Theme.px(29)
                            anchors.rightMargin: Theme.px(29)
                            spacing: Theme.px(36)

                            ProgressRing {
                                implicitWidth: Theme.px(179); implicitHeight: Theme.px(179)
                                value: Math.max(0, page.controller.progress)
                                spinning: page.indeterminate

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 0
                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        // Without a percentage (probe, fix), show a running clock instead.
                                        text: page.indeterminate ? Theme.formatDuration(page.controller.elapsed)
                                                                 : Math.floor(page.controller.progress * 100) + "%"
                                        color: Theme.text
                                        font.pixelSize: page.indeterminate ? Theme.px(32) : Theme.fontDisplay
                                        font.weight: Font.Bold
                                        font.features: { "tnum": 1 }
                                    }
                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        visible: text !== ""
                                        text: page.indeterminate ? qsTr("elapsed")
                                              : page.controller.eta !== "" ? qsTr("%1 left").arg(page.controller.eta) : ""
                                        color: Theme.textMuted
                                        font.pixelSize: Theme.fontSmall
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Theme.px(21)

                                ColumnLayout {
                                    spacing: Theme.spaceM - Theme.px(1)
                                    Layout.fillWidth: true
                                    Repeater {
                                        model: page.steps
                                        delegate: StepRow {}
                                    }
                                }

                                Text {
                                    visible: page.hint !== ""
                                    text: page.hint
                                    color: Theme.textBody
                                    font.pixelSize: Theme.fontSmall
                                    wrapMode: Text.Wrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: Theme.px(10)
                                    Layout.fillWidth: true
                                    StatTile {
                                        visible: !page.indeterminate
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        label: page.stage === F3Controller.Reading ? qsTr("Read speed") : qsTr("Write speed")
                                        value: page.controller.speed
                                    }
                                    StatTile {
                                        visible: !page.indeterminate    // the ring shows it then
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        label: qsTr("Elapsed")
                                        value: Theme.formatDuration(page.controller.elapsed)
                                    }
                                    StatTile {
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        label: qsTr("Started")
                                        value: page.startedText
                                    }
                                    // Keeps a lone tile a third of the row wide.
                                    Item {
                                        visible: page.indeterminate
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 2
                                    }
                                }
                            }
                        }
                    }

                    LogView {
                        id: log
                        Layout.fillWidth: true
                        Layout.fillHeight: expanded
                        text: page.controller.log
                        showText: qsTr("Show what F3 is doing")
                        hideText: qsTr("Hide what F3 is doing")
                    }

                    Item { Layout.fillHeight: true; visible: !log.expanded }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceL
            Icon {
                name: page.controller.cancellable ? "info" : "lock"
                size: 16
                color: Theme.textMuted
            }
            Text {
                text: page.controller.cancellable
                      ? qsTr("Safe to stop at any time. Your files are kept and test files are removed.")
                      : qsTr("This step can't be interrupted safely.")
                color: Theme.textMuted
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.leftMargin: -Theme.spaceS
            }
            SecondaryButton {
                visible: page.controller.cancellable
                iconName: "stop"
                text: qsTr("Stop test")
                onClicked: stopDialog.open()
            }
        }
    }

    ConfirmDialog {
        id: stopDialog
        title: qsTr("Stop the test?")
        message: qsTr("Your files are kept and the test files written so far are removed. There won't be a result.")
        confirmText: qsTr("Stop test")
        cancelText: qsTr("Keep testing")
        onAccepted: page.controller.cancel()
    }
}
