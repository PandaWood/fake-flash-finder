// SPDX-License-Identifier: GPL-3.0-or-later

#include "drivemodel.h"
#include "f3output.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>
#include <QStandardPaths>

namespace {

const QStringList kLsblkColumns = {
    QStringLiteral("NAME"), QStringLiteral("PATH"), QStringLiteral("TYPE"),
    QStringLiteral("SIZE"), QStringLiteral("VENDOR"), QStringLiteral("MODEL"),
    QStringLiteral("SERIAL"), QStringLiteral("TRAN"), QStringLiteral("RM"),
    QStringLiteral("HOTPLUG"), QStringLiteral("RO"), QStringLiteral("FSTYPE"),
    QStringLiteral("LABEL"), QStringLiteral("MOUNTPOINTS"),
};

// Filesystems f3write can fill. Anything else (LUKS, swap, LVM...) is skipped.
const QStringList kWritableFs = {
    QStringLiteral("vfat"), QStringLiteral("exfat"), QStringLiteral("ntfs"),
    QStringLiteral("ntfs3"), QStringLiteral("ext2"), QStringLiteral("ext3"),
    QStringLiteral("ext4"), QStringLiteral("btrfs"), QStringLiteral("xfs"),
    QStringLiteral("f2fs"), QStringLiteral("hfsplus"), QStringLiteral("udf"),
};

QString lsblkProgram()
{
    const QString override = qEnvironmentVariable("F3QT_TOOL_DIR");
    if (!override.isEmpty()) {
        const QString candidate = QDir(override).filePath(QStringLiteral("lsblk"));
        if (QFileInfo(candidate).isExecutable())
            return candidate;
    }
    return QStandardPaths::findExecutable(QStringLiteral("lsblk"));
}

qint64 jsonSize(const QJsonValue &v)
{
    // lsblk -b reports numbers, but older versions report strings.
    return v.isString() ? v.toString().toLongLong() : qint64(v.toDouble());
}

bool jsonBool(const QJsonValue &v)
{
    if (v.isBool())
        return v.toBool();
    const QString s = v.toString();
    return s == QLatin1String("1") || s == QLatin1String("true");
}

QString firstMountPoint(const QJsonObject &o)
{
    for (const QJsonValue &mp : o.value(QStringLiteral("mountpoints")).toArray())
        if (mp.isString() && !mp.toString().isEmpty())
            return mp.toString();
    const QJsonValue single = o.value(QStringLiteral("mountpoint"));
    return single.isString() ? single.toString() : QString();
}

// Built-in eMMC storage also appears as mmcblkN; only SD cards are removable.
bool isEmbeddedMmc(const QString &name)
{
    QFile f(QStringLiteral("/sys/block/%1/device/type").arg(name));
    return f.open(QIODevice::ReadOnly) && f.readAll().trimmed() == "MMC";
}

// Never offer a disk that holds the running system.
bool hostsSystem(const QJsonObject &disk)
{
    static const QStringList systemMounts = {
        QStringLiteral("/"), QStringLiteral("/boot"), QStringLiteral("/boot/efi"),
        QStringLiteral("/efi"), QStringLiteral("/home"), QStringLiteral("/usr"),
        QStringLiteral("/var"), QStringLiteral("[SWAP]"),
    };
    QList<QJsonObject> pending{disk};
    while (!pending.isEmpty()) {
        const QJsonObject o = pending.takeLast();
        for (const QJsonValue &mp : o.value(QStringLiteral("mountpoints")).toArray())
            if (systemMounts.contains(mp.toString()))
                return true;
        if (systemMounts.contains(o.value(QStringLiteral("mountpoint")).toString()))
            return true;
        for (const QJsonValue &c : o.value(QStringLiteral("children")).toArray())
            pending << c.toObject();
    }
    return false;
}

bool isCandidate(const QJsonObject &o)
{
    if (o.value(QStringLiteral("type")).toString() != QLatin1String("disk"))
        return false;
    if (jsonSize(o.value(QStringLiteral("size"))) <= 0)
        return false;   // e.g. a card reader with no card inserted
    if (hostsSystem(o))
        return false;
    const QString name = o.value(QStringLiteral("name")).toString();
    if (name.startsWith(QLatin1String("mmcblk")) && isEmbeddedMmc(name))
        return false;
    const QString tran = o.value(QStringLiteral("tran")).toString();
    if (tran == QLatin1String("usb") || tran == QLatin1String("mmc"))
        return true;
    if (tran == QLatin1String("sata") || tran == QLatin1String("nvme")
        || tran == QLatin1String("ata") || tran == QLatin1String("sas"))
        return false;   // internal disks, even if the kernel flags them hotplug
    if (name.startsWith(QLatin1String("mmcblk")))
        return true;    // built-in SD reader on older lsblk without TRAN=mmc
    return jsonBool(o.value(QStringLiteral("rm")));
}

QStringList lsblkArgs()
{
    return {QStringLiteral("-J"), QStringLiteral("-b"),
            QStringLiteral("-o"), kLsblkColumns.join(QLatin1Char(','))};
}

} // namespace

