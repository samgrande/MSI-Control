#include "devicecheck.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QRegularExpression>
#include <QSysInfo>

#ifndef MCC_NO_EC_BACKEND
#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMessage>
#include <QDBusReply>
#endif

namespace {
const QString kSysVendorPath = QStringLiteral("/sys/class/dmi/id/sys_vendor");
const QString kProductNamePath = QStringLiteral("/sys/class/dmi/id/product_name");
const QString kBoardNamePath = QStringLiteral("/sys/class/dmi/id/board_name");
const QString kBiosVersionPath = QStringLiteral("/sys/class/dmi/id/bios_version");
const QString kMsiEcFirmwarePath = QStringLiteral("/sys/devices/platform/msi-ec/fw_version");

QString cleanValue(QString value) {
    value.remove(QChar('\0'));
    return value.trimmed();
}

QString cleanFirmware(QString value) {
    // Some EC firmware dumps are NUL padded or followed by the release date;
    // keep only the first NUL/newline-delimited field before trimming.
    int cut = -1;
    for (const QChar ch : {QChar('\0'), QChar('\n'), QChar('\r')}) {
        const int index = value.indexOf(ch);
        if (index >= 0 && (cut < 0 || index < cut))
            cut = index;
    }
    if (cut >= 0)
        value.truncate(cut);
    return cleanValue(value);
}

#ifndef MCC_NO_EC_BACKEND
struct HelperProbe {
    bool reachable = false;
    bool msiEcLoaded = false;
    bool ecSysLoaded = false;
    QString firmware;
};

HelperProbe probeHelper() {
    HelperProbe result;
    QDBusConnection bus = QDBusConnection::systemBus();
    if (!bus.isConnected())
        return result;

    QDBusInterface helperIface(QStringLiteral("mcontrolcenter.helper"), QStringLiteral("/"),
                               QStringLiteral("dmitry_s93.MControlCenter"), bus);
    const QDBusMessage helperReply = helperIface.call(QStringLiteral("isEcSysModuleLoaded"));
    if (helperReply.type() == QDBusMessage::ReplyMessage) {
        result.reachable = true;
        result.ecSysLoaded = helperReply.arguments().value(0).toBool();
    }

    QDBusInterface msiIface(QStringLiteral("mcontrolcenter.helper"), QStringLiteral("/msi_ec"),
                            QStringLiteral("BeardOverflow.msi_ec"), bus);
    const QDBusMessage msiReply = msiIface.call(QStringLiteral("isMsiEcModuleLoaded"));
    if (msiReply.type() == QDBusMessage::ReplyMessage) {
        result.reachable = true;
        result.msiEcLoaded = msiReply.arguments().value(0).toBool();
    }

    if (!result.reachable)
        return result;

    // Prefer the driver's firmware attribute if the helper can read it.
    QDBusReply<QString> versionReply = msiIface.call(QStringLiteral("getFWVersion"));
    if (versionReply.isValid())
        result.firmware = cleanFirmware(versionReply.value());

    // If the driver is not loaded, the helper can still read the EC dump
    // through ec_sys / /dev/ec. The firmware string is universal at 0xA0.
    if (result.firmware.isEmpty()) {
        QDBusReply<QByteArray> dumpReply = helperIface.call(QStringLiteral("getData"));
        if (dumpReply.isValid()) {
            const QByteArray dump = dumpReply.value();
            if (dump.size() >= 0xA0 + 12)
                result.firmware = cleanFirmware(QString::fromLatin1(dump.mid(0xA0, 12)));
        }
    }
    return result;
}
#endif
} // namespace

DeviceCheck::DeviceCheck() {
    loadAllowlist();
}

const QStringList &DeviceCheck::featureKeys() {
    static const QStringList keys = {
        QStringLiteral("power_modes"),
        QStringLiteral("super_battery"),
        QStringLiteral("fan_modes"),
        QStringLiteral("fan_curve"),
        QStringLiteral("cooler_boost"),
        QStringLiteral("charge_limit"),
        QStringLiteral("webcam"),
        QStringLiteral("fn_swap"),
        QStringLiteral("keyboard_light"),
        QStringLiteral("keyboard_light_mode"),
        QStringLiteral("cpu_sensors"),
        QStringLiteral("gpu_sensors"),
    };
    return keys;
}

QString DeviceCheck::truncateFirmware(const QString &raw) {
    return cleanFirmware(raw).left(10);
}

QString DeviceCheck::readTextFile(const QString &path) {
    QFile file(path);
    if (!file.exists() || !file.open(QIODevice::ReadOnly))
        return {};
    return cleanValue(QString::fromUtf8(file.read(64)));
}

