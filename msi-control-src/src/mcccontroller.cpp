/* QML controller for MSI Control
 *
 * Thin bridge between the existing hardware/DBus backend and the Qt Quick UI.
 * All EC access still goes through Operate/Helper/MsiEcHelper.
 */
#include "mcccontroller.h"
#include "settings.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QSettings>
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
