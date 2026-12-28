/* QML controller for MSI Control
 *
 * Thin bridge between the existing hardware/DBus backend and the Qt Quick UI.
 * All EC access still goes through Operate/Helper/MsiEcHelper.
 */
#include "mcccontroller.h"
#include "settings.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QProcess>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#include <QVariantList>
#include <algorithm>

namespace {
QVariantList toVariantList(const QVector<int> &values) {
    QVariantList list;
    list.reserve(values.size());
    for (int v : values)
        list.append(v);
    return list;
}

}

MccController::MccController(QObject *parent) : QObject(parent) {
    Settings settings;

    m_autoAcDc = settings.getValue("Settings/autoAcDcProfilesState").toBool();
    m_autoPpd = settings.getValue("Settings/autoPPDstate").toBool();
    m_umBat = settings.isValueExist("Settings/UserModeOnBattery")
                  ? settings.getValue("Settings/UserModeOnBattery").toInt()
                  : 3;
    m_umChg = settings.isValueExist("Settings/UserModeOnCharger")
                  ? settings.getValue("Settings/UserModeOnCharger").toInt()
                  : 1;

    // The auto modes are mutually exclusive in the legacy UI.
    if (m_autoPpd)
        m_autoAcDc = false;

    connect(&m_pm, &PowerMonitor::currentChargerState,
            this, &MccController::onChargerStateChanged);
    connect(&m_pm, &PowerMonitor::currentPowerProfile,
            this, &MccController::onPowerProfileChanged);

    connect(&m_timer, &QTimer::timeout, this, &MccController::onRealtimeTick);
    m_timer.setInterval(1000);

    connect(&m_sleepTimer, &QTimer::timeout, this, &MccController::onSleepWatchdog);
    m_sleepTimer.setInterval(10 * 1000);
    m_lastSleepCheck = QDateTime::currentMSecsSinceEpoch();

    {
        Settings settings;
        m_setupDismissed = settings.getValue("Setup/dismissed").toBool();
    }

    recheckDevice();
    loadInitial();
    m_timer.start();
    m_sleepTimer.start();
}

MccController::~MccController() = default;

void MccController::loadInitial() {
    Settings settings;

    m_msiEcLoaded = m_op.isMsiEcLoaded();
    const bool ecSysLoaded = m_op.isEcSysModuleLoaded();

    if (m_msiEcLoaded || ecSysLoaded) {
        (void) m_op.updateEcData();
        m_op.doProbe();
        m_op.loadSettings();
        m_ecInitialized = true;
    }

    if (m_autoAcDc)
        m_pm.connectToUpower();
    if (m_autoPpd)
        m_pm.connectToPowerProfiles();

    if (m_autoAcDc)
        m_pm.queryChargerState();
    if (m_autoPpd)
        m_pm.queryPowerProfile();

    updateAll();
}