void DeviceCheck::loadAllowlist() {
    QStringList candidates;
    const QString envPath = qEnvironmentVariable("MCC_ALLOWED_FIRMWARE").trimmed();
    if (!envPath.isEmpty())
        candidates << envPath;

    const QString appDir = qEnvironmentVariable("APPDIR").trimmed();
    if (!appDir.isEmpty())
        candidates << appDir + QStringLiteral("/usr/share/msi-control/allowed-firmware.txt");

    const QString appDirPath = QCoreApplication::applicationDirPath();
    if (!appDirPath.isEmpty()) {
        candidates << QDir(appDirPath).absoluteFilePath(QStringLiteral("../share/msi-control/allowed-firmware.txt"));
        candidates << QDir(appDirPath).absoluteFilePath(QStringLiteral("../../share/msi-control/allowed-firmware.txt"));
    }

    candidates << QStringLiteral("/usr/share/msi-control/allowed-firmware.txt");
    candidates << QStringLiteral(":/data/allowed-firmware.txt");

#ifdef MCC_PROJECT_ROOT
    candidates << QStringLiteral(MCC_PROJECT_ROOT "/msi-control-src/resources/allowed-firmware.txt");
#endif

    for (const QString &path : candidates) {
        QFile file(path);
        if (!file.exists() || !file.open(QIODevice::ReadOnly))
            continue;
        const QStringList lines = QString::fromUtf8(file.readAll()).split(QLatin1Char('\n'));
        for (QString line : lines) {
            line = line.trimmed();
            if (line.isEmpty() || line.startsWith(QLatin1Char('#')))
                continue;
            const QStringList fields = line.split(QLatin1Char('\t'));
            if (fields.size() < 4)
                continue;
            FirmwareEntry entry;
            entry.firmware = fields.at(0).trimmed();
            entry.config = fields.at(1).trimmed();
            entry.generation = fields.at(2).trimmed();
            const QStringList features = fields.at(3).trimmed().split(QLatin1Char(','), Qt::SkipEmptyParts);
            for (const QString &feature : features)
                entry.features << feature.trimmed();
            if (!entry.firmware.isEmpty())
                m_allowed.insert(entry.firmware, entry);
        }
        if (!m_allowed.isEmpty()) {
            m_allowlistSource = path;
            break;
        }
    }
}

bool DeviceCheck::matchFirmware(const QString &firmware, FirmwareEntry *entry) const {
    const QString key = truncateFirmware(firmware);
    if (key.isEmpty())
        return false;
    const auto it = m_allowed.constFind(key);
    if (it == m_allowed.constEnd())
        return false;
    if (entry)
        *entry = it.value();
    return true;
}

QVariantMap DeviceCheck::featureMap(const QStringList &features) const {
    QVariantMap map;
    for (const QString &key : featureKeys())
        map.insert(key, features.contains(key));
    return map;
}

QVariantMap DeviceCheck::emptyFeatureMap() const {
    return featureMap({});
}

