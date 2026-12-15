/* QML controller for MControlCenter */
#ifndef MCCCONTROLLER_H
#define MCCCONTROLLER_H

#include "operate.h"
#include "powermonitor.h"
#include <QObject>
#include <QTimer>
#include <QVector>

class MccController : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool ready READ ready NOTIFY readyChanged)
    Q_PROPERTY(bool ecOffline READ ecOffline NOTIFY stateChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY stateChanged)
    Q_PROPERTY(bool msiEcLoaded READ msiEcLoaded NOTIFY stateChanged)
    Q_PROPERTY(QString ecVersion READ ecVersion NOTIFY infoChanged)
    Q_PROPERTY(QString ecBuild READ ecBuild NOTIFY infoChanged)

    Q_PROPERTY(int batteryCharge READ batteryCharge NOTIFY batteryChanged)
    Q_PROPERTY(QString batteryChargeText READ batteryChargeText NOTIFY batteryChanged)
    Q_PROPERTY(QString chargingStatusText READ chargingStatusText NOTIFY batteryChanged)
    Q_PROPERTY(int batteryThreshold READ batteryThreshold NOTIFY batteryThresholdChanged)
    Q_PROPERTY(QString batteryThresholdText READ batteryThresholdText NOTIFY batteryThresholdChanged)
    Q_PROPERTY(int batteryPreset READ batteryPreset NOTIFY batteryThresholdChanged) // 0=100,1=80,2=60,3=custom
    Q_PROPERTY(bool batteryThresholdSupported READ batteryThresholdSupported NOTIFY capabilitiesChanged)

    Q_PROPERTY(int cpuTemp READ cpuTemp NOTIFY tempsChanged)
    Q_PROPERTY(QString cpuTempText READ cpuTempText NOTIFY tempsChanged)
    Q_PROPERTY(bool gpuTempAvailable READ gpuTempAvailable NOTIFY tempsChanged)
    Q_PROPERTY(int gpuTemp READ gpuTemp NOTIFY tempsChanged)
    Q_PROPERTY(QString gpuTempText READ gpuTempText NOTIFY tempsChanged)

    Q_PROPERTY(int fan1Rpm READ fan1Rpm NOTIFY fansChanged)
    Q_PROPERTY(QString fan1RpmText READ fan1RpmText NOTIFY fansChanged)
    Q_PROPERTY(bool gpuFanAvailable READ gpuFanAvailable NOTIFY fansChanged)
    Q_PROPERTY(int fan2Rpm READ fan2Rpm NOTIFY fansChanged)
    Q_PROPERTY(QString fan2RpmText READ fan2RpmText NOTIFY fansChanged)
    Q_PROPERTY(QString fanModeText READ fanModeText NOTIFY fansChanged)

    Q_PROPERTY(int userMode READ userMode NOTIFY userModeChanged) // 0 perf,1 balanced,2 silent,3 superbat,4 unknown
    Q_PROPERTY(bool userModeSelectable READ userModeSelectable NOTIFY stateChanged)

    Q_PROPERTY(bool coolerBoost READ coolerBoost NOTIFY togglesChanged)
    Q_PROPERTY(bool usbPowerShare READ usbPowerShare NOTIFY togglesChanged)
    Q_PROPERTY(bool usbPowerShareSupported READ usbPowerShareSupported NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool webCamOn READ webCamOn NOTIFY togglesChanged)
    Q_PROPERTY(bool webCamSupported READ webCamSupported NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool fnSuperSwap READ fnSuperSwap NOTIFY togglesChanged)

    Q_PROPERTY(bool keyboardBacklightSupported READ keyboardBacklightSupported NOTIFY capabilitiesChanged)
    Q_PROPERTY(bool keyboardBacklightModeSupported READ keyboardBacklightModeSupported NOTIFY capabilitiesChanged)
    Q_PROPERTY(int keyboardBrightness READ keyboardBrightness NOTIFY keyboardChanged)
    Q_PROPERTY(int keyboardBacklightMode READ keyboardBacklightMode NOTIFY keyboardChanged)

    Q_PROPERTY(bool advancedFanEnabled READ advancedFanEnabled NOTIFY advancedFanChanged)
    Q_PROPERTY(bool advancedFanUiEnabled READ advancedFanUiEnabled NOTIFY advancedFanChanged)
    Q_PROPERTY(QVariantList fan1Speeds READ fan1Speeds NOTIFY advancedFanChanged)
    Q_PROPERTY(QVariantList fan1Temps READ fan1Temps NOTIFY advancedFanChanged)
    Q_PROPERTY(QVariantList fan2Speeds READ fan2Speeds NOTIFY advancedFanChanged)
    Q_PROPERTY(QVariantList fan2Temps READ fan2Temps NOTIFY advancedFanChanged)
    Q_PROPERTY(bool fanCurveDirty READ fanCurveDirty NOTIFY fanCurveDirtyChanged)

    Q_PROPERTY(bool autoAcDcEnabled READ autoAcDcEnabled NOTIFY powerSyncChanged)
    Q_PROPERTY(bool autoPpdEnabled READ autoPpdEnabled NOTIFY powerSyncChanged)
    Q_PROPERTY(int userModeOnBattery READ userModeOnBattery NOTIFY powerSyncChanged)
    Q_PROPERTY(int userModeOnCharger READ userModeOnCharger NOTIFY powerSyncChanged)

    Q_PROPERTY(QString appVersion READ appVersion CONSTANT)

