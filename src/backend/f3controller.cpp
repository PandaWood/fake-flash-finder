// SPDX-License-Identifier: GPL-3.0-or-later

#include "f3controller.h"
#include "f3output.h"

#include <QClipboard>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QLocale>
#include <QStandardPaths>
#include <cerrno>
#include <unistd.h>
#include <utility>

using namespace F3Output;

#ifndef APP_VERSION
#define APP_VERSION "dev"
#endif

namespace {
// pkexec exit codes when the user dismisses or fails the password prompt.
constexpr int kPkexecDismissed = 126;
constexpr int kPkexecNotAuthorized = 127;
// f3probe returns 100 + fake type when the drive is not genuine.
constexpr int kProbeResultBase = 100;
// A full test that verified less than this share of the drive found nothing
// wrong, but can't call the whole drive genuine.
constexpr double kGenuineCoverage = 0.9;

// The parts of a DriveModel entry that identify the hardware.
Drive driveFromMap(const QVariantMap &map)
{
    Drive d;
    d.path = map.value(QStringLiteral("path")).toString();
    d.name = map.value(QStringLiteral("name")).toString();
    d.vendor = map.value(QStringLiteral("vendor")).toString();
    d.model = map.value(QStringLiteral("model")).toString();
    d.serial = map.value(QStringLiteral("serial")).toString();
    d.sizeBytes = map.value(QStringLiteral("sizeBytes")).toLongLong();
    return d;
}

QVariantMap fullTestResultMap(const FullTestResult &r, const QString &target, qint64 driveBytes)
{
    const qint64 sector = 512;
    const qint64 ok = r.okSectors * sector;
    const qint64 lost = r.lostSectors * sector;
    const qint64 tested = ok + lost;
    const bool coversDrive = driveBytes > 0 && tested >= kGenuineCoverage * double(driveBytes);
    QVariantMap res;
    res[QStringLiteral("kind")] = QStringLiteral("full");
    res[QStringLiteral("verdict")] = lost > 0     ? QStringLiteral("counterfeit")
                                     : coversDrive ? QStringLiteral("genuine")
                                                   : QStringLiteral("verified");
    res[QStringLiteral("target")] = target;
    res[QStringLiteral("okBytes")] = double(ok);
    res[QStringLiteral("lostBytes")] = double(lost);
    res[QStringLiteral("testedBytes")] = double(tested);
    res[QStringLiteral("okText")] = formatBytes(ok);
    res[QStringLiteral("lostText")] = formatBytes(lost);
    res[QStringLiteral("testedText")] = formatBytes(tested);
    res[QStringLiteral("untestedText")] = driveBytes > tested ? formatBytes(driveBytes - tested) : QString();
    res[QStringLiteral("usableRatio")] = double(ok) / double(tested);
    res[QStringLiteral("corruptedText")] = formatBytes(r.corruptedSectors * sector);
    res[QStringLiteral("changedText")] = formatBytes(r.changedSectors * sector);
    res[QStringLiteral("overwrittenText")] = formatBytes(r.overwrittenSectors * sector);
    res[QStringLiteral("writeSpeed")] = r.writeSpeed;
    res[QStringLiteral("readSpeed")] = r.readSpeed;
    res[QStringLiteral("warnings")] = r.warnings;
    res[QStringLiteral("canFix")] = false;
    return res;
}

QVariantMap probeResultMap(const ProbeResult &r, const QString &target, bool canFix)
{
    QVariantMap res;
    res[QStringLiteral("kind")] = QStringLiteral("probe");
    res[QStringLiteral("target")] = target;
    switch (r.verdict) {
    case ProbeResult::Genuine: res[QStringLiteral("verdict")] = QStringLiteral("genuine"); break;
    case ProbeResult::Counterfeit: res[QStringLiteral("verdict")] = QStringLiteral("counterfeit"); break;
    case ProbeResult::Damaged: res[QStringLiteral("verdict")] = QStringLiteral("damaged"); break;
    default: res[QStringLiteral("verdict")] = QStringLiteral("unknown"); break;
    }
    res[QStringLiteral("fakeType")] = r.fakeType;
    res[QStringLiteral("usableBytes")] = double(r.usableBytes);
    res[QStringLiteral("announcedBytes")] = double(r.announcedBytes);
    res[QStringLiteral("usableText")] = formatBytes(r.usableBytes);
    res[QStringLiteral("announcedText")] = formatBytes(r.announcedBytes);
    res[QStringLiteral("missingText")] = (r.usableBytes >= 0 && r.announcedBytes > r.usableBytes)
                                             ? formatBytes(r.announcedBytes - r.usableBytes) : QString();
    res[QStringLiteral("usableRatio")] = (r.usableBytes >= 0 && r.announcedBytes > 0)
                                             ? double(r.usableBytes) / double(r.announcedBytes) : -1.0;
    res[QStringLiteral("blockSizeText")] = r.blockSize > 0 ? F3Controller::tr("%1 bytes").arg(r.blockSize)
                                                           : QString();
    res[QStringLiteral("moduleSize")] = r.moduleSize;
    res[QStringLiteral("cacheSize")] = r.cacheSize;
    res[QStringLiteral("probeTime")] = r.probeTime;
    res[QStringLiteral("canFix")] = canFix;
    return res;
}
}

