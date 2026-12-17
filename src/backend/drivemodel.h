// SPDX-License-Identifier: GPL-3.0-or-later
//
// Lists removable/USB drives that are candidates for testing, using lsblk.
// Internal disks (SATA/NVMe, not removable) are never listed.

#ifndef DRIVEMODEL_H
#define DRIVEMODEL_H

#include <QAbstractListModel>
#include <QFileSystemWatcher>
#include <QTimer>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>
#include <optional>

struct Drive
{
    QString path;           // /dev/sdc
    QString name;           // "SanDisk Ultra"
    QString vendor;
    QString model;
    QString serial;
    QString transport;      // usb, mmc, ...
    qint64 sizeBytes = 0;
    bool readOnly = false;
    // Partition (or the whole disk, if it has no partition table) that holds
    // a filesystem the full test can write to.
    QString volumePath;
    QString volumeLabel;
    QString volumeFsType;
    QString volumeMountPoint;
    QStringList mountedPartitions;  // everything that must be unmounted before probing
    QVariantList partitions;        // [{path, label, fstype, size, mountPoint}]

    bool operator==(const Drive &o) const = default;
};

// True if both describe the same physical drive (ignoring mounts and labels).
bool sameHardware(const Drive &a, const Drive &b);

class DriveModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int count READ count NOTIFY countChanged)
    Q_PROPERTY(bool lsblkAvailable READ lsblkAvailable NOTIFY countChanged)

public:
    enum Roles {
        PathRole = Qt::UserRole + 1,
        NameRole,
        VendorRole,
        ModelRole,
        SerialRole,
        TransportRole,
        SizeBytesRole,
        SizeTextRole,
        ReadOnlyRole,
        VolumePathRole,
        VolumeLabelRole,
        VolumeFsTypeRole,
        VolumeMountPointRole,
        MountedPartitionsRole,
        PartitionsRole,
    };
    Q_ENUM(Roles)

    explicit DriveModel(QObject *parent = nullptr);

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    int count() const { return int(m_drives.size()); }
    bool lsblkAvailable() const { return m_lsblkAvailable; }

    // Returns the drive at `row` as a map with the role names as keys.
    Q_INVOKABLE QVariantMap get(int row) const;
    Q_INVOKABLE int indexOfPath(const QString &path) const;
    Q_INVOKABLE void refresh();

    // Parses `lsblk -J -b -o ...` output. Public for unit tests.
    static QList<Drive> parseLsblk(const QByteArray &json);

    // Asks lsblk about the drive at `path` right now, with the same filter as
    // the list. Empty if it is gone or no longer a drive the app may test.
    static std::optional<Drive> lookup(const QString &path);

signals:
    void countChanged();

private:
    void apply(const QList<Drive> &drives);

    QList<Drive> m_drives;
    QFileSystemWatcher m_watcher;
    QTimer m_debounce;
    QTimer m_poll;
    bool m_lsblkAvailable = true;
    bool m_refreshing = false;
};

#endif // DRIVEMODEL_H