public:
    explicit MccController(QObject *parent = nullptr);
    ~MccController() override;

    Q_INVOKABLE void refreshNow();
    Q_INVOKABLE void applyBatteryThreshold(int value);
    Q_INVOKABLE void setBatteryPreset(int preset); // 0->100,1->80,2->60
    Q_INVOKABLE void setUserModeIndex(int idx);
    Q_INVOKABLE void setCoolerBoost(bool on);
    Q_INVOKABLE void setUsbPowerShare(bool on);
    Q_INVOKABLE void setWebCamOn(bool on);
    Q_INVOKABLE void setFnSuperSwap(bool on);
    Q_INVOKABLE void setKeyboardBrightness(int value);
    Q_INVOKABLE void setKeyboardBacklightMode(int idx);
    Q_INVOKABLE void setAdvancedFanEnabled(bool on);
    Q_INVOKABLE void setFan1SpeedAt(int i, int v);
    Q_INVOKABLE void setFan2SpeedAt(int i, int v);
    Q_INVOKABLE void setFan1TempAt(int i, int v);
    Q_INVOKABLE void setFan2TempAt(int i, int v);
    Q_INVOKABLE void applyFanCurve();
    Q_INVOKABLE void resetFanCurve();
    Q_INVOKABLE void setAutoAcDcEnabled(bool on);
    Q_INVOKABLE void setAutoPpdEnabled(bool on);
    Q_INVOKABLE void setUserModeOnBattery(int idx);
    Q_INVOKABLE void setUserModeOnCharger(int idx);
    Q_INVOKABLE void quitApp();

    bool ready() const { return m_ready; }
    bool ecOffline() const { return m_ecOffline; }
    QString statusText() const { return m_statusText; }
    bool msiEcLoaded() const { return m_msiEcLoaded; }
    QString ecVersion() const { return m_ecVersion; }
    QString ecBuild() const { return m_ecBuild; }

    int batteryCharge() const { return m_batteryCharge; }
    QString batteryChargeText() const { return m_batteryChargeText; }
    QString chargingStatusText() const { return m_chargingStatusText; }
    int batteryThreshold() const { return m_batteryThreshold; }
    QString batteryThresholdText() const { return m_batteryThresholdText; }
    int batteryPreset() const { return m_batteryPreset; }
    bool batteryThresholdSupported() const { return m_batteryThresholdSupported; }

    int cpuTemp() const { return m_cpuTemp; }
    QString cpuTempText() const { return m_cpuTempText; }
    bool gpuTempAvailable() const { return m_gpuTempAvailable; }
    int gpuTemp() const { return m_gpuTemp; }
    QString gpuTempText() const { return m_gpuTempText; }

    int fan1Rpm() const { return m_fan1Rpm; }
    QString fan1RpmText() const { return m_fan1RpmText; }
    bool gpuFanAvailable() const { return m_gpuFanAvailable; }
    int fan2Rpm() const { return m_fan2Rpm; }
    QString fan2RpmText() const { return m_fan2RpmText; }
    QString fanModeText() const { return m_fanModeText; }

    int userMode() const { return m_userMode; }
    bool userModeSelectable() const { return m_userModeSelectable; }

    bool coolerBoost() const { return m_coolerBoost; }
    bool usbPowerShare() const { return m_usbPowerShare; }
    bool usbPowerShareSupported() const { return m_usbPowerShareSupported; }
    bool webCamOn() const { return m_webCamOn; }
    bool webCamSupported() const { return m_webCamSupported; }
    bool fnSuperSwap() const { return m_fnSuperSwap; }

    bool keyboardBacklightSupported() const { return m_kbSupported; }
    bool keyboardBacklightModeSupported() const { return m_kbModeSupported; }
    int keyboardBrightness() const { return m_kbBrightness; }
    int keyboardBacklightMode() const { return m_kbMode; }

    bool advancedFanEnabled() const { return m_advFanEnabled; }
    bool advancedFanUiEnabled() const { return m_advFanUiEnabled; }
    QVariantList fan1Speeds() const;
    QVariantList fan1Temps() const;
    QVariantList fan2Speeds() const;
    QVariantList fan2Temps() const;
    bool fanCurveDirty() const { return m_fanCurveDirty; }

    bool autoAcDcEnabled() const { return m_autoAcDc; }
    bool autoPpdEnabled() const { return m_autoPpd; }
    int userModeOnBattery() const { return m_umBat; }
    int userModeOnCharger() const { return m_umChg; }

    QString appVersion() const;