F3Controller::F3Controller(QObject *parent)
    : QObject(parent)
{
    m_proc.setProcessChannelMode(QProcess::MergedChannels);

    connect(&m_proc, &QProcess::readyReadStandardOutput, this, [this] {
        const QString chunk = QString::fromLocal8Bit(m_proc.readAllStandardOutput());
        m_stageOutput += chunk;
        appendLog(chunk);
        const Progress p = lastProgress(chunk);
        if (p.valid)
            setProgress(p.percent / 100.0, p.speed, p.eta);
    });
    connect(&m_proc, &QProcess::finished, this, [this](int exitCode, QProcess::ExitStatus status) {
        const QString rest = QString::fromLocal8Bit(m_proc.readAllStandardOutput());
        if (!rest.isEmpty()) {
            m_stageOutput += rest;
            appendLog(rest);
        }
        const StepHandler onDone = std::exchange(m_onDone, nullptr);
        if (onDone)
            (this->*onDone)({exitCode, status == QProcess::CrashExit, applyBackspaces(m_stageOutput)});
    });
    connect(&m_proc, &QProcess::errorOccurred, this, [this](QProcess::ProcessError error) {
        if (error != QProcess::FailedToStart)
            return;
        m_onDone = nullptr;
        // Queued: ending a full test starts udisksctl on m_proc, which must
        // not happen while QProcess is still reporting this failure.
        QMetaObject::invokeMethod(this, [this, program = QFileInfo(m_proc.program()).fileName(),
                                         detail = m_proc.errorString()] {
            fail(tr("Could not start %1").arg(program), detail);
        }, Qt::QueuedConnection);
    });

    m_ticker.setInterval(1000);
    connect(&m_ticker, &QTimer::timeout, this, &F3Controller::elapsedChanged);

    detectTools();
}

F3Controller::~F3Controller()
{
    // The app is going away (normally only after a run has ended; otherwise
    // e.g. at logout). Stop the tool without reacting to its exit, and still
    // remove the full test's files, which needs no other program.
    m_proc.disconnect(this);
    if (m_proc.state() != QProcess::NotRunning) {
        m_proc.terminate();
        if (!m_proc.waitForFinished(3000))
            m_proc.kill();
    }
    if (m_cleanup == Cleanup::Pending && !m_keepTestFiles)
        removeTestFiles();
}

int F3Controller::elapsed() const
{
    return m_state == Running ? int(m_clock.elapsed() / 1000) : m_elapsedFinal;
}

bool F3Controller::cancellable() const
{
    // f3probe and f3fix run as root through pkexec and cannot be signalled by
    // us; interrupting f3probe would also leave the drive's blocks unrestored.
    return m_state == Running && (m_stage == Writing || m_stage == Reading);
}

QString F3Controller::appVersion() const
{
    return QStringLiteral(APP_VERSION);
}

QString F3Controller::toolPath(const QString &name) const
{
    // F3QT_TOOL_DIR lets tests and demos substitute fake tools.
    const QString override = qEnvironmentVariable("F3QT_TOOL_DIR");
    if (!override.isEmpty()) {
        const QString candidate = QDir(override).filePath(name);
        if (QFileInfo(candidate).isExecutable())
            return candidate;
    }
    return QStandardPaths::findExecutable(name);
}

