#ifndef DEVICECHECK_H
#define DEVICECHECK_H

#include <QHash>
#include <QString>
#include <QStringList>
#include <QVariantMap>

struct FirmwareEntry {
    QString firmware;
    QString config;
    QString generation;
    QStringList features;
};

struct DeviceCheckResult {
    QString state; // checking, unsupported, unverified, setup, normal
    QString reason; // not_msi, unlisted, unreadable, none
    QString vendor;
    QString productName;
    QString boardName;
    QString biosVersion;
    QString firmware;
    QString firmwareKey;
    QString firmwareSource; // sysfs, helper, manual, none
    QString config;
    QString generation;
    bool isMsi = false;
    bool firmwareVerified = false;
    bool firmwareSupported = false;
    bool helperReachable = false;
    bool msiEcLoaded = false;
    bool ecSysLoaded = false;
    QVariantMap features;
};

// Read-only, unprivileged hardware/firmware detection used before the app
// decides whether it may offer to install the driver and helper.
class DeviceCheck {
public:
    DeviceCheck();

    static const QStringList &featureKeys();
    static QString truncateFirmware(const QString &raw);
    static QString readTextFile(const QString &path);

    DeviceCheckResult run(const QString &forceState = QString(),
                          const QString &manualFirmware = QString()) const;
    bool matchFirmware(const QString &firmware, FirmwareEntry *entry = nullptr) const;
    QVariantMap featureMap(const QStringList &features) const;
    QVariantMap emptyFeatureMap() const;

private:
    void loadAllowlist();

    QHash<QString, FirmwareEntry> m_allowed;
    QString m_allowlistSource;
};

#endif // DEVICECHECK_H
