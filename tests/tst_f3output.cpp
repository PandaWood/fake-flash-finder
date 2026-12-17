// SPDX-License-Identifier: GPL-3.0-or-later
#include "f3output.h"
#include "drivemodel.h"

#include <QFile>
#include <QtTest>

using namespace F3Output;

static QString fixture(const char *name)
{
    QFile f(QStringLiteral(FIXTURE_DIR "/") + QLatin1String(name));
    if (!f.open(QIODevice::ReadOnly))
        qFatal("missing fixture %s", name);
    return QString::fromUtf8(f.readAll());
}

class TestF3Output : public QObject
{
    Q_OBJECT
private slots:
    void backspaces()
    {
        QCOMPARE(applyBackspaces(QStringLiteral("abc\b\bX")), QStringLiteral("aX"));
        QCOMPARE(applyBackspaces(QStringLiteral("line\n\b\bnext")), QStringLiteral("line\nnext"));
        QCOMPARE(applyBackspaces(QStringLiteral("10% \b\b\b\b   \b\b\bok")), QStringLiteral("ok"));
    }

    void progress()
    {
        const Progress p = lastProgress(fixture("f3read-1file.txt"));
        QVERIFY(p.valid);
        QCOMPARE(p.percent, 100.0);
        QCOMPARE(p.speed, QStringLiteral("994.17 MB/s"));
        QCOMPARE(p.eta, QStringLiteral("0s"));

        const Progress q = lastProgress(QStringLiteral("12.50% -- 3.20 MB/s -- 1:02:03"));
        QVERIFY(q.valid);
        QCOMPARE(q.eta, QStringLiteral("1:02:03"));
        const Progress b = lastProgress(QStringLiteral("0.00% -- 512.00 Byte/s"));
        QVERIFY(b.valid);
        QCOMPARE(b.speed, QStringLiteral("512.00 Byte/s"));
        QVERIFY(b.eta.isEmpty());
        QVERIFY(!lastProgress(QStringLiteral("Creating file 1.h2w ... ")).valid);
    }

    void sizes()
    {
        QCOMPARE(parseSize(QStringLiteral("1.00 GB")), qint64(1) << 30);
        QCOMPARE(parseSize(QStringLiteral("512.00 Byte")), qint64(512));
        QCOMPARE(parseSize(QStringLiteral("2.50 KB (5 blocks)")), qint64(2560));
        QCOMPARE(parseSize(QStringLiteral("n/a")), qint64(-1));
    }

    void probeCounterfeit()
    {
        const ProbeResult r = parseProbe(fixture("f3probe-counterfeit.txt"));
        QCOMPARE(r.verdict, ProbeResult::Counterfeit);
        QCOMPARE(r.fakeType, QStringLiteral("limbo"));
        QCOMPARE(r.lastSector, qint64(16477878));
        QCOMPARE(r.blockSize, qint64(512));
        QCOMPARE(r.usableBytes, qint64(16477879) * 512);
        QCOMPARE(r.announcedBytes, qint64(31457280) * 512);
        QCOMPARE(r.moduleSize, QStringLiteral("16.00 GB"));
        QCOMPARE(r.probeTime, QStringLiteral("1'13\""));
    }

    void probeGenuine()
    {
        const ProbeResult r = parseProbe(fixture("f3probe-genuine.txt"));
        QCOMPARE(r.verdict, ProbeResult::Genuine);
        QCOMPARE(r.lastSector, qint64(-1));
        QCOMPARE(r.usableBytes, r.announcedBytes);
        QCOMPARE(r.cacheSize, QStringLiteral("1.00 MB"));
    }