void F3Controller::detectTools()
{
    m_hasF3 = !toolPath(QStringLiteral("f3write")).isEmpty()
              && !toolPath(QStringLiteral("f3read")).isEmpty();
    m_hasProbe = !toolPath(QStringLiteral("f3probe")).isEmpty();
    m_hasFix = !toolPath(QStringLiteral("f3fix")).isEmpty();
    m_f3Version.clear();

    const QString probe = toolPath(m_hasF3 ? QStringLiteral("f3write") : QStringLiteral("f3probe"));
    if (!probe.isEmpty()) {
        QProcess p;
        p.setProcessChannelMode(QProcess::MergedChannels);
        p.start(probe, {QStringLiteral("--version")});
        if (p.waitForFinished(3000)) {
            const double v = parseVersion(QString::fromLocal8Bit(p.readAll()));
            if (v > 0)
                m_f3Version = QString::number(v, 'f', 1);
        }
    }
    emit toolsChanged();
}

// ---------------------------------------------------------------- plumbing

void F3Controller::setState(State state)
{
    if (m_state == state)
        return;
    if (m_state == Running) {
        m_elapsedFinal = int(m_clock.elapsed() / 1000);
        m_ticker.stop();
    }
    m_state = state;
    if (m_state == Running) {
        m_clock.start();
        m_elapsedFinal = 0;
        m_ticker.start();
    }
    emit stateChanged();
    emit stageChanged();   // cancellable depends on state
    emit elapsedChanged();
}

void F3Controller::setStage(Stage stage)
{
    m_stage = stage;
    if (stage == Writing || stage == Reading || stage == Probing || stage == Fixing)
        ++m_stepIndex;
    emit stageChanged();
    setProgress(-1);
}

void F3Controller::setProgress(double progress, const QString &speed, const QString &eta)
{
    m_progress = progress;
    m_speed = speed;
    m_eta = eta;
    emit progressChanged();
}

void F3Controller::appendLog(const QString &text)
{
    // Apply backspaces across chunk boundaries so the log never shows the
    // progress line's redraw sequences.
    for (const QChar ch : text) {
        if (ch == QLatin1Char('\b')) {
            if (!m_log.isEmpty() && m_log.back() != QLatin1Char('\n'))
                m_log.chop(1);
        } else if (ch != QLatin1Char('\r')) {
            m_log.append(ch);
        }
    }
    emit logChanged();
}

void F3Controller::begin(const QString &target, int stepCount)
{
    m_cancelRequested = false;
    m_cleanup = Cleanup::None;
    m_target = target;
    m_log.clear();
    m_result.clear();
    m_errorTitle.clear();
    m_errorDetail.clear();
    m_stepIndex = 0;
    m_stepCount = stepCount;
    m_stage = NoStage;
    emit targetChanged();
    emit logChanged();
    emit resultChanged();
    emit errorChanged();
    setProgress(-1);
    setState(Running);
}

void F3Controller::runStep(Stage stage, const QString &tool, const QStringList &args,
                           bool elevated, StepHandler onDone)
{
    const QString path = toolPath(tool);
    if (path.isEmpty()) {
        fail(tr("%1 is not installed").arg(tool),
             tr("Install the f3 package (for example: sudo apt install f3) and try again."));
        return;
    }

    QString program = path;
    QStringList fullArgs = args;
    if (elevated && ::geteuid() != 0) {
        const QString pkexec = toolPath(QStringLiteral("pkexec"));
        if (pkexec.isEmpty()) {
            fail(tr("Administrator access unavailable"),
                 tr("pkexec was not found, so %1 cannot get access to the drive. "
                    "Install polkit, or run this program as root.").arg(tool));
            return;
        }
        fullArgs.prepend(path);
        program = pkexec;
    }

    // Make f3's messages predictable for the parser regardless of user locale.
    QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    env.insert(QStringLiteral("LC_ALL"), QStringLiteral("C"));
    m_proc.setProcessEnvironment(env);

    setStage(stage);
    m_stageOutput.clear();
    m_onDone = onDone;
    appendLog(QStringLiteral("\n$ %1 %2\n").arg(QFileInfo(program).fileName(), fullArgs.join(QLatin1Char(' '))));
    m_proc.start(program, fullArgs);
}

