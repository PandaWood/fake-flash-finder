// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import F3Qt

Item {
    id: page

    required property F3Controller controller
    property var drive: null            // the drive that was tested, for its name

    signal doneRequested()
    signal retryRequested()

    readonly property var r: controller.result
    readonly property string kind: r.kind ?? ""
    readonly property string verdict: r.verdict ?? ""
    readonly property bool failed: controller.state === F3Controller.Failed
    readonly property bool cancelled: controller.state === F3Controller.Cancelled
    readonly property bool finished: controller.state === F3Controller.Finished

    // Colour meanings: green = good drive, orange = the test found a bad drive,
    // blue = fixed, grey = nothing was done to the drive, red = the app failed.
    readonly property string outcome: {
        if (failed) return "error";
        if (cancelled) return "neutral";
        if (kind === "fix") return "fixed";
        if (verdict === "genuine" || verdict === "verified") return "good";
        if (verdict === "counterfeit" || verdict === "damaged") return "bad";
        return "neutral";
    }
    readonly property color outcomeColor: outcome === "good" ? Theme.success
                                        : outcome === "bad" ? Theme.caution
                                        : outcome === "fixed" ? Theme.accent
                                        : outcome === "error" ? Theme.danger : Theme.neutral
    readonly property color outcomeSoft: outcome === "good" ? Theme.successSoft
                                       : outcome === "bad" ? Theme.cautionSoft
                                       : outcome === "fixed" ? Theme.accentSoft
                                       : outcome === "error" ? Theme.dangerSoft : Theme.neutralSoft
    readonly property string outcomeIcon: outcome === "good" ? "check"
                                        : outcome === "bad" ? "shieldAlert"
                                        : outcome === "fixed" ? "tool"
                                        : outcome === "error" ? "alert"
                                        : controller.errorTitle !== "" ? "lock" : "stop"

    readonly property string headline: {
        if (failed) return controller.errorTitle;
        if (cancelled) return controller.errorTitle !== "" ? controller.errorTitle : qsTr("Test stopped");
        if (kind === "fix") return qsTr("Drive fixed");
        if (verdict === "genuine") return qsTr("This drive is genuine");
        if (verdict === "verified") return qsTr("All tested data verified");
        if (verdict === "counterfeit")
            return kind === "full" ? qsTr("Data was lost") : qsTr("This drive is fake");
        if (verdict === "damaged") return qsTr("This drive is damaged");
        return qsTr("Test finished");
    }
    readonly property string summary: {
        if (failed || (cancelled && controller.errorTitle !== "")) return controller.errorDetail;
        if (cancelled) return qsTr("Your files are kept and the test files were removed. There is no result.");
        if (kind === "fix")
            return qsTr("It now shows its real size, %1. Format it with your disk manager before you use it.")
                   .arg(r.usableText ?? "");
        if (kind === "full") {
            if (verdict === "genuine")
                return qsTr("All %1 of test data was written and read back intact.").arg(r.testedText ?? "");
            // Only part of the drive was free (or reused test files covered only part of it).
            if (verdict === "verified")
                return (r.untestedText ?? "") !== ""
                       ? qsTr("All %1 of test data was written and read back intact. The other %2 of the drive "
                              + "wasn't tested, so it isn't confirmed genuine.").arg(r.testedText ?? "").arg(r.untestedText)
                       : qsTr("All %1 of test data was written and read back intact. The rest of the drive "
                              + "wasn't tested.").arg(r.testedText ?? "");
            return qsTr("%1 of the %2 written didn't read back correctly. Don't trust it with important files.")
                   .arg(r.lostText ?? "").arg(r.testedText ?? "");
        }
        if (verdict === "genuine")
            return qsTr("It really holds the %1 it claims.").arg(r.announcedText ?? "");
        if (verdict === "counterfeit")
            return qsTr("It says it holds %1, but only %2 really stores data. Anything saved past that is silently lost.")
                   .arg(r.announcedText ?? "").arg(r.usableText ?? "");
        if (verdict === "damaged")
            return qsTr("The drive didn't respond reliably. It may be failing.");
        return "";
    }

    function copyReport() {
        page.controller.copyReport();
        copied.restart();
    }
    Timer { id: copied; interval: 1600 }

    ConfirmDialog {
        id: fixDialog
        title: qsTr("Fix this drive?")
        message: qsTr("The drive will be set to its real size, %1. "
                    + "<b>Everything on it will be erased.</b>")
                 .arg(page.r.usableText ?? "")
        confirmText: qsTr("Erase and fix")
        danger: true
        destructive: true
        onAccepted: page.controller.startFix()
    }

    // A suggested next step, e.g. asking for a refund.
    component NextStep: Rectangle {
        id: step
        property string iconName
        property string title
        property string text
        property string buttonText
        property bool wide: false       // alone in its row: button beside the text
        signal activated()
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.fillHeight: true
        implicitHeight: stepCol.implicitHeight + Theme.px(18) * 2
        radius: Theme.radius
        color: Theme.surface
        border.color: Theme.border
        RowLayout {
            id: stepCol
            anchors.fill: parent
            anchors.margins: Theme.px(18)
            spacing: Theme.spaceL
            ColumnLayout {
                spacing: Theme.spaceS
                Layout.fillWidth: true
                RowLayout {
                    spacing: Theme.spaceM - Theme.px(2)
                    Icon { name: step.iconName; size: 20; color: Theme.accent }
                    Text {
                        text: step.title
                        color: Theme.text
                        font.pixelSize: Theme.fontBody + Theme.px(1)
                        font.weight: Font.DemiBold
                    }
                }
                Text {
                    text: step.text
                    color: Theme.textBody
                    font.pixelSize: Theme.fontSmall
                    wrapMode: Text.Wrap
                    lineHeight: 1.1
                    Layout.fillWidth: true
                }
                Item { Layout.fillHeight: true; visible: !step.wide }
                SecondaryButton {
                    visible: !step.wide
                    text: step.buttonText
                    onClicked: step.activated()
                    Layout.topMargin: Theme.px(3)
                }
            }
            SecondaryButton {
                visible: step.wide
                text: step.buttonText
                onClicked: step.activated()
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.pageMarginX
        anchors.rightMargin: Theme.pageMarginX
        anchors.topMargin: Theme.pageMarginTop - Theme.px(4)
        anchors.bottomMargin: Theme.pageMarginBottom - Theme.px(4)
        spacing: Theme.spaceM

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
                    spacing: Theme.spaceM

                    // The verdict
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: hero.implicitHeight + Theme.px(18) * 2
                        radius: Theme.radiusLarge
                        color: page.outcomeSoft

                        RowLayout {
                            id: hero
                            anchors.fill: parent
                            anchors.topMargin: Theme.px(18)
                            anchors.bottomMargin: Theme.px(18)
                            anchors.leftMargin: Theme.px(24)
                            anchors.rightMargin: Theme.px(24)
                            spacing: Theme.px(20)

                            Rectangle {
                                implicitWidth: Theme.px(55); implicitHeight: Theme.px(55); radius: width / 2
                                color: page.outcomeColor
                                Icon {
                                    anchors.centerIn: parent
                                    name: page.outcomeIcon
                                    size: 28
                                    strokeWidth: page.outcomeIcon === "check" ? 2.4 : 2
                                    color: Theme.dark ? Theme.bg : "#ffffff"
                                }
                                scale: page.visible ? 1 : 0.6
                                Behavior on scale { NumberAnimation { duration: 350; easing.type: Easing.OutBack } }
                            }
                            ColumnLayout {
                                spacing: Theme.px(5)
                                Layout.fillWidth: true
                                Text {
                                    text: page.headline
                                    color: Theme.text
                                    font.pixelSize: Theme.fontHero
                                    font.weight: Font.Bold
                                    wrapMode: Text.Wrap
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: page.summary
                                    visible: text !== ""
                                    color: Theme.textBody
                                    font.pixelSize: Theme.fontBody
                                    wrapMode: Text.Wrap
                                    lineHeight: 1.15
                                    Layout.fillWidth: true
                                }
                                Text {
                                    visible: page.finished && (page.r.target ?? "") !== ""
                                    text: qsTr("%1 · %2 · finished in %3")
                                          .arg(page.drive ? page.drive.name : (page.r.target ?? ""))
                                          .arg(page.kind === "full" ? qsTr("Full test") : page.kind === "fix" ? qsTr("Drive fix") : qsTr("Quick probe"))
                                          .arg(Theme.formatDuration(page.controller.elapsed))
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.fontCaption
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }

                    // Claimed against real capacity, plus speeds for the full test
                    Rectangle {
                        visible: page.finished && page.kind !== "fix" && (page.r.usableRatio ?? -1) >= 0
                        Layout.fillWidth: true
                        implicitHeight: details.implicitHeight + Theme.px(20) * 2
                        radius: Theme.radiusLarge
                        color: Theme.surface
                        border.color: Theme.border

                        ColumnLayout {
                            id: details
                            anchors.fill: parent
                            anchors.topMargin: Theme.px(20)
                            anchors.bottomMargin: Theme.px(20)
                            anchors.leftMargin: Theme.px(24)
                            anchors.rightMargin: Theme.px(24)
                            spacing: Theme.spaceL

                            CapacityBar {
                                Layout.fillWidth: true
                                ratio: Math.max(0, page.r.usableRatio ?? 0)
                                claimLabel: page.kind === "full" ? qsTr("Written") : qsTr("It claims")
                                claimValue: page.kind === "full" ? (page.r.testedText ?? "") : (page.r.announcedText ?? "")
                                realLabel: page.kind === "full" ? qsTr("Read back intact") : qsTr("It really has")
                                realValue: page.kind === "full" ? (page.r.okText ?? "") : (page.r.usableText ?? "")
                                missingText: page.kind === "full" ? qsTr("%1 lost").arg(page.r.lostText ?? "")
                                                                  : qsTr("%1 missing").arg(page.r.missingText ?? "")
                            }

                            Text {
                                visible: page.kind === "full"
                                text: qsTr("Write speed %1  ·  Read speed %2")
                                      .arg(page.r.writeSpeed ?? "—").arg(page.r.readSpeed ?? "—")
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontSmall
                                font.features: { "tnum": 1 }
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // What to do about a bad drive
                    Text {
                        visible: page.finished && page.outcome === "bad"
                        text: qsTr("What you can do")
                        color: Theme.text
                        font.pixelSize: Theme.fontHeading + Theme.px(0.5)
                        font.weight: Font.DemiBold
                        Layout.topMargin: Theme.px(4)
                    }
                    RowLayout {
                        visible: page.finished && page.outcome === "bad"
                        spacing: Theme.spaceM + Theme.px(1)
                        Layout.fillWidth: true
                        Layout.fillHeight: false    // as tall as the taller card, no more

                        NextStep {
                            iconName: "copy"
                            title: qsTr("Ask for a refund")
                            text: qsTr("Copy the report and send it to the seller as proof.")
                            buttonText: copied.running ? qsTr("Copied") : qsTr("Copy report")
                            wide: !(page.r.canFix ?? false)
                            onActivated: page.copyReport()
                        }
                        NextStep {
                            visible: page.r.canFix ?? false
                            iconName: "tool"
                            title: qsTr("Make it safe to use")
                            text: qsTr("Shrink it to its real %1 so it stops losing files. This erases the drive.")
                                  .arg(page.r.usableText ?? "")
                            buttonText: qsTr("Fix drive…")
                            onActivated: fixDialog.open()
                        }
                    }

                    LogView {
                        id: log
                        Layout.fillWidth: true
                        Layout.fillHeight: expanded
                        text: page.controller.log
                        expanded: page.failed
                    }

                    Item { Layout.fillHeight: true; visible: !log.expanded }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceS

            SecondaryButton {
                visible: page.finished && page.outcome !== "bad"
                iconName: "copy"
                text: copied.running ? qsTr("Copied") : qsTr("Copy report")
                onClicked: page.copyReport()
            }
            Item { Layout.fillWidth: true }
            SecondaryButton {
                visible: page.failed || page.cancelled
                iconName: "refresh"
                text: qsTr("Try again")
                onClicked: page.retryRequested()
            }
            PrimaryButton {
                text: qsTr("Test another drive")
                onClicked: page.doneRequested()
            }
        }
    }
}