bool sameHardware(const Drive &a, const Drive &b)
{
    return a.path == b.path && a.vendor == b.vendor && a.model == b.model
           && a.serial == b.serial && a.sizeBytes == b.sizeBytes;
}

DriveModel::DriveModel(QObject *parent)
    : QAbstractListModel(parent)
{
    m_debounce.setSingleShot(true);
    m_debounce.setInterval(600);   // udev creates nodes in bursts
    connect(&m_debounce, &QTimer::timeout, this, &DriveModel::refresh);

    // Hot-plug: device nodes appear and disappear here.
    for (const QString &dir : {QStringLiteral("/dev/disk/by-id"), QStringLiteral("/dev")})
        if (QFileInfo(dir).isDir())
            m_watcher.addPath(dir);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] { m_debounce.start(); });

    // Mount state changes do not touch /dev, so also poll gently.
    m_poll.setInterval(4000);
    connect(&m_poll, &QTimer::timeout, this, &DriveModel::refresh);
    m_poll.start();

    refresh();
}

int DriveModel::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : int(m_drives.size());
}

QVariant DriveModel::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() >= m_drives.size())
        return {};
    const Drive &d = m_drives.at(index.row());
    switch (role) {
    case PathRole: return d.path;
    case NameRole: return d.name;
    case VendorRole: return d.vendor;
    case ModelRole: return d.model;
    case SerialRole: return d.serial;
    case TransportRole: return d.transport;
    case SizeBytesRole: return double(d.sizeBytes);
    case SizeTextRole: return F3Output::formatBytes(d.sizeBytes);
    case ReadOnlyRole: return d.readOnly;
    case VolumePathRole: return d.volumePath;
    case VolumeLabelRole: return d.volumeLabel;
    case VolumeFsTypeRole: return d.volumeFsType;
    case VolumeMountPointRole: return d.volumeMountPoint;
    case MountedPartitionsRole: return d.mountedPartitions;
    case PartitionsRole: return d.partitions;
    default: return {};
    }
}

QHash<int, QByteArray> DriveModel::roleNames() const
{
    return {
        {PathRole, "path"},
        {NameRole, "name"},
        {VendorRole, "vendor"},
        {ModelRole, "model"},
        {SerialRole, "serial"},
        {TransportRole, "transport"},
        {SizeBytesRole, "sizeBytes"},
        {SizeTextRole, "sizeText"},
        {ReadOnlyRole, "readOnly"},
        {VolumePathRole, "volumePath"},
        {VolumeLabelRole, "volumeLabel"},
        {VolumeFsTypeRole, "volumeFsType"},
        {VolumeMountPointRole, "volumeMountPoint"},
        {MountedPartitionsRole, "mountedPartitions"},
        {PartitionsRole, "partitions"},
    };
}

QVariantMap DriveModel::get(int row) const
{
    QVariantMap map;
    if (row < 0 || row >= m_drives.size())
        return map;
    const QModelIndex idx = index(row);
    const auto roles = roleNames();
    for (auto it = roles.cbegin(); it != roles.cend(); ++it)
        map.insert(QString::fromUtf8(it.value()), data(idx, it.key()));
    return map;
}

int DriveModel::indexOfPath(const QString &path) const
{
    for (int i = 0; i < m_drives.size(); ++i)
        if (m_drives.at(i).path == path)
            return i;
    return -1;
}

void DriveModel::refresh()
{
    if (m_refreshing)
        return;
    const QString program = lsblkProgram();
    if (program.isEmpty()) {
        m_lsblkAvailable = false;
        apply({});
        emit countChanged();
        return;
    }
    m_refreshing = true;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::finished, this, [this, proc](int exitCode, QProcess::ExitStatus status) {
        m_refreshing = false;
        if (status == QProcess::NormalExit && exitCode == 0)
            apply(parseLsblk(proc->readAllStandardOutput()));
        proc->deleteLater();
    });
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError e) {
        if (e == QProcess::FailedToStart) {
            m_refreshing = false;
            m_lsblkAvailable = false;
            proc->deleteLater();
        }
    });
    proc->start(program, lsblkArgs());
}