void F3Controller::fail(const QString &title, const QString &detail)
{
    end({Failed, title, detail, {}});
}

void F3Controller::cancelWith(const QString &title, const QString &detail)
{
    end({Cancelled, title, detail, {}});
}

void F3Controller::finish(const QVariantMap &result)
{
    end({Finished, {}, {}, result});
}

void F3Controller::end(const Outcome &outcome)
{
    switch (m_cleanup) {
    case Cleanup::None:
        apply(outcome);
        return;
    case Cleanup::Running:
        // The cleanup's own unmount couldn't run; the run's outcome stands.
        appendLog(tr("\nNote: the drive could not be unmounted automatically.\n"));
        m_cleanup = Cleanup::None;
        apply(m_outcome);
        return;
    case Cleanup::Pending:
        break;
    }

    // However a full test ends, its test files go (unless kept) and a drive
    // the app mounted is unmounted again, before the outcome is shown.
    m_outcome = outcome;
    m_cleanup = Cleanup::Running;
    if (!m_keepTestFiles) {
        setStage(CleaningUp);
        if (const int removed = removeTestFiles())
            appendLog(tr("\nRemoved %n test file(s) from the drive.\n", nullptr, removed));
    }
    if (!m_weMounted) {
        m_cleanup = Cleanup::None;
        apply(m_outcome);
        return;
    }
    m_weMounted = false;
    runStep(Unmounting, QStringLiteral("udisksctl"),
            {QStringLiteral("unmount"), QStringLiteral("-b"), m_device}, false,
            &F3Controller::onCleanupUnmounted);
}

void F3Controller::apply(const Outcome &outcome)
{
    if (outcome.state == Finished) {
        m_result = outcome.result;
        m_result.insert(QStringLiteral("finishedAt"), QDateTime::currentDateTime());
        emit resultChanged();
        setProgress(1);
    } else {
        m_errorTitle = outcome.errorTitle;
        m_errorDetail = outcome.errorDetail;
        emit errorChanged();
    }
    m_stage = NoStage;
    setState(outcome.state);
}

void F3Controller::cancel()
{
    if (!cancellable())
        return;
    m_cancelRequested = true;
    m_proc.terminate();
}

void F3Controller::reset()
{
    if (m_state == Running)
        return;
    m_stage = NoStage;
    m_errorTitle.clear();
    m_errorDetail.clear();
    emit errorChanged();
    setState(Idle);
}

// Maps f3 failures that apply to every tool. Returns true if it ended the run.
bool F3Controller::explainCommonError(int exitCode, const QString &output)
{
    if (exitCode == kPkexecDismissed || exitCode == kPkexecNotAuthorized) {
        // Not an error: the user closed the password prompt (or wasn't allowed).
        cancelWith(tr("Test cancelled"),
                   tr("The password prompt was closed. Nothing on the drive was changed."));
        return true;
    }
    if (output.contains(QLatin1String("Out of memory"))) {
        fail(tr("Not enough memory"),
             tr("f3probe ran out of memory. Try again with \"Use less memory\" enabled."));
        return true;
    }
    if (output.contains(QLatin1String("is a partition of disk device"))) {
        fail(tr("This is a partition, not a disk"),
             tr("Quick probe has to run on the whole drive (for example /dev/sdb, not /dev/sdb1)."));
        return true;
    }
    if (output.contains(QLatin1String("is not backed by a USB device"))) {
        fail(tr("Not a USB drive"),
             tr("f3probe only supports USB drives. Use the full test for SD cards in built-in "
                "readers and other devices."));
        return true;
    }
    if (output.contains(QLatin1String("doesn't have access to")) || exitCode == EACCES) {
        fail(tr("Permission denied"),
             tr("The drive could not be accessed. It may be write-protected or in use."));
        return true;
    }
    if (exitCode == ENOENT) {
        fail(tr("Drive not found"),
             tr("The drive no longer exists. It may have been unplugged."));
        return true;
    }
    if (exitCode == EROFS) {
        fail(tr("Drive is read-only"),
             tr("The drive is mounted read-only or its write-protect switch is on."));
        return true;
    }
    return false;
}