void MccController::refreshNow() {
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::onRealtimeTick() {
    if (m_ecOffline)
        (void) m_op.updateEcData();
    else
        m_op.updateEcDataAsync();
    updateAll();
}

void MccController::onSleepWatchdog() {
    const qint64 now = QDateTime::currentMSecsSinceEpoch();
    const qint64 elapsed = now - m_lastSleepCheck;
    m_lastSleepCheck = now;

    // The timer runs every 10 s. A much larger gap means the machine slept,
    // so re-apply the advanced fan mode just like the Widgets build did.
    if (elapsed > m_sleepTimer.interval() + 5000 && !m_ecOffline) {
        m_op.handleWakeEvent();
        (void) m_op.updateEcData();
        updateAll();
    }
}

void MccController::updateAll() {
    const bool wasOffline = m_ecOffline;

    m_msiEcLoaded = m_op.isMsiEcLoaded();
    const bool ecSysLoaded = m_op.isEcSysModuleLoaded();
    const bool loaded = m_msiEcLoaded || ecSysLoaded;

    m_ecOffline = !loaded;
    if (loaded) {
        if (!m_ecInitialized) {
            (void) m_op.updateEcData();
            m_op.doProbe();
            m_op.loadSettings();
            m_ecInitialized = true;
        }
        m_ready = true;
        m_statusText = m_msiEcLoaded ? QStringLiteral("MSI-EC") : QStringLiteral("EC FALLBACK");
    } else {
        m_ecInitialized = false;
        m_ready = true;
        m_statusText = QStringLiteral("EC OFFLINE");
    }

    if (!m_ecOffline) {
        m_ecVersion = QString::fromStdString(m_op.getEcVersion());
        m_ecBuild = QString::fromStdString(m_op.getEcBuild());

        const int charge = m_op.getBatteryCharge();
        m_batteryCharge = charge;
        m_batteryChargeText = charge < 0 ? QStringLiteral("-") : QStringLiteral("%1 %").arg(charge);

        switch (m_op.getChargingStatus()) {
            case charging_state::battery_charging: m_chargingStatusText = tr("Charging"); break;
            case charging_state::battery_discharging: m_chargingStatusText = tr("Discharging"); break;
            case charging_state::battery_not_charging: m_chargingStatusText = tr("Not charging"); break;
            case charging_state::battery_fully_charged: m_chargingStatusText = tr("Fully charged"); break;
            default: m_chargingStatusText = tr("Unknown"); break;
        }

        m_batteryThresholdSupported = m_op.isBatteryThresholdSupport();
        if (m_batteryThresholdSupported) {
            int threshold = m_op.getBatteryThreshold();
            if (threshold == 0)
                threshold = 100;
            m_batteryThreshold = threshold;
            m_batteryThresholdText = QStringLiteral("%1 %").arg(threshold);
            if (threshold == 100)
                m_batteryPreset = 0;
            else if (threshold == 80)
                m_batteryPreset = 1;
            else if (threshold == 60)
                m_batteryPreset = 2;
            else
                m_batteryPreset = 3;
        } else {
            m_batteryThreshold = 100;
            m_batteryThresholdText = QStringLiteral("-");
            m_batteryPreset = 0;
        }

        m_cpuTemp = m_op.getCpuTemp();
        m_cpuTempText = m_cpuTemp < 0 ? QStringLiteral("-") : QStringLiteral("%1 °C").arg(m_cpuTemp);

        const auto gpuTemp = m_op.getGpuTemp();
        m_gpuTempAvailable = gpuTemp.has_value();
        m_gpuTemp = gpuTemp.value_or(-1);
        if (!m_gpuTempAvailable)
            m_gpuTempText = QStringLiteral("-");
        else if (m_gpuTemp == 0)
            m_gpuTempText = tr("OFF");
        else
            m_gpuTempText = QStringLiteral("%1 °C").arg(m_gpuTemp);

        m_fan1Rpm = m_op.getFan1Speed();
        m_fan1RpmText = m_fan1Rpm <= 0 ? tr("OFF") : QStringLiteral("%1 rpm").arg(m_fan1Rpm);

        const auto fan2 = m_op.getFan2Speed();
        m_gpuFanAvailable = fan2.has_value();
        m_fan2Rpm = fan2.value_or(-1);
        m_fan2RpmText = !m_gpuFanAvailable ? QStringLiteral("-")
                         : m_fan2Rpm <= 0 ? tr("OFF")
                                          : QStringLiteral("%1 rpm").arg(m_fan2Rpm);

        switch (m_op.getFanMode()) {
            case fan_mode::auto_fan_mode: m_fanModeText = tr("Auto"); break;
            case fan_mode::silent_fan_mode: m_fanModeText = tr("Silent"); break;
            case fan_mode::basic_fan_mode: m_fanModeText = tr("Basic"); break;
            case fan_mode::advanced_fan_mode: m_fanModeText = tr("Advanced"); break;
            default: m_fanModeText = tr("Unknown"); break;
        }

        switch (m_op.getUserMode()) {
            case user_mode::performance_mode: m_userMode = 0; break;
            case user_mode::balanced_mode: m_userMode = 1; break;
            case user_mode::silent_mode: m_userMode = 2; break;
            case user_mode::super_battery_mode: m_userMode = 3; break;
            default: m_userMode = 4; break;
        }
        m_userModeSelectable = (m_userMode != 4 || m_msiEcLoaded) && !m_autoPpd;

        m_coolerBoost = m_op.getCoolerBoostState();
        m_usbPowerShareSupported = m_op.isUsbPowerShareSupport();
        m_usbPowerShare = m_usbPowerShareSupported ? m_op.getUsbPowerShareState() : false;
        m_webCamSupported = m_op.isWebCamOffSupport();
        m_webCamOn = m_webCamSupported ? m_op.getWebCamState() : false;
        m_fnSuperSwap = m_op.getFnSuperSwapState();

        m_kbSupported = m_op.isKeyboardBacklightSupport();
        m_kbModeSupported = m_op.isKeyboardBacklightModeSupport();
        m_kbBrightness = m_kbSupported ? m_op.getKeyboardBrightness() : 0;
        m_kbMode = m_kbModeSupported ? m_op.getKeyboardBacklightMode() : 0;

        m_advFanEnabled = m_op.getFanMode() == fan_mode::advanced_fan_mode;
        m_advFanUiEnabled = m_advFanEnabled;
        if (!m_fanCurveDirty) {
            m_fan1Speeds = m_op.getFan1SpeedSettings();
            m_fan1Temps = m_op.getFan1TempSettings();
            m_fan2Speeds = m_op.getFan2SpeedSettings();
            m_fan2Temps = m_op.getFan2TempSettings();
        }
        recomputeFanCurveDirty();
        m_ready = true;
    } else {
        m_ready = true;
        m_userModeSelectable = false;
        m_batteryThresholdSupported = false;
        m_batteryThresholdText = QStringLiteral("-");
        m_cpuTempText = QStringLiteral("-");
        m_gpuTempAvailable = false;
        m_gpuTempText = QStringLiteral("-");
        m_fan1RpmText = QStringLiteral("-");
        m_gpuFanAvailable = false;
        m_fan2RpmText = QStringLiteral("-");
        m_fanModeText = QStringLiteral("-");
        m_usbPowerShareSupported = false;
        m_webCamSupported = false;
        m_kbSupported = false;
        m_kbModeSupported = false;
    }

    if (wasOffline != m_ecOffline) {
        emit readyChanged();
        emit stateChanged();
    }

    // The backend is polled once a second. Emitting the categories keeps the
    // QML bindings live without having to mirror every backend signal.
    emit stateChanged();
    emit batteryChanged();
    emit batteryThresholdChanged();
    emit tempsChanged();
    emit fansChanged();
    emit userModeChanged();
    emit togglesChanged();
    emit capabilitiesChanged();
    emit keyboardChanged();
    emit advancedFanChanged();
    emit infoChanged();
}

void MccController::recomputeFanCurveDirty() {
    if (m_ecOffline)
        return;
    const bool dirty = m_fan1Speeds != m_op.getFan1SpeedSettings() ||
                       m_fan1Temps != m_op.getFan1TempSettings() ||
                       m_fan2Speeds != m_op.getFan2SpeedSettings() ||
                       m_fan2Temps != m_op.getFan2TempSettings();
    if (dirty != m_fanCurveDirty) {
        m_fanCurveDirty = dirty;
        emit fanCurveDirtyChanged();
    }
}

QVariantList MccController::fan1Speeds() const { return toVariantList(m_fan1Speeds); }
QVariantList MccController::fan1Temps() const { return toVariantList(m_fan1Temps); }
QVariantList MccController::fan2Speeds() const { return toVariantList(m_fan2Speeds); }
QVariantList MccController::fan2Temps() const { return toVariantList(m_fan2Temps); }

QString MccController::appVersion() const {
#ifdef MSI_CONTROL_VERSION
    return QStringLiteral(MSI_CONTROL_VERSION);
#else
    return QStringLiteral("unknown");
#endif
}

void MccController::applyBatteryThreshold(int value) {
    if (m_ecOffline || !m_op.isBatteryThresholdSupport())
        return;
    value = std::clamp(value, 30, 100);
    m_op.setBatteryThreshold(value);
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::setBatteryPreset(int preset) {
    switch (preset) {
        case 0: applyBatteryThreshold(100); break;
        case 1: applyBatteryThreshold(80); break;
        case 2: applyBatteryThreshold(60); break;
        default: break;
    }
}

void MccController::setUserModeIndex(int idx) {
    if (m_ecOffline)
        return;
    switch (idx) {
        case 0: m_op.setUserMode(user_mode::performance_mode); break;
        case 1: m_op.setUserMode(user_mode::balanced_mode); break;
        case 2: m_op.setUserMode(user_mode::silent_mode); break;
        case 3: m_op.setUserMode(user_mode::super_battery_mode); break;
        default: return;
    }
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::setCoolerBoost(bool on) {
    if (m_ecOffline || m_op.getCoolerBoostState() == on)
        return;
    m_op.setCoolerBoostState(on);
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::setUsbPowerShare(bool on) {
    if (m_ecOffline || !m_op.isUsbPowerShareSupport())
        return;
    m_op.setUsbPowerShareState(on);
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::setWebCamOn(bool on) {
    if (m_ecOffline || !m_op.isWebCamOffSupport())
        return;
    m_op.setWebCamState(on);
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::setFnSuperSwap(bool on) {
    if (m_ecOffline)
        return;
    m_op.setFnSuperSwapState(on);
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::setKeyboardBrightness(int value) {
    if (m_ecOffline || !m_op.isKeyboardBacklightSupport())
        return;
    const int clamped = std::clamp(value, 0, 3);
    if (clamped == m_kbBrightness)
        return;
    m_op.setKeyboardBrightness(clamped);
    m_kbBrightness = clamped;
    emit keyboardChanged();
    m_op.updateEcDataAsync();
}

void MccController::setKeyboardBacklightMode(int idx) {
    if (m_ecOffline || !m_op.isKeyboardBacklightModeSupport())
        return;
    const int mode = idx == 1 ? 1 : 0;
    if (mode == m_kbMode)
        return;
    m_op.setKeyboardBacklightMode(mode);
    m_kbMode = mode;
    emit keyboardChanged();
    m_op.updateEcDataAsync();
}

void MccController::setAdvancedFanEnabled(bool on) {
    if (m_ecOffline || m_advFanEnabled == on)
        return;
    m_op.setFanModeAdvanced(on);
    m_advFanEnabled = on;
    m_advFanUiEnabled = on;
    emit advancedFanChanged();
    (void) m_op.updateEcData();
    updateAll();
}

void MccController::setFan1SpeedAt(int i, int v) {
    if (m_ecOffline || i < 0 || i >= m_fan1Speeds.size()) return;
    m_fan1Speeds[i] = std::clamp(v, 0, 150);
    recomputeFanCurveDirty();
    emit advancedFanChanged();
}

void MccController::setFan2SpeedAt(int i, int v) {
    if (m_ecOffline || i < 0 || i >= m_fan2Speeds.size()) return;
    m_fan2Speeds[i] = std::clamp(v, 0, 150);
    recomputeFanCurveDirty();
    emit advancedFanChanged();
}

void MccController::setFan1TempAt(int i, int v) {
    if (m_ecOffline || i < 0 || i >= m_fan1Temps.size()) return;
    m_fan1Temps[i] = std::clamp(v, 30, 100);
    recomputeFanCurveDirty();
    emit advancedFanChanged();
}

void MccController::setFan2TempAt(int i, int v) {
    if (m_ecOffline || i < 0 || i >= m_fan2Temps.size()) return;
    m_fan2Temps[i] = std::clamp(v, 30, 100);
    recomputeFanCurveDirty();
    emit advancedFanChanged();
}

void MccController::applyFanCurve() {
    if (m_ecOffline || !m_advFanEnabled)
        return;
    m_op.setFan1SpeedSettings(m_fan1Speeds);
    m_op.setFan1TempSettings(m_fan1Temps);
    m_op.setFan2SpeedSettings(m_fan2Speeds);
    m_op.setFan2TempSettings(m_fan2Temps);
    (void) m_op.updateEcData();
    m_fanCurveDirty = false;
    emit fanCurveDirtyChanged();
    updateAll();
}

void MccController::resetFanCurve() {
    if (m_ecOffline)
        return;
    m_fan1Speeds = m_op.getFan1SpeedSettings();
    m_fan1Temps = m_op.getFan1TempSettings();
    m_fan2Speeds = m_op.getFan2SpeedSettings();
    m_fan2Temps = m_op.getFan2TempSettings();
    m_fanCurveDirty = false;
    emit fanCurveDirtyChanged();
    emit advancedFanChanged();
}

void MccController::setAutoAcDcEnabled(bool on) {
    if (on) {
        if (!m_pm.connectToUpower()) {
            emit showMessage(tr("Auto profiles"),
                             tr("Couldn't connect to UPower. Make sure UPower is installed and running, then try again."));
            return;
        }
        if (m_autoPpd) {
            m_pm.disconnectFromPowerProfiles();
            m_autoPpd = false;
        }
        m_pm.queryChargerState();
    } else {
        m_pm.disconnectFromUpower();
    }
    m_autoAcDc = on;
    Settings::setValue("Settings/autoAcDcProfilesState", on);
    Settings::setValue("Settings/autoPPDstate", m_autoPpd);
    emit powerSyncChanged();
    updateAll();
}

void MccController::setAutoPpdEnabled(bool on) {
    if (on) {
        if (!m_pm.connectToPowerProfiles()) {
            emit showMessage(tr("Power Profiles"),
                             tr("Couldn't connect to Power Profiles Daemon. Make sure Power Profiles Daemon or TuneD is installed, then try again."));
            return;
        }
        if (m_autoAcDc) {
            m_pm.disconnectFromUpower();
            m_autoAcDc = false;
        }
        m_pm.queryPowerProfile();
    } else {
        m_pm.disconnectFromPowerProfiles();
    }
    m_autoPpd = on;
    Settings::setValue("Settings/autoPPDstate", on);
    Settings::setValue("Settings/autoAcDcProfilesState", m_autoAcDc);
    emit powerSyncChanged();
    updateAll();
}

void MccController::setUserModeOnBattery(int idx) {
    m_umBat = std::clamp(idx, 0, 3);
    Settings::setValue("Settings/UserModeOnBattery", m_umBat);
    if (m_autoAcDc)
        m_pm.queryChargerState();
    emit powerSyncChanged();
}

void MccController::setUserModeOnCharger(int idx) {
    m_umChg = std::clamp(idx, 0, 3);
    Settings::setValue("Settings/UserModeOnCharger", m_umChg);
    if (m_autoAcDc)
        m_pm.queryChargerState();
    emit powerSyncChanged();
}

void MccController::setModeFromProfile(PowerProfile profile) {
    switch (profile) {
        case PowerProfile::Performance: setUserModeIndex(0); break;
        case PowerProfile::Balanced: setUserModeIndex(1); break;
        case PowerProfile::Silent: setUserModeIndex(2); break;
        case PowerProfile::PowerSaver: setUserModeIndex(3); break;
        case PowerProfile::Unknown:
        default: break;
    }
}

void MccController::onChargerStateChanged(bool isOnline) {
    if (!m_autoAcDc)
        return;
    setUserModeIndex(isOnline ? m_umChg : m_umBat);
}

void MccController::onPowerProfileChanged(PowerProfile profile) {
    if (!m_autoPpd)
        return;
    setModeFromProfile(profile);
    updateAll();
}

void MccController::quitApp() {
    m_op.closeHelperApp();
    QCoreApplication::quit();
}


bool MccController::setupPageActive() const {
    if (m_device.state == QStringLiteral("setup"))
        return !m_setupDismissed || m_setupOpened;
    if (m_device.state == QStringLiteral("normal"))
        return m_setupOpened;
    return false;
}

double MccController::installProgress() const {
    if (m_installFinished)
        return 1.0;
    if (!m_installRunning && !m_installFailed)
        return 0.0;
    if (m_installFailed)
        return std::min(0.95, m_installSteps.size() / 10.0);
    return std::min(0.95, m_installSteps.size() / 10.0);
}

void MccController::recheckDevice() {
    const QString forced = qEnvironmentVariable("MCC_FORCE_STATE").trimmed().toLower();
    Settings settings;
    const QString manual = settings.getValue("Setup/manualFirmware").toString().trimmed();

    DeviceCheckResult result = m_deviceCheck.run(forced, manual);
    if (!forced.isEmpty()) {
        // Forced states are for previews and smoke tests; make sure the
        // requested state wins over a previously remembered dismissal.
        if (forced == QStringLiteral("setup") || forced == QStringLiteral("unsupported")
            || forced == QStringLiteral("unlisted") || forced == QStringLiteral("unverified")
            || forced == QStringLiteral("normal") || forced == QStringLiteral("supported")) {
            m_setupDismissed = false;
            if (forced == QStringLiteral("normal") || forced == QStringLiteral("supported"))
                m_setupOpened = false;
        }
    }
    applyDeviceResult(result);
}

void MccController::applyDeviceResult(const DeviceCheckResult &result) {
    m_device = result;
    if (m_device.state == QStringLiteral("normal")) {
        m_setupOpened = false;
    }
    emit deviceChanged();
}

void MccController::applyManualFirmware(const QString &firmware) {
    const QString cleaned = firmware.trimmed();
    Settings::setValue("Setup/manualFirmware", cleaned);
    // A new firmware entry may move an unverified MSI laptop into Setup; show
    // that screen rather than keeping a stale read-only dismissal.
    m_setupDismissed = false;
    Settings::setValue("Setup/dismissed", false);
    recheckDevice();
}

void MccController::dismissSetup() {
    m_setupDismissed = true;
    m_setupOpened = false;
    Settings::setValue("Setup/dismissed", true);
    emit deviceChanged();
}

void MccController::openSetup() {
    m_setupOpened = true;
    emit deviceChanged();
}

void MccController::closeSetup() {
    m_setupOpened = false;
    emit deviceChanged();
}

QString MccController::scriptPath(const QString &name) const {
    const QString appDir = qEnvironmentVariable("APPDIR").trimmed();
    if (!appDir.isEmpty()) {
        const QString path = appDir + QStringLiteral("/usr/share/msi-control/") + name;
        if (QFileInfo::exists(path))
            return path;
    }

    const QString envPath = qEnvironmentVariable(
                                name == QStringLiteral("install-all.sh")
                                    ? "MCC_INSTALL_SCRIPT"
                                    : "MCC_UNINSTALL_SCRIPT")
                                .trimmed();
    if (!envPath.isEmpty() && QFileInfo::exists(envPath))
        return envPath;

    const QString appPath = QCoreApplication::applicationDirPath();
    const QStringList candidates = {
        appPath + QStringLiteral("/../share/msi-control/") + name,
        appPath + QStringLiteral("/../msi-control-src/scripts/") + name,
#ifdef MCC_PROJECT_ROOT
        QStringLiteral(MCC_PROJECT_ROOT "/packaging/linux/") + name,
        QStringLiteral(MCC_PROJECT_ROOT "/msi-control-src/scripts/") + name,
#endif
    };
    for (const QString &candidate : candidates) {
        if (QFileInfo::exists(candidate))
            return QFileInfo(candidate).absoluteFilePath();
    }
#ifdef MCC_PROJECT_ROOT
    return QStringLiteral(MCC_PROJECT_ROOT "/packaging/linux/") + name;
#else
    return name;
#endif
}

void MccController::runPrivilegedScript(const QString &script, const QStringList &arguments,
                                         QProcess **processOut, bool install) {
    const auto failBeforeStart = [&](const QString &message) {
        if (install) {
            m_installRunning = false;
            m_installFailed = true;
            m_installError = message;
            m_installLog += message + QLatin1Char('\n');
            emit installChanged();
        } else {
            m_maintenanceRunning = false;
            m_maintenanceFailed = true;
            m_maintenanceStatus = message;
            m_maintenanceLog += message + QLatin1Char('\n');
            emit maintenanceChanged();
        }
    };

    if (!QFileInfo::exists(script)) {
        failBeforeStart(tr("Install script was not found: %1").arg(script));
        return;
    }

    const QString pkexec = QStandardPaths::findExecutable(QStringLiteral("pkexec"));
    if (pkexec.isEmpty()) {
        failBeforeStart(tr("pkexec (PolicyKit) is not installed."));
        return;
    }

    auto *process = new QProcess(this);
    *processOut = process;
    process->setProcessChannelMode(QProcess::SeparateChannels);
    QStringList pkArgs;
    pkArgs.append(script);
    pkArgs.append(arguments);

    QObject::connect(process, &QProcess::readyReadStandardOutput, this, [this, process, install]() {
        const QString chunk = QString::fromUtf8(process->readAllStandardOutput());
        QString &buffer = install ? m_installBuffer : m_maintenanceBuffer;
        buffer += chunk;
        while (true) {
            const int newline = buffer.indexOf(QLatin1Char('\n'));
            if (newline < 0)
                break;
            QString line = buffer.left(newline);
            buffer.remove(0, newline + 1);
            if (line.endsWith(QLatin1Char('\r')))
                line.chop(1);
            if (install)
                appendInstallLine(line);
            else
                appendMaintenanceLine(line);
        }
    });
    QObject::connect(process, &QProcess::readyReadStandardError, this, [this, process, install]() {
        const QString chunk = QString::fromUtf8(process->readAllStandardError());
        QString &buffer = install ? m_installBuffer : m_maintenanceBuffer;
        buffer += chunk;
        while (true) {
            const int newline = buffer.indexOf(QLatin1Char('\n'));
            if (newline < 0)
                break;
            QString line = buffer.left(newline);
            buffer.remove(0, newline + 1);
            if (line.endsWith(QLatin1Char('\r')))
                line.chop(1);
            if (install)
                appendInstallLine(line);
            else
                appendMaintenanceLine(line);
        }
    });
    QObject::connect(process, &QProcess::finished, this,
                     [this, process, install](int exitCode, QProcess::ExitStatus exitStatus) {
                         // Flush any trailing output without a newline.
                         QString &buffer = install ? m_installBuffer : m_maintenanceBuffer;
                         if (!buffer.isEmpty()) {
                             const QString line = buffer;
                             buffer.clear();
                             if (install)
                                 appendInstallLine(line);
                             else
                                 appendMaintenanceLine(line);
                         }
                         if (install)
                             finishInstall(exitCode, exitStatus);
                         else
                             finishMaintenance(exitCode, exitStatus);
                         process->deleteLater();
                         if (install)
                             m_installProcess = nullptr;
                         else
                             m_maintenanceProcess = nullptr;
                     });
    QObject::connect(process, &QProcess::errorOccurred, this,
                     [this, process, install](QProcess::ProcessError error) {
                         if (error != QProcess::FailedToStart)
                             return;
                         const QString message = process->errorString();
                         if (install) {
                             finishInstall(-1, QProcess::CrashExit);
                             m_installError = message;
                             m_installLog += message + QLatin1Char('\n');
                             emit installChanged();
                             m_installProcess = nullptr;
                         } else {
                             finishMaintenance(-1, QProcess::CrashExit);
                             m_maintenanceStatus = message;
                             m_maintenanceLog += message + QLatin1Char('\n');
                             emit maintenanceChanged();
                             m_maintenanceProcess = nullptr;
                         }
                         process->deleteLater();
                     });

    process->start(pkexec, pkArgs);
}

void MccController::startInstall() {
    if (m_installRunning)
        return;

    const QString script = scriptPath(QStringLiteral("install-all.sh"));
    m_installBuffer.clear();
    m_installCurrentStep.clear();
    m_installSteps.clear();
    m_installLog.clear();
    m_installError.clear();
    m_installFailed = false;
    m_installFinished = false;
    m_installRunning = true;
    emit installChanged();

    QStringList args;
    if (m_device.firmwareSource == QStringLiteral("manual") && !m_device.firmwareKey.isEmpty())
        args << QStringLiteral("--firmware") << m_device.firmwareKey;

    runPrivilegedScript(script, args, &m_installProcess, true);
}

void MccController::appendInstallLine(const QString &line) {
    if (line.startsWith(QStringLiteral("STEP:"))) {
        const QString step = line.mid(5).trimmed();
        if (!step.isEmpty()) {
            m_installCurrentStep = step;
            m_installSteps.append(step);
        }
    } else if (line.trimmed() == QStringLiteral("DONE")) {
        m_installFinished = true;
    } else if (line.startsWith(QStringLiteral("FAIL:"))) {
        m_installFailed = true;
        m_installError = line.mid(5).trimmed();
    }
    if (!m_installLog.isEmpty() && !m_installLog.endsWith(QLatin1Char('\n')))
        m_installLog += QLatin1Char('\n');
    m_installLog += line;
    emit installChanged();
}

void MccController::finishInstall(int exitCode, QProcess::ExitStatus exitStatus) {
    m_installRunning = false;
    if (exitStatus != QProcess::NormalExit || exitCode != 0) {
        if (!m_installFailed) {
            m_installFailed = true;
            if (m_installError.isEmpty())
                m_installError = tr("Install failed (exit code %1).").arg(exitCode);
        }
        m_installFinished = false;
    } else if (!m_installFailed) {
        m_installFinished = true;
        m_installError.clear();
        QTimer::singleShot(600, this, [this]() {
            if (!m_installRunning)
                recheckDevice();
        });
    }
    emit installChanged();
}

void MccController::uninstallAll() {
    if (m_maintenanceRunning)
        return;

    const QString script = scriptPath(QStringLiteral("uninstall-all.sh"));
    m_maintenanceBuffer.clear();
    m_maintenanceLog.clear();
    m_maintenanceStatus.clear();
    m_maintenanceFailed = false;
    m_maintenanceFinished = false;
    m_maintenanceRunning = true;
    emit maintenanceChanged();

    runPrivilegedScript(script, {}, &m_maintenanceProcess, false);
}

void MccController::appendMaintenanceLine(const QString &line) {
    if (line.startsWith(QStringLiteral("STEP:"))) {
        const QString step = line.mid(5).trimmed();
        if (!step.isEmpty())
            m_maintenanceStatus = step;
    } else if (line.startsWith(QStringLiteral("FAIL:"))) {
        m_maintenanceFailed = true;
        m_maintenanceStatus = line.mid(5).trimmed();
    } else if (line.trimmed() == QStringLiteral("DONE")) {
        m_maintenanceFinished = true;
    }
    if (!m_maintenanceLog.isEmpty() && !m_maintenanceLog.endsWith(QLatin1Char('\n')))
        m_maintenanceLog += QLatin1Char('\n');
    m_maintenanceLog += line;
    emit maintenanceChanged();
}

void MccController::finishMaintenance(int exitCode, QProcess::ExitStatus exitStatus) {
    m_maintenanceRunning = false;
    if (exitStatus != QProcess::NormalExit || exitCode != 0) {
        if (!m_maintenanceFailed) {
            m_maintenanceFailed = true;
            if (m_maintenanceStatus.isEmpty())
                m_maintenanceStatus = tr("Removal failed (exit code %1).").arg(exitCode);
        }
        m_maintenanceFinished = false;
    } else if (!m_maintenanceFailed) {
        m_maintenanceFinished = true;
    }
    emit maintenanceChanged();
    QTimer::singleShot(600, this, [this]() { recheckDevice(); });
}
