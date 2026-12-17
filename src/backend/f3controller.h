// SPDX-License-Identifier: GPL-3.0-or-later
//
// Runs the f3 tools for the QML front end and exposes their progress and
// results as properties.
//
// Privilege model: the app itself runs as the normal user.
//  * Full test (f3write + f3read) works on a mounted filesystem. Removable
//    drives are mounted with `udisksctl`, which needs no root.
//  * Quick probe (f3probe) and fix (f3fix) need raw device access, so they are
//    started through `pkexec`, which shows the desktop's polkit prompt.

#ifndef F3CONTROLLER_H
#define F3CONTROLLER_H

#include <QElapsedTimer>
#include <QObject>
#include <QProcess>
#include <QTimer>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include "drivemodel.h"

class F3Controller : public QObject
{
    Q_OBJECT
    QML_ELEMENT

public:
    enum State { Idle, Running, Finished, Failed, Cancelled };
    Q_ENUM(State)

    enum Stage { NoStage, Mounting, Writing, Reading, Probing, Fixing, Unmounting, CleaningUp };
    Q_ENUM(Stage)

    Q_PROPERTY(State state READ state NOTIFY stateChanged)
    Q_PROPERTY(Stage stage READ stage NOTIFY stageChanged)
    Q_PROPERTY(int stepIndex READ stepIndex NOTIFY stageChanged)
    Q_PROPERTY(int stepCount READ stepCount NOTIFY stageChanged)
    Q_PROPERTY(double progress READ progress NOTIFY progressChanged)   // 0..1, < 0 = indeterminate
    Q_PROPERTY(QString speed READ speed NOTIFY progressChanged)
    Q_PROPERTY(QString eta READ eta NOTIFY progressChanged)
    Q_PROPERTY(int elapsed READ elapsed NOTIFY elapsedChanged)         // seconds
    Q_PROPERTY(bool cancellable READ cancellable NOTIFY stageChanged)
    Q_PROPERTY(QString target READ target NOTIFY targetChanged)
    Q_PROPERTY(QString mode READ mode NOTIFY targetChanged)            // "full", "probe", "fix"
    Q_PROPERTY(QString log READ log NOTIFY logChanged)
    Q_PROPERTY(QVariantMap result READ result NOTIFY resultChanged)
    Q_PROPERTY(QString errorTitle READ errorTitle NOTIFY errorChanged)
    Q_PROPERTY(QString errorDetail READ errorDetail NOTIFY errorChanged)

    Q_PROPERTY(bool hasF3 READ hasF3 NOTIFY toolsChanged)
    Q_PROPERTY(bool hasProbe READ hasProbe NOTIFY toolsChanged)
    Q_PROPERTY(bool hasFix READ hasFix NOTIFY toolsChanged)
    Q_PROPERTY(QString f3Version READ f3Version NOTIFY toolsChanged)
    Q_PROPERTY(QString appVersion READ appVersion CONSTANT)

    explicit F3Controller(QObject *parent = nullptr);
    ~F3Controller() override;

    State state() const { return m_state; }
    Stage stage() const { return m_stage; }
    int stepIndex() const { return m_stepIndex; }
    int stepCount() const { return m_stepCount; }
    double progress() const { return m_progress; }
    QString speed() const { return m_speed; }
    QString eta() const { return m_eta; }
    int elapsed() const;
    bool cancellable() const;
    QString target() const { return m_target; }
    QString mode() const { return m_mode; }
    QString log() const { return m_log; }
    QVariantMap result() const { return m_result; }
    QString errorTitle() const { return m_errorTitle; }
    QString errorDetail() const { return m_errorDetail; }
    bool hasF3() const { return m_hasF3; }
    bool hasProbe() const { return m_hasProbe; }
    bool hasFix() const { return m_hasFix; }
    QString f3Version() const { return m_f3Version; }
    QString appVersion() const;

    // `drive` is a DriveModel entry (DriveModel::get()).

    // Full test: fill free space with f3write, verify with f3read. Runs on the
    // drive's volume; if it isn't mounted, it is mounted with udisksctl first
    // and unmounted again afterwards.
    Q_INVOKABLE void startFullTest(const QVariantMap &drive, bool useCachedFiles, bool keepTestFiles);

    // Quick probe of the whole disk with f3probe. Its mounted partitions are
    // unmounted first. Refuses to run if the drive is no longer the one chosen.
    Q_INVOKABLE void startProbe(const QVariantMap &drive, bool minMemory, bool destructive);