// ---------------------------------------------------------------- full test

void F3Controller::startFullTest(const QVariantMap &drive, bool useCachedFiles, bool keepTestFiles)
{
    if (m_state == Running)
        return;
    m_mode = QStringLiteral("full");
    m_device = drive.value(QStringLiteral("volumePath")).toString();
    m_mountPoint = drive.value(QStringLiteral("volumeMountPoint")).toString();
    m_driveBytes = drive.value(QStringLiteral("sizeBytes"), -1).toLongLong();
    m_useCached = useCachedFiles;
    m_keepTestFiles = keepTestFiles;
    m_writeOutput.clear();
    m_weMounted = false;
    m_lastSector = -1;

    begin(m_device, 2);
    m_cleanup = Cleanup::Pending;

    if (!m_mountPoint.isEmpty()) {
        fullTestWrite();
        return;
    }
    runStep(Mounting, QStringLiteral("udisksctl"),
            {QStringLiteral("mount"), QStringLiteral("-b"), m_device}, false,
            &F3Controller::onMounted);
}

void F3Controller::onMounted(const StepResult &r)
{
    if (r.exitCode != 0) {
        fail(tr("Could not mount the drive"),
             r.output.trimmed().isEmpty() ? tr("udisksctl failed to mount %1.").arg(m_device)
                                          : r.output.trimmed());
        return;
    }
    // "Mounted /dev/sdc1 at /media/user/LABEL" (older versions add a period)
    const int at = r.output.lastIndexOf(QLatin1String(" at "));
    QString mp = at >= 0 ? r.output.mid(at + 4).trimmed() : QString();
    if (mp.endsWith(QLatin1Char('.')) && !QFileInfo(mp).isDir())
        mp.chop(1);
    if (!QFileInfo(mp).isDir()) {
        fail(tr("Could not mount the drive"),
             tr("The drive was mounted but its location could not be determined."));
        return;
    }
    m_mountPoint = mp;
    m_weMounted = true;
    fullTestWrite();
}

void F3Controller::fullTestWrite()
{
    if (m_useCached && !testFiles().isEmpty()) {
        appendLog(tr("\nUsing test files already on the drive; skipping the write step.\n"));
        ++m_stepIndex;
        fullTestRead();
        return;
    }
    runStep(Writing, QStringLiteral("f3write"),
            {QStringLiteral("--show-progress=1"), m_mountPoint}, false,
            &F3Controller::onWriteFinished);
}

void F3Controller::onWriteFinished(const StepResult &r)
{
    m_writeOutput = r.output;
    if (m_cancelRequested || r.crashed) {
        cancelWith({}, {});   // stopped by the user
        return;
    }
    if (r.output.contains(QLatin1String("No space!")) || r.exitCode == ENOSPC) {
        fail(tr("The drive is full"),
             tr("The full test needs free space to write its test files. "
                "Delete some files or reformat the drive, then try again."));
        return;
    }
    if (r.exitCode != 0) {
        if (!explainCommonError(r.exitCode, r.output))
            fail(tr("Writing test data failed"),
                 tr("f3write stopped with exit code %1. See the log for details.").arg(r.exitCode));
        return;
    }
    fullTestRead();
}

void F3Controller::fullTestRead()
{
    runStep(Reading, QStringLiteral("f3read"),
            {QStringLiteral("--show-progress=1"), m_mountPoint}, false,
            &F3Controller::onReadFinished);
}

void F3Controller::onReadFinished(const StepResult &r)
{
    if (m_cancelRequested || r.crashed) {
        cancelWith({}, {});   // stopped by the user
        return;
    }
    const FullTestResult result = parseFullTest(m_writeOutput, r.output);
    if (r.exitCode != 0 || !result.valid) {
        if (!explainCommonError(r.exitCode, r.output))
            fail(tr("Verifying test data failed"),
                 tr("f3read stopped with exit code %1. See the log for details.").arg(r.exitCode));
        return;
    }
    if (result.okSectors + result.lostSectors == 0) {
        fail(tr("No test data found"),
             tr("There were no test files to verify. Turn off \"Use test files "
                "already on the drive\" and run the test again."));
        return;
    }
    finish(fullTestResultMap(result, m_target, m_driveBytes));
}

