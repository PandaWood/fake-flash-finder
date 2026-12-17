// SPDX-License-Identifier: GPL-3.0-or-later

#include "f3output.h"

#include <QRegularExpression>
#include <QLocale>
#include <cmath>

namespace F3Output {

QString applyBackspaces(const QString &raw)
{
    QString out;
    out.reserve(raw.size());
    for (const QChar ch : raw) {
        if (ch == QLatin1Char('\b')) {
            if (!out.isEmpty() && out.back() != QLatin1Char('\n'))
                out.chop(1);
        } else if (ch != QLatin1Char('\r')) {
            out.append(ch);
        }
    }
    return out;
}

Progress lastProgress(const QString &raw)
{
    // f3 redraws "%.2f%% -- %.2f %s/s" optionally followed by " -- <eta>".
    static const QRegularExpression re(
        QStringLiteral(R"((\d+(?:\.\d+)?)% -- (\d+(?:\.\d+)? [KMGTPE]?B(?:yte)?/s)(?: -- ((?:\d+:)?\d+(?::\d+)?s?))?)"));
    Progress p;
    auto it = re.globalMatch(raw);
    while (it.hasNext()) {
        const auto m = it.next();
        p.valid = true;
        p.percent = m.captured(1).toDouble();
        p.speed = m.captured(2);
        p.eta = m.captured(3);
    }
    return p;
}

qint64 parseSize(const QString &text)
{
    static const QRegularExpression re(
        QStringLiteral(R"(^\s*(\d+(?:\.\d+)?)\s*(Byte|Bytes|B|KB|MB|GB|TB|PB|EB)\b)"),
        QRegularExpression::CaseInsensitiveOption);
    const auto m = re.match(text);
    if (!m.hasMatch())
        return -1;
    const double value = m.captured(1).toDouble();
    const QString unit = m.captured(2).toUpper();
    int power = 0;
    if (unit == QLatin1String("KB")) power = 1;
    else if (unit == QLatin1String("MB")) power = 2;
    else if (unit == QLatin1String("GB")) power = 3;
    else if (unit == QLatin1String("TB")) power = 4;
    else if (unit == QLatin1String("PB")) power = 5;
    else if (unit == QLatin1String("EB")) power = 6;
    return qint64(std::llround(value * std::pow(1024.0, power)));
}

QString formatBytes(qint64 bytes)
{
    if (bytes < 0)
        return QString();
    return QLocale().formattedDataSize(bytes, 1, QLocale::DataSizeSIFormat);
}

static QString lineValue(const QString &output, const QString &tag)
{
    const int p = output.indexOf(tag);
    if (p < 0)
        return QString();
    const int start = p + tag.size();
    int end = output.indexOf(QLatin1Char('\n'), start);
    if (end < 0)
        end = output.size();
    return output.mid(start, end - start).trimmed();
}

// "7.48 GB (15687680 blocks)" -> 15687680
static qint64 parenCount(const QString &value)
{
    static const QRegularExpression re(QStringLiteral(R"(\((\d+) (?:blocks|sectors)\))"));
    const auto m = re.match(value);
    return m.hasMatch() ? m.captured(1).toLongLong() : -1;
}

// "7.48 GB (15687680 blocks)" -> "7.48 GB"
static QString beforeParen(const QString &value)
{
    const int p = value.indexOf(QLatin1String(" ("));
    return (p >= 0 ? value.left(p) : value).trimmed();
}

ProbeResult parseProbe(const QString &output)
{
    ProbeResult r;

    static const QRegularExpression counterfeitRe(
        QStringLiteral(R"(Bad news: The device `[^']*' is a counterfeit of type (\w+))"));
    static const QRegularExpression fixRe(QStringLiteral(R"(f3fix --last-sec=(\d+))"));

    if (output.contains(QLatin1String("Good news: The device"))) {
        r.verdict = ProbeResult::Genuine;
    } else if (const auto m = counterfeitRe.match(output); m.hasMatch()) {
        r.verdict = ProbeResult::Counterfeit;
        r.fakeType = m.captured(1);
    } else if (output.contains(QLatin1String("Bad news: The device"))
               && output.contains(QLatin1String("is damaged"))) {
        r.verdict = ProbeResult::Damaged;
    }

    if (const auto m = fixRe.match(output); m.hasMatch())
        r.lastSector = m.captured(1).toLongLong();

    // Physical block size: "512.00 Byte (2^9 Bytes)"
    const QString block = lineValue(output, QStringLiteral("Physical block size:"));
    static const QRegularExpression orderRe(QStringLiteral(R"(\(2\^(\d+) Bytes\))"));
    if (const auto m = orderRe.match(block); m.hasMatch())
        r.blockSize = qint64(1) << m.captured(1).toInt();

    const QString usable = lineValue(output, QStringLiteral("*Usable* size:"));
    const QString announced = lineValue(output, QStringLiteral("Announced size:"));
    const qint64 usableBlocks = parenCount(usable);
    const qint64 announcedBlocks = parenCount(announced);
    if (r.blockSize > 0 && usableBlocks >= 0)
        r.usableBytes = usableBlocks * r.blockSize;
    else
        r.usableBytes = parseSize(usable);
    if (r.blockSize > 0 && announcedBlocks >= 0)
        r.announcedBytes = announcedBlocks * r.blockSize;
    else
        r.announcedBytes = parseSize(announced);

    r.moduleSize = beforeParen(lineValue(output, QStringLiteral("Module:")));
    r.cacheSize = beforeParen(lineValue(output, QStringLiteral("Approximate cache size:")));
    r.probeTime = lineValue(output, QStringLiteral("Probe time:"));
    return r;
}

FullTestResult parseFullTest(const QString &writeOutput, const QString &readOutput)
{
    FullTestResult r;
    const QString w = applyBackspaces(writeOutput);
    const QString rd = applyBackspaces(readOutput);

    r.freeSpace = lineValue(w, QStringLiteral("Free space:"));
    r.writeSpeed = lineValue(w, QStringLiteral("Average writing speed:"));

    r.okSectors = parenCount(lineValue(rd, QStringLiteral("Data OK:")));
    r.lostSectors = parenCount(lineValue(rd, QStringLiteral("Data LOST:")));
    r.corruptedSectors = parenCount(lineValue(rd, QStringLiteral("Corrupted:")));
    r.changedSectors = parenCount(lineValue(rd, QStringLiteral("Slightly changed:")));
    r.overwrittenSectors = parenCount(lineValue(rd, QStringLiteral("Overwritten:")));
    r.readSpeed = lineValue(rd, QStringLiteral("Average reading speed:"));
    r.valid = r.okSectors >= 0 && r.lostSectors >= 0;

    static const QRegularExpression warnRe(QStringLiteral(R"(^WARNING: (.+)$)"),
                                           QRegularExpression::MultilineOption);
    for (const QString &text : {w, rd}) {
        auto it = warnRe.globalMatch(text);
        while (it.hasNext())
            r.warnings << it.next().captured(1).trimmed();
    }
    return r;
}

bool isTestFileName(const QString &fileName)
{
    static const QRegularExpression re(QStringLiteral(R"(^\d+\.h2w$)"));
    return re.match(fileName).hasMatch();
}

double parseVersion(const QString &output)
{
    static const QRegularExpression re(QStringLiteral(R"(F3 \w+ (\d+(?:\.\d+)?))"));
    const auto m = re.match(output);
    return m.hasMatch() ? m.captured(1).toDouble() : 0;
}

} // namespace F3Output