    // Runs f3fix with the last good sector reported by the previous probe.
    // Refuses to run if the drive is no longer the one that was probed.
    Q_INVOKABLE void startFix();

    Q_INVOKABLE void cancel();
    Q_INVOKABLE void reset();
    Q_INVOKABLE QString reportText() const;
    Q_INVOKABLE void copyReport() const;
    Q_INVOKABLE void detectTools();

signals:
    void stateChanged();
    void stageChanged();
    void progressChanged();
    void elapsedChanged();
    void targetChanged();
    void logChanged();
    void resultChanged();
    void errorChanged();
    void toolsChanged();

private:
    // How a tool run ended, as handed to the step's handler.
    struct StepResult
    {
        int exitCode = 0;
        bool crashed = false;
        QString output;     // with backspaces applied
    };
    using StepHandler = void (F3Controller::*)(const StepResult &);

    // How a whole run ends. Every run ends through end(), exactly once.
    struct Outcome
    {
        State state = Finished;
        QString errorTitle;
        QString errorDetail;
        QVariantMap result;
    };

    void begin(const QString &target, int stepCount);
    // Runs one tool and calls `onDone` when it exits.
    void runStep(Stage stage, const QString &tool, const QStringList &args, bool elevated,
                 StepHandler onDone);
    void setStage(Stage stage);
    void setState(State state);
    void setProgress(double progress, const QString &speed = QString(), const QString &eta = QString());
    void appendLog(const QString &text);

    void fail(const QString &title, const QString &detail);
    // Ends the run as Cancelled (nothing was done to the drive), with an explanation.
    void cancelWith(const QString &title, const QString &detail);
    void finish(const QVariantMap &result);
    // Ends the run. A full test first removes its test files and unmounts.
    void end(const Outcome &outcome);
    void apply(const Outcome &outcome);

    // Full test, in order.
    void onMounted(const StepResult &r);
    void fullTestWrite();
    void onWriteFinished(const StepResult &r);
    void fullTestRead();
    void onReadFinished(const StepResult &r);
    void onCleanupUnmounted(const StepResult &r);
    QStringList testFiles() const;
    int removeTestFiles();       // returns how many were removed

    // Probe and fix, in order.
    void unmountNextOrProbe();
    void onPartitionUnmounted(const StepResult &r);
    void onProbeFinished(const StepResult &r);
    void onFixFinished(const StepResult &r);
    // Checks that `path` still holds `expected`; ends the run if not.
    bool confirmDrive(const QString &path, const Drive &expected);

    QString toolPath(const QString &name) const;
    bool explainCommonError(int exitCode, const QString &output);

    QProcess m_proc;
    StepHandler m_onDone = nullptr;
    QString m_stageOutput;
    QTimer m_ticker;
    QElapsedTimer m_clock;
    int m_elapsedFinal = 0;
    bool m_cancelRequested = false;

    State m_state = Idle;
    Stage m_stage = NoStage;
    int m_stepIndex = 0;
    int m_stepCount = 0;
    double m_progress = -1;
    QString m_speed;
    QString m_eta;
    QString m_target;
    QString m_log;
    QVariantMap m_result;
    QString m_errorTitle;
    QString m_errorDetail;

    QString m_mode;              // "full", "probe", "fix"
    QString m_device;            // block device under test

    // Full test bookkeeping
    QString m_mountPoint;
    qint64 m_driveBytes = -1;    // size of the whole drive, to judge how much was tested
    bool m_weMounted = false;
    bool m_keepTestFiles = false;
    bool m_useCached = false;
    enum class Cleanup { None, Pending, Running };
    Cleanup m_cleanup = Cleanup::None;  // Pending from the start of a full test until it ends
    Outcome m_outcome;                  // the full test's outcome, held while cleanup runs
    QString m_writeOutput;

    // Probe and fix bookkeeping
    QStringList m_toUnmount;
    QStringList m_probeArgs;     // f3probe arguments, for after the unmounts
    Drive m_probedDrive;         // what was at m_device when it was probed
    QVariantMap m_probeResult;   // the probe's result, kept for the fix
    qint64 m_lastSector = -1;    // from the last probe, for f3fix

    bool m_hasF3 = false;
    bool m_hasProbe = false;
    bool m_hasFix = false;
    QString m_f3Version;
};

#endif // F3CONTROLLER_H