void F3Controller::onCleanupUnmounted(const StepResult &r)
{
    if (r.exitCode != 0)
        appendLog(tr("\nNote: the drive could not be unmounted automatically.\n"));
    m_cleanup = Cleanup::None;
    apply(m_outcome);
}

// The files f3write creates in the mount point (1.h2w, 2.h2w, ...).
QStringList F3Controller::testFiles() const
{
    if (m_mountPoint.isEmpty())
        return {};
    QStringList files = QDir(m_mountPoint).entryList({QStringLiteral("*.h2w")}, QDir::Files);
    files.removeIf([](const QString &f) { return !isTestFileName(f); });
    return files;
}

int F3Controller::removeTestFiles()
{
    const QStringList files = testFiles();
    QDir dir(m_mountPoint);
    for (const QString &f : files)
        dir.remove(f);
    return int(files.size());
}

// ---------------------------------------------------------------- probe & fix

bool F3Controller::confirmDrive(const QString &path, const Drive &expected)
{
    const std::optional<Drive> now = DriveModel::lookup(path);
    if (!now) {
        fail(tr("Drive not found"),
             tr("%1 is no longer connected. Plug the drive in and choose it again.").arg(path));
        return false;
    }
    if (!sameHardware(*now, expected)) {
        fail(tr("The drive has changed"),
             tr("%1 is now a different drive (%2). Nothing was done to it. "
                "Choose the drive again on the first page.").arg(path, now->name));
        return false;
    }
    return true;
}

void F3Controller::startProbe(const QVariantMap &drive, bool minMemory, bool destructive)
{
    if (m_state == Running)
        return;
    const Drive chosen = driveFromMap(drive);
    m_mode = QStringLiteral("probe");
    m_device = chosen.path;
    m_lastSector = -1;
    m_probeResult.clear();
    begin(m_device, 1);

    // The drive may have been swapped since it was chosen.
    if (!confirmDrive(m_device, chosen))
        return;
    m_probedDrive = chosen;

    m_probeArgs.clear();
    if (minMemory)
        m_probeArgs << QStringLiteral("--min-memory");
    if (destructive)
        m_probeArgs << QStringLiteral("--destructive");
    m_probeArgs << QStringLiteral("--time-ops") << m_device;

    m_toUnmount = drive.value(QStringLiteral("mountedPartitions")).toStringList();
    unmountNextOrProbe();
}

// Unmounts the drive's partitions one at a time, then probes.
void F3Controller::unmountNextOrProbe()
{
    if (m_toUnmount.isEmpty()) {
        runStep(Probing, QStringLiteral("f3probe"), m_probeArgs, true, &F3Controller::onProbeFinished);
        return;
    }
    runStep(Unmounting, QStringLiteral("udisksctl"),
            {QStringLiteral("unmount"), QStringLiteral("-b"), m_toUnmount.first()}, false,
            &F3Controller::onPartitionUnmounted);
}

void F3Controller::onPartitionUnmounted(const StepResult &r)
{
    if (r.exitCode != 0) {
        fail(tr("Could not unmount %1").arg(m_toUnmount.first()),
             r.output.trimmed().isEmpty() ? tr("Close any files or windows using the drive and try again.")
                                          : r.output.trimmed());
        return;
    }
    m_toUnmount.removeFirst();
    unmountNextOrProbe();
}

void F3Controller::onProbeFinished(const StepResult &r)
{
    if (r.crashed) {
        fail(tr("The probe was interrupted"),
             tr("f3probe stopped unexpectedly. Data on the drive may not have been restored."));
        return;
    }
    const bool isVerdict = r.exitCode == 0
                           || (r.exitCode > kProbeResultBase && r.exitCode < kProbeResultBase + 10);
    if (!isVerdict) {
        if (!explainCommonError(r.exitCode, r.output))
            fail(tr("The probe failed"),
                 tr("f3probe stopped with exit code %1. See the log for details.").arg(r.exitCode));
        return;
    }

    const ProbeResult probe = parseProbe(r.output);
    m_lastSector = probe.lastSector;
    m_probeResult = probeResultMap(probe, m_target,
                                   probe.verdict == ProbeResult::Counterfeit && probe.lastSector > 0 && m_hasFix);
    finish(m_probeResult);
}

