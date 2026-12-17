// SPDX-License-Identifier: GPL-3.0-or-later
//
// Pure parsing helpers for the text that the f3 command line tools print.
// Kept free of QObject/QProcess so they can be unit tested with captured
// output (see tests/tst_f3output.cpp).

#ifndef F3OUTPUT_H
#define F3OUTPUT_H

#include <QString>
#include <QStringList>
#include <QtGlobal>

namespace F3Output {

// Applies the terminal backspace sequences f3 uses to redraw its progress
// line ("\b\b\b   \b\b\b"), so the text reads like a finished terminal log.
QString applyBackspaces(const QString &raw);

struct Progress
{
    bool valid = false;
    double percent = 0;     // 0..100
    QString speed;          // e.g. "25.30 MB/s"
    QString eta;            // e.g. "1:23" or "45s"; empty until f3 has an estimate
};

// Finds the most recent "12.34% -- 25.30 MB/s -- 1:23" progress report.
Progress lastProgress(const QString &raw);

// f3 prints sizes as "<value> <unit>" with binary multiples (1024) labelled
// KB/MB/GB/TB. Returns bytes, or -1 if the text is not a size.
qint64 parseSize(const QString &text);

// Formats a byte count the way people read drive capacities (decimal GB),
// e.g. 15997075456 -> "16.0 GB".
QString formatBytes(qint64 bytes);

struct ProbeResult
{
    enum Verdict { Unknown, Genuine, Damaged, Counterfeit };
    Verdict verdict = Unknown;
    QString fakeType;           // "limbo", "wraparound", "chain"
    qint64 usableBytes = -1;
    qint64 announcedBytes = -1;
    QString moduleSize;         // e.g. "2.00 TB"
    QString cacheSize;          // e.g. "0.00 Byte"
    qint64 blockSize = -1;      // bytes
    qint64 lastSector = -1;     // for "f3fix --last-sec=N"
    QString probeTime;          // e.g. "1'13\""
};

// Parses the output of f3probe 8.x-10.x.
ProbeResult parseProbe(const QString &output);

struct FullTestResult
{
    bool valid = false;
    QString freeSpace;          // from f3write, as printed
    qint64 okSectors = -1;
    qint64 lostSectors = -1;
    qint64 corruptedSectors = -1;
    qint64 changedSectors = -1;
    qint64 overwrittenSectors = -1;
    QString writeSpeed;         // e.g. "12.30 MB/s"
    QString readSpeed;
    QStringList warnings;
};

// Parses the combined output of f3write followed by f3read.
FullTestResult parseFullTest(const QString &writeOutput, const QString &readOutput);

// True for the names f3write gives its test files: 1.h2w, 2.h2w, ...
bool isTestFileName(const QString &fileName);

// Extracts the version from "F3 probe 9.0" style headers. Returns 0 if absent.
double parseVersion(const QString &output);

} // namespace F3Output

#endif // F3OUTPUT_H