std::optional<Drive> DriveModel::lookup(const QString &path)
{
    const QString program = lsblkProgram();
    if (program.isEmpty() || path.isEmpty())
        return std::nullopt;
    QProcess proc;
    proc.start(program, lsblkArgs());
    if (!proc.waitForFinished(5000) || proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0)
        return std::nullopt;
    for (const Drive &d : parseLsblk(proc.readAllStandardOutput()))
        if (d.path == path)
            return d;
    return std::nullopt;
}

QList<Drive> DriveModel::parseLsblk(const QByteArray &json)
{
    QList<Drive> drives;
    const QJsonArray devices = QJsonDocument::fromJson(json).object()
                                   .value(QStringLiteral("blockdevices")).toArray();
    for (const QJsonValue &v : devices) {
        const QJsonObject o = v.toObject();
        if (!isCandidate(o))
            continue;

        Drive d;
        d.path = o.value(QStringLiteral("path")).toString();
        if (d.path.isEmpty())
            d.path = QStringLiteral("/dev/") + o.value(QStringLiteral("name")).toString();
        d.vendor = o.value(QStringLiteral("vendor")).toString().trimmed();
        d.model = o.value(QStringLiteral("model")).toString().trimmed().replace(QLatin1Char('_'), QLatin1Char(' '));
        d.serial = o.value(QStringLiteral("serial")).toString().trimmed();
        d.transport = o.value(QStringLiteral("tran")).toString();
        if (d.transport.isEmpty() && o.value(QStringLiteral("name")).toString().startsWith(QLatin1String("mmcblk")))
            d.transport = QStringLiteral("mmc");   // older lsblk leaves TRAN empty for SD cards
        d.sizeBytes = jsonSize(o.value(QStringLiteral("size")));
        d.readOnly = jsonBool(o.value(QStringLiteral("ro")));

        if (!d.vendor.isEmpty() && !d.model.startsWith(d.vendor, Qt::CaseInsensitive))
            d.name = d.vendor + QLatin1Char(' ') + d.model;
        else
            d.name = d.model;
        d.name = d.name.trimmed();
        if (d.name.isEmpty())
            d.name = d.transport == QLatin1String("mmc") ? QObject::tr("SD card")
                                                         : QObject::tr("USB drive");

        // Candidate volumes: the disk itself (no partition table) or its partitions.
        QList<QJsonObject> volumes;
        if (!o.value(QStringLiteral("fstype")).toString().isEmpty())
            volumes << o;
        for (const QJsonValue &c : o.value(QStringLiteral("children")).toArray())
            volumes << c.toObject();

        qint64 bestSize = -1;
        for (const QJsonObject &p : volumes) {
            const QString ppath = p.value(QStringLiteral("path")).toString().isEmpty()
                ? QStringLiteral("/dev/") + p.value(QStringLiteral("name")).toString()
                : p.value(QStringLiteral("path")).toString();
            const QString fstype = p.value(QStringLiteral("fstype")).toString();
            const QString mp = firstMountPoint(p);
            const qint64 psize = jsonSize(p.value(QStringLiteral("size")));
            if (!mp.isEmpty())
                d.mountedPartitions << ppath;
            if (ppath != d.path) {
                d.partitions << QVariantMap{
                    {QStringLiteral("path"), ppath},
                    {QStringLiteral("label"), p.value(QStringLiteral("label")).toString()},
                    {QStringLiteral("fstype"), fstype},
                    {QStringLiteral("sizeText"), F3Output::formatBytes(psize)},
                    {QStringLiteral("mountPoint"), mp},
                };
            }
            if (kWritableFs.contains(fstype) && psize > bestSize) {
                bestSize = psize;
                d.volumePath = ppath;
                d.volumeLabel = p.value(QStringLiteral("label")).toString();
                d.volumeFsType = fstype;
                d.volumeMountPoint = mp;
            }
        }
        drives << d;
    }
    return drives;
}

void DriveModel::apply(const QList<Drive> &drives)
{
    if (drives == m_drives)
        return;
    // Lists are short (a handful of drives), so a reset is simplest and keeps
    // QML delegates in sync with mount-state changes.
    beginResetModel();
    m_drives = drives;
    endResetModel();
    emit countChanged();
}