void F3Controller::startFix()
{
    if (m_state == Running || m_lastSector <= 0 || m_device.isEmpty())
        return;
    m_mode = QStringLiteral("fix");
    begin(m_device, 1);

    // f3fix rewrites the partition table: never on a drive that wasn't probed.
    if (!confirmDrive(m_device, m_probedDrive))
        return;

    runStep(Fixing, QStringLiteral("f3fix"),
            {QStringLiteral("--last-sec=%1").arg(m_lastSector), m_device}, true,
            &F3Controller::onFixFinished);
}

void F3Controller::onFixFinished(const StepResult &r)
{
    if (r.exitCode != 0) {
        if (!explainCommonError(r.exitCode, r.output))
            fail(tr("Fixing the drive failed"),
                 tr("f3fix stopped with exit code %1. See the log for details.").arg(r.exitCode));
        return;
    }
    QVariantMap res = m_probeResult;
    res[QStringLiteral("kind")] = QStringLiteral("fix");
    res[QStringLiteral("canFix")] = false;
    m_lastSector = -1;
    finish(res);
}

// ---------------------------------------------------------------- report

QString F3Controller::reportText() const
{
    const QVariantMap &r = m_result;
    if (r.isEmpty())
        return QString();
    QStringList lines;
    const QString kind = r.value(QStringLiteral("kind")).toString();
    const QString verdict = r.value(QStringLiteral("verdict")).toString();
    lines << tr("Fake Flash Finder report — %1").arg(r.value(QStringLiteral("finishedAt")).toDateTime()
                                              .toString(Qt::ISODate));
    lines << tr("Target: %1").arg(r.value(QStringLiteral("target")).toString());
    lines << tr("Test: %1").arg(kind == QLatin1String("full") ? tr("Full test (f3write + f3read)")
                                : kind == QLatin1String("fix") ? tr("Fix (f3fix)")
                                                               : tr("Quick probe (f3probe)"));
    lines << tr("Result: %1").arg(verdict);
    auto add = [&](const QString &label, const QString &key) {
        const QString v = r.value(key).toString();
        if (!v.isEmpty())
            lines << QStringLiteral("%1: %2").arg(label, v);
    };
    // Sizes with the exact byte count, which reads the same whichever way
    // "GB" is counted (the log below uses F3's binary units).
    auto addSize = [&](const QString &label, const QString &textKey, const QString &bytesKey) {
        const QString v = r.value(textKey).toString();
        const qint64 bytes = r.value(bytesKey, -1).toLongLong();
        if (v.isEmpty())
            return;
        if (bytes >= 0)
            lines << tr("%1: %2 (%3 bytes)").arg(label, v, QLocale().toString(bytes));
        else
            lines << QStringLiteral("%1: %2").arg(label, v);
    };
    if (kind == QLatin1String("full")) {
        addSize(tr("Data OK"), QStringLiteral("okText"), QStringLiteral("okBytes"));
        addSize(tr("Data lost"), QStringLiteral("lostText"), QStringLiteral("lostBytes"));
        add(tr("Write speed"), QStringLiteral("writeSpeed"));
        add(tr("Read speed"), QStringLiteral("readSpeed"));
    } else {
        add(tr("Fake type"), QStringLiteral("fakeType"));
        addSize(tr("Announced size"), QStringLiteral("announcedText"), QStringLiteral("announcedBytes"));
        addSize(tr("Usable size"), QStringLiteral("usableText"), QStringLiteral("usableBytes"));
        add(tr("Block size"), QStringLiteral("blockSizeText"));
        add(tr("Module"), QStringLiteral("moduleSize"));
        add(tr("Probe time"), QStringLiteral("probeTime"));
    }
    if (!m_f3Version.isEmpty())
        lines << tr("f3 version: %1").arg(m_f3Version);
    return lines.join(QLatin1Char('\n'));
}

void F3Controller::copyReport() const
{
    if (auto *cb = QGuiApplication::clipboard())
        cb->setText(reportText() + QStringLiteral("\n\n") + m_log.trimmed() + QLatin1Char('\n'));
}
