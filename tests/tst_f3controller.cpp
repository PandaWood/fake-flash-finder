// SPDX-License-Identifier: GPL-3.0-or-later
//
// Runs whole tests through F3Controller with the fake tools in
// tests/fake-tools: every way a run can end, and what it leaves behind.

#include "drivemodel.h"
#include "f3controller.h"

#include <QDir>
#include <QFile>
#include <QTemporaryDir>
#include <QtTest>
#include <memory>
#include <unistd.h>

class TestF3Controller : public QObject
{
    Q_OBJECT

    std::unique_ptr<QTemporaryDir> m_root;      // FAKE_ROOT: the fake mount point lives here

    QString mountDir() const { return m_root->filePath(QStringLiteral("mnt")); }
    bool mounted() const { return QFile::exists(m_root->filePath(QStringLiteral("mounted"))); }
    bool hasFile(const QString &name) const { return QFile::exists(QDir(mountDir()).filePath(name)); }

    void touch(const QString &name)
    {
        QDir().mkpath(mountDir());
        QFile f(QDir(mountDir()).filePath(name));
        QVERIFY(f.open(QIODevice::WriteOnly));
    }

    // The fake USB stick as DriveModel hands it to QML.
    static QVariantMap fakeDrive()
    {
        const std::optional<Drive> d = DriveModel::lookup(QStringLiteral("/dev/sdz"));
        if (!d)
            qFatal("fake lsblk did not list /dev/sdz");
        return {
            {QStringLiteral("path"), d->path},
            {QStringLiteral("name"), d->name},
            {QStringLiteral("vendor"), d->vendor},
            {QStringLiteral("model"), d->model},
            {QStringLiteral("serial"), d->serial},
            {QStringLiteral("sizeBytes"), d->sizeBytes},
            {QStringLiteral("volumePath"), d->volumePath},
            {QStringLiteral("volumeMountPoint"), d->volumeMountPoint},
            {QStringLiteral("mountedPartitions"), d->mountedPartitions},
        };
    }

    static void waitUntilDone(F3Controller &c)
    {
        QTRY_VERIFY_WITH_TIMEOUT(c.state() != F3Controller::Running, 30000);
    }

private slots:
    void initTestCase()
    {
        qputenv("F3QT_TOOL_DIR", FAKE_TOOLS_DIR);
        qputenv("FAKE_SECONDS", "1");
    }

    void init()
    {
        m_root = std::make_unique<QTemporaryDir>();
        QVERIFY(m_root->isValid());
        qputenv("FAKE_ROOT", m_root->path().toLocal8Bit());
        for (const char *knob : {"FAKE_LOST", "FAKE_VERDICT", "FAKE_PKEXEC_DENY", "FAKE_SERIAL"})
            qunsetenv(knob);
        qputenv("F3QT_TOOL_DIR", FAKE_TOOLS_DIR);
    }