DeviceCheckResult DeviceCheck::run(const QString &forceState,
                                  const QString &manualFirmware) const {
    const QString forced = forceState.trimmed().toLower();
    DeviceCheckResult result;
    result.reason = QStringLiteral("none");
    result.features = emptyFeatureMap();

    result.vendor = readTextFile(kSysVendorPath);
    result.productName = readTextFile(kProductNamePath);
    result.boardName = readTextFile(kBoardNamePath);
    result.biosVersion = readTextFile(kBiosVersionPath);

    const bool isMsi = result.vendor.contains(QStringLiteral("micro-star"), Qt::CaseInsensitive)
                       || QRegularExpression(QStringLiteral("\\bmsi\\b"),
                                             QRegularExpression::CaseInsensitiveOption)
                              .match(result.vendor)
                              .hasMatch();
    result.isMsi = isMsi;

    const auto fillSample = [&](const QString &firmwareIn) {
        QString sampleFirmware = cleanFirmware(firmwareIn);
        FirmwareEntry entry;
        if (sampleFirmware.isEmpty())
            sampleFirmware = QStringLiteral("14C1EMS1.0");
        if (!matchFirmware(sampleFirmware, &entry) && !m_allowed.isEmpty()) {
            sampleFirmware = m_allowed.begin().key();
            entry = m_allowed.begin().value();
        } else if (entry.firmware.isEmpty() && !m_allowed.isEmpty()) {
            entry = m_allowed.value(truncateFirmware(sampleFirmware));
        }
        result.firmware = sampleFirmware;
        result.firmwareKey = truncateFirmware(sampleFirmware);
        result.firmwareSource = QStringLiteral("manual");
        result.firmwareVerified = true;
        result.firmwareSupported = true;
        result.config = entry.config;
        result.generation = entry.generation;
        result.features = featureMap(entry.features);
    };

    if (forced == QStringLiteral("unsupported")) {
        result.state = QStringLiteral("unsupported");
        result.isMsi = false;
        result.reason = QStringLiteral("not_msi");
        result.firmware = cleanFirmware(readTextFile(kMsiEcFirmwarePath));
        if (!result.firmware.isEmpty())
            result.firmwareSource = QStringLiteral("sysfs");
        if (result.vendor.isEmpty())
            result.vendor = QStringLiteral("Unknown vendor");
        if (result.productName.isEmpty())
            result.productName = QStringLiteral("Unknown device");
        return result;
    }

    if (forced == QStringLiteral("unlisted")) {
        result.state = QStringLiteral("unsupported");
        result.isMsi = true;
        result.reason = QStringLiteral("unlisted");
        result.vendor = QStringLiteral("Micro-Star International Co., Ltd.");
        result.productName = QStringLiteral("MSI Laptop");
        result.boardName = QStringLiteral("MS-0000");
        result.biosVersion = QStringLiteral("Unknown");
        result.firmware = QStringLiteral("0000EMS0.0");
        result.firmwareKey = truncateFirmware(result.firmware);
        result.firmwareSource = QStringLiteral("sysfs");
        result.firmwareVerified = true;
        result.firmwareSupported = false;
        result.helperReachable = true;
        result.ecSysLoaded = true;
        return result;
    }

    if (forced == QStringLiteral("setup") || forced == QStringLiteral("normal")
        || forced == QStringLiteral("supported")) {
        if (result.vendor.isEmpty() || !isMsi)
            result.vendor = QStringLiteral("Micro-Star International Co., Ltd.");
        if (result.productName.isEmpty())
            result.productName = QStringLiteral("Prestige 14 A10SC");
        if (result.boardName.isEmpty())
            result.boardName = QStringLiteral("MS-14C1");
        if (result.biosVersion.isEmpty())
            result.biosVersion = QStringLiteral("E14C1IMS.10A");
        result.isMsi = true;
        fillSample(manualFirmware);
        const bool normal = forced != QStringLiteral("setup");
        result.helperReachable = normal;
        result.msiEcLoaded = normal;
        result.ecSysLoaded = normal;
        result.state = normal ? QStringLiteral("normal") : QStringLiteral("setup");
        return result;
    }

    if (forced == QStringLiteral("unverified")) {
        if (result.vendor.isEmpty() || !isMsi)
            result.vendor = QStringLiteral("Micro-Star International Co., Ltd.");
        if (result.productName.isEmpty())
            result.productName = QStringLiteral("MSI Laptop");
        if (result.boardName.isEmpty())
            result.boardName = QStringLiteral("MS-0000");
        if (result.biosVersion.isEmpty())
            result.biosVersion = QStringLiteral("Unknown");
        result.isMsi = true;
        result.state = QStringLiteral("unverified");
        result.reason = QStringLiteral("unreadable");
        result.firmwareSource = QStringLiteral("none");
        return result;
    }

    result.firmware = cleanFirmware(readTextFile(kMsiEcFirmwarePath));
    if (!result.firmware.isEmpty())
        result.firmwareSource = QStringLiteral("sysfs");

    bool helperReachable = false;
#ifndef MCC_NO_EC_BACKEND
    const HelperProbe helper = probeHelper();
    helperReachable = helper.reachable;
    result.msiEcLoaded = helper.msiEcLoaded;
    result.ecSysLoaded = helper.ecSysLoaded;
    if (result.firmware.isEmpty() && !helper.firmware.isEmpty()) {
        result.firmware = helper.firmware;
        result.firmwareSource = QStringLiteral("helper");
    }
#endif
    result.helperReachable = helperReachable;

    if (result.firmware.isEmpty() && !manualFirmware.trimmed().isEmpty()) {
        result.firmware = cleanFirmware(manualFirmware);
        result.firmwareSource = QStringLiteral("manual");
    }

    if (!result.isMsi) {
        result.state = QStringLiteral("unsupported");
        result.reason = QStringLiteral("not_msi");
        return result;
    }

    if (result.firmware.isEmpty()) {
        result.state = QStringLiteral("unverified");
        result.reason = QStringLiteral("unreadable");
        result.firmwareSource = QStringLiteral("none");
        return result;
    }

    result.firmwareKey = truncateFirmware(result.firmware);
    FirmwareEntry entry;
    if (!matchFirmware(result.firmware, &entry)) {
        result.state = QStringLiteral("unsupported");
        result.reason = QStringLiteral("unlisted");
        result.firmwareVerified = true;
        result.firmwareSupported = false;
        return result;
    }

    result.firmwareVerified = true;
    result.firmwareSupported = true;
    result.config = entry.config;
    result.generation = entry.generation;
    result.features = featureMap(entry.features);
    result.state = (result.helperReachable && result.msiEcLoaded)
                       ? QStringLiteral("normal")
                       : QStringLiteral("setup");
    return result;
}