    void fullTest()
    {
        const FullTestResult r = parseFullTest(fixture("f3write-1file.txt"), fixture("f3read-1file.txt"));
        QVERIFY(r.valid);
        QCOMPARE(r.freeSpace, QStringLiteral("7.71 GB"));
        QCOMPARE(r.okSectors, qint64(2097152));
        QCOMPARE(r.lostSectors, qint64(0));
        QCOMPARE(r.overwrittenSectors, qint64(0));
        QVERIFY(r.writeSpeed.endsWith(QLatin1String("/s")));
        QCOMPARE(r.readSpeed, QStringLiteral("976.17 MB/s"));
        QVERIFY(r.warnings.isEmpty());
    }

    void fullTestLost()
    {
        const QString read = QStringLiteral(
            "  Data OK: 6.00 GB (12582912 sectors)\n"
            "Data LOST: 1.00 GB (2097152 sectors)\n"
            "\t       Corrupted: 1.00 GB (2097152 sectors)\n"
            "\tSlightly changed: 0.00 Byte (0 sectors)\n"
            "\t     Overwritten: 0.00 Byte (0 sectors)\n"
            "WARNING: Not all data was read due to I/O error(s)\n"
            "Average reading speed: 20.10 MB/s\n");
        const FullTestResult r = parseFullTest(QString(), read);
        QVERIFY(r.valid);
        QCOMPARE(r.lostSectors, qint64(2097152));
        QCOMPARE(r.corruptedSectors, qint64(2097152));
        QCOMPARE(r.warnings, QStringList{QStringLiteral("Not all data was read due to I/O error(s)")});
    }

    void version()
    {
        QCOMPARE(parseVersion(QStringLiteral("F3 Write 9.0\n")), 9.0);
        QCOMPARE(parseVersion(fixture("f3probe-genuine.txt")), 9.0);
        QCOMPARE(parseVersion(QStringLiteral("nothing")), 0.0);
    }

    void testFileNames()
    {
        QVERIFY(isTestFileName(QStringLiteral("1.h2w")));
        QVERIFY(isTestFileName(QStringLiteral("123.h2w")));
        QVERIFY(!isTestFileName(QStringLiteral("notes.h2w")));
        QVERIFY(!isTestFileName(QStringLiteral("1.h2w.bak")));
        QVERIFY(!isTestFileName(QStringLiteral(".h2w")));
        QVERIFY(!isTestFileName(QStringLiteral("1a.h2w")));
    }

    void lsblkFiltersInternalDisks()
    {
        QFile f(QStringLiteral(FIXTURE_DIR "/lsblk-mixed.json"));
        QVERIFY(f.open(QIODevice::ReadOnly));
        const QList<Drive> drives = DriveModel::parseLsblk(f.readAll());

        QStringList paths;
        for (const Drive &d : drives)
            paths << d.path;
        // sata disk, loop, zram, the empty card reader and the USB disk holding / are excluded.
        QCOMPARE(paths, (QStringList{QStringLiteral("/dev/sdc"), QStringLiteral("/dev/sde"),
                                     QStringLiteral("/dev/mmcblk9")}));

        const Drive &stick = drives.at(0);
        QCOMPARE(stick.name, QStringLiteral("SanDisk Ultra Fit"));
        QCOMPARE(stick.volumePath, QStringLiteral("/dev/sdc1"));
        QCOMPARE(stick.volumeMountPoint, QStringLiteral("/media/user/STICK"));
        QCOMPARE(stick.mountedPartitions, QStringList{QStringLiteral("/dev/sdc1")});

        const Drive &superfloppy = drives.at(1);
        QCOMPARE(superfloppy.volumePath, QStringLiteral("/dev/sde"));   // filesystem on the whole disk
        QCOMPARE(superfloppy.volumeFsType, QStringLiteral("exfat"));
        QVERIFY(superfloppy.mountedPartitions.isEmpty());

        const Drive &sd = drives.at(2);
        QCOMPARE(sd.name, QStringLiteral("SD card"));
        QCOMPARE(sd.volumePath, QStringLiteral("/dev/mmcblk9p1"));
    }
};

QTEST_GUILESS_MAIN(TestF3Output)
#include "tst_f3output.moc"