    void fullTestCleansUpAfterItself()
    {
        touch(QStringLiteral("notes.h2w"));     // not F3's: must survive
        F3Controller c;
        c.startFullTest(fakeDrive(), false, false);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Finished);
        QCOMPARE(c.result().value(QStringLiteral("verdict")).toString(), QStringLiteral("genuine"));
        QVERIFY(!hasFile(QStringLiteral("1.h2w")));
        QVERIFY(!hasFile(QStringLiteral("2.h2w")));
        QVERIFY(hasFile(QStringLiteral("notes.h2w")));
        QVERIFY(!mounted());
    }

    void fullTestKeepsFilesWhenAsked()
    {
        F3Controller c;
        c.startFullTest(fakeDrive(), false, true);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Finished);
        QVERIFY(hasFile(QStringLiteral("1.h2w")));
        QVERIFY(!mounted());
    }

    void fullTestCancelCleansUp()
    {
        touch(QStringLiteral("7.h2w"));         // left over from an earlier run
        F3Controller c;
        c.startFullTest(fakeDrive(), false, false);
        QTRY_COMPARE_WITH_TIMEOUT(c.stage(), F3Controller::Writing, 10000);
        QVERIFY(c.cancellable());
        c.cancel();
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Cancelled);
        QVERIFY(c.errorTitle().isEmpty());
        QVERIFY(!hasFile(QStringLiteral("7.h2w")));
        QVERIFY(!mounted());
    }

    void fullTestLostData()
    {
        qputenv("FAKE_LOST", "1");
        F3Controller c;
        c.startFullTest(fakeDrive(), false, false);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Finished);
        QCOMPARE(c.result().value(QStringLiteral("verdict")).toString(), QStringLiteral("counterfeit"));
    }

    void fullTestOfPartOfTheDrive()
    {
        QVariantMap drive = fakeDrive();
        drive[QStringLiteral("sizeBytes")] = 2 * drive.value(QStringLiteral("sizeBytes")).toLongLong();
        F3Controller c;
        c.startFullTest(drive, false, false);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Finished);
        QCOMPARE(c.result().value(QStringLiteral("verdict")).toString(), QStringLiteral("verified"));
        QVERIFY(!c.result().value(QStringLiteral("untestedText")).toString().isEmpty());
    }

    void fullTestUnmountsWhenAToolCannotStart()
    {
        // Every fake tool, except an f3read that can't be executed.
        QTemporaryDir tools;
        const QDir fake(QStringLiteral(FAKE_TOOLS_DIR));
        for (const QString &f : fake.entryList(QDir::Files))
            if (f != QLatin1String("f3read"))
                QVERIFY(QFile::link(fake.filePath(f), QDir(tools.path()).filePath(f)));
        QFile broken(QDir(tools.path()).filePath(QStringLiteral("f3read")));
        QVERIFY(broken.open(QIODevice::WriteOnly));
        broken.write("#!/nonexistent/interpreter\n");
        broken.close();
        broken.setPermissions(broken.permissions() | QFile::ExeOwner);
        qputenv("F3QT_TOOL_DIR", tools.path().toLocal8Bit());

        F3Controller c;
        c.startFullTest(fakeDrive(), false, false);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Failed);
        QCOMPARE(c.errorTitle(), QStringLiteral("Could not start f3read"));
        QVERIFY(!hasFile(QStringLiteral("1.h2w")));
        QVERIFY(!mounted());
    }

    void probeUnmountsPartitionsFirst()
    {
        QFile marker(m_root->filePath(QStringLiteral("mounted")));
        QVERIFY(marker.open(QIODevice::WriteOnly));
        marker.close();
        QVariantMap drive = fakeDrive();
        QCOMPARE(drive.value(QStringLiteral("mountedPartitions")).toStringList(),
                 QStringList{QStringLiteral("/dev/sdz1")});

        F3Controller c;
        c.startProbe(drive, false, false);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Finished);
        QVERIFY(!mounted());
        QVERIFY(c.log().contains(QLatin1String("unmount -b /dev/sdz1")));
    }

    void probeDismissedPasswordIsCancelled()
    {
        if (::geteuid() == 0)
            QSKIP("Running as root: the controller doesn't use pkexec, so there is no prompt to dismiss.");
        qputenv("FAKE_PKEXEC_DENY", "1");
        F3Controller c;
        c.startProbe(fakeDrive(), false, false);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Cancelled);
        QCOMPARE(c.errorTitle(), QStringLiteral("Test cancelled"));
    }

    void probeRefusesASwappedDrive()
    {
        const QVariantMap chosen = fakeDrive();
        qputenv("FAKE_SERIAL", "SOMEONE-ELSES");
        F3Controller c;
        c.startProbe(chosen, false, false);
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Failed);
        QCOMPARE(c.errorTitle(), QStringLiteral("The drive has changed"));
        QVERIFY(!c.log().contains(QLatin1String("f3probe")));
    }

    void probeThenFix()
    {
        F3Controller c;
        c.startProbe(fakeDrive(), false, false);
        waitUntilDone(c);
        QCOMPARE(c.result().value(QStringLiteral("verdict")).toString(), QStringLiteral("counterfeit"));
        QVERIFY(c.result().value(QStringLiteral("canFix")).toBool());

        c.startFix();
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Finished);
        QCOMPARE(c.result().value(QStringLiteral("kind")).toString(), QStringLiteral("fix"));
        QVERIFY(c.log().contains(QLatin1String("--last-sec=16477878 /dev/sdz")));
    }

    void fixRefusesASwappedDrive()
    {
        F3Controller c;
        c.startProbe(fakeDrive(), false, false);
        waitUntilDone(c);
        QVERIFY(c.result().value(QStringLiteral("canFix")).toBool());

        qputenv("FAKE_SERIAL", "SOMEONE-ELSES");    // another stick now at /dev/sdz
        c.startFix();
        waitUntilDone(c);
        QCOMPARE(c.state(), F3Controller::Failed);
        QCOMPARE(c.errorTitle(), QStringLiteral("The drive has changed"));
        QVERIFY(!c.log().contains(QLatin1String("f3fix")));
    }

    void fixRefusesAnUnpluggedDrive()
    {
        F3Controller c;
        c.startProbe(fakeDrive(), false, false);
        waitUntilDone(c);

        qputenv("FAKE_DRIVES", "0");
        c.startFix();
        waitUntilDone(c);
        qunsetenv("FAKE_DRIVES");
        QCOMPARE(c.state(), F3Controller::Failed);
        QCOMPARE(c.errorTitle(), QStringLiteral("Drive not found"));
    }
};

QTEST_GUILESS_MAIN(TestF3Controller)
#include "tst_f3controller.moc"