signals:
    void readyChanged();
    void stateChanged();
    void infoChanged();
    void batteryChanged();
    void batteryThresholdChanged();
    void tempsChanged();
    void fansChanged();
    void userModeChanged();
    void togglesChanged();
    void capabilitiesChanged();
    void keyboardChanged();
    void advancedFanChanged();
    void fanCurveDirtyChanged();
    void powerSyncChanged();
    void showMessage(const QString &title, const QString &text);

private slots:
    void onRealtimeTick();
    void onSleepWatchdog();
    void onChargerStateChanged(bool isOnline);
    void onPowerProfileChanged(PowerProfile profile);

private:
    void updateAll();
    void loadInitial();
    void recomputeFanCurveDirty();
    void setModeFromProfile(PowerProfile profile);

    Operate m_op;
    PowerMonitor m_pm;
    QTimer m_timer;
    QTimer m_sleepTimer;
    qint64 m_lastSleepCheck = 0;
    bool m_ready = false;
    bool m_ecInitialized = false;
    bool m_ecOffline = true;
    QString m_statusText;
    bool m_msiEcLoaded = false;
    QString m_ecVersion;
    QString m_ecBuild;

    int m_batteryCharge = -1;
    QString m_batteryChargeText = "-";
    QString m_chargingStatusText = "-";
    int m_batteryThreshold = 100;
    QString m_batteryThresholdText = "-";
    int m_batteryPreset = 0;
    bool m_batteryThresholdSupported = false;

    int m_cpuTemp = -1;
    QString m_cpuTempText = "-";
    bool m_gpuTempAvailable = false;
    int m_gpuTemp = -1;
    QString m_gpuTempText = "-";

    int m_fan1Rpm = -1;
    QString m_fan1RpmText = "-";
    bool m_gpuFanAvailable = false;
    int m_fan2Rpm = -1;
    QString m_fan2RpmText = "-";
    QString m_fanModeText = "-";

    int m_userMode = 4;
    bool m_userModeSelectable = true;

    bool m_coolerBoost = false;
    bool m_usbPowerShare = false;
    bool m_usbPowerShareSupported = false;
    bool m_webCamOn = false;
    bool m_webCamSupported = false;
    bool m_fnSuperSwap = false;

    bool m_kbSupported = false;
    bool m_kbModeSupported = false;
    int m_kbBrightness = 0;
    int m_kbMode = 0;

    bool m_advFanEnabled = false;
    bool m_advFanUiEnabled = false;
    QVector<int> m_fan1Speeds{0,0,0,0,0,0,0};
    QVector<int> m_fan1Temps{0,0,0,0,0,0};
    QVector<int> m_fan2Speeds{0,0,0,0,0,0,0};
    QVector<int> m_fan2Temps{0,0,0,0,0,0};
    bool m_fanCurveDirty = false;

    bool m_autoAcDc = false;
    bool m_autoPpd = false;
    int m_umBat = 0;
    int m_umChg = 0;

};

#endif