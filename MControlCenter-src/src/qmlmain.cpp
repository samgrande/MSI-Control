/* Copyright (C) 2022 Dmitry Serov
 *
 * Qt Quick/QML frontend for MControlCenter.
 */

#include "mcccontroller.h"
#include "settings.h"

#ifndef MCC_NO_EC_BACKEND
#include <QDBusConnectionInterface>
#endif
#include <QFont>
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QPointer>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QTimer>
#include <QTranslator>

#include <functional>

int main(int argc, char *argv[]) {
    const QString serviceName = "io.github.dmitry_s93.MControlCenter";
    const bool screenshotMode = qEnvironmentVariableIsSet("MCC_SCREENSHOT");
    const bool selfTestMode = qEnvironmentVariableIsSet("MCC_SELFTEST");

    if (!screenshotMode && !selfTestMode) {
#ifndef MCC_NO_EC_BACKEND
        if (QDBusConnection::sessionBus().interface()->isServiceRegistered(serviceName)) {
            fprintf(stderr, "Another instance of the application is already running\n");
            return 0;
        }
        if (!QDBusConnection::sessionBus().registerService(serviceName)) {
            fprintf(stderr, "Failed to register D-Bus service\n");
            return 1;
        }
#endif
    }

    QGuiApplication app(argc, argv);
    app.setApplicationName("MControlCenter");
    app.setApplicationDisplayName("MSI Control Center");
    app.setOrganizationName("MControlCenter");
    app.setWindowIcon(QIcon(":/images/AppIcon"));

    QQuickStyle::setStyle("Basic");

    QFont font("Noto Sans");
    font.setPointSize(10);
    app.setFont(font);

    QTranslator translator;
    const QStringList uiLanguages = QLocale::system().uiLanguages();
    for (const QString &locale : uiLanguages) {
        const QString baseName = "lang_" + QLocale(locale).name();
        if (translator.load(":/translations/" + baseName)) {
            QCoreApplication::installTranslator(&translator);
            break;
        }
    }

    MccController controller;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("mcc", &controller);

    const QUrl url(QStringLiteral("qrc:/qml/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);

    engine.load(url);
    if (engine.rootObjects().isEmpty())
        return -1;

    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
    if (!window)
        return -1;

    Settings settings;

    const QString selfTest = qEnvironmentVariable("MCC_SELFTEST");
    if (!selfTest.isEmpty()) {
        fprintf(stderr, "selftest: %s\n", qPrintable(selfTest));
        int delay = 700;
        const auto schedule = [&controller](int ms, auto fn) {
            QTimer::singleShot(ms, &controller, fn);
        };
        if (selfTest == "kb") {
            for (int v = 0; v <= 3; ++v) {
                schedule(delay, [&controller, v]() {
                    fprintf(stderr, "selftest: setKeyboardBrightness(%d)\n", v);
                    controller.setKeyboardBrightness(v);
                });
                delay += 350;
            }
        } else if (selfTest == "kbmode") {
            for (int v = 0; v <= 1; ++v) {
                schedule(delay, [&controller, v]() {
                    fprintf(stderr, "selftest: setKeyboardBacklightMode(%d)\n", v);
                    controller.setKeyboardBacklightMode(v);
                });
                delay += 350;
            }
        } else if (selfTest == "toggles") {
            const QList<QPair<QString, std::function<void()>>> actions = {
                {"webcam true", [&controller]() { controller.setWebCamOn(true); }},
                {"webcam false", [&controller]() { controller.setWebCamOn(false); }},
                {"usb true", [&controller]() { controller.setUsbPowerShare(true); }},
                {"usb false", [&controller]() { controller.setUsbPowerShare(false); }},
                {"cooler true", [&controller]() { controller.setCoolerBoost(true); }},
                {"cooler false", [&controller]() { controller.setCoolerBoost(false); }},
                {"fnswap true", [&controller]() { controller.setFnSuperSwap(true); }},
                {"fnswap false", [&controller]() { controller.setFnSuperSwap(false); }},
                {"battery 80", [&controller]() { controller.setBatteryPreset(1); }},
                {"battery 100", [&controller]() { controller.setBatteryPreset(0); }},
            };
            for (const auto &action : actions) {
                const QString label = action.first;
                auto fn = action.second;
                schedule(delay, [label, fn]() {
                    fprintf(stderr, "selftest: %s\n", qPrintable(label));
                    fn();
                });
                delay += 350;
            }
        } else if (selfTest == "modes") {
            for (int v = 0; v <= 3; ++v) {
                schedule(delay, [&controller, v]() {
                    fprintf(stderr, "selftest: setUserModeIndex(%d)\n", v);
                    controller.setUserModeIndex(v);
                });
                delay += 350;
            }
        }
        schedule(delay + 700, []() {
            fprintf(stderr, "selftest: done\n");
            QCoreApplication::quit();
        });
    }

    if (screenshotMode) {
        window->resize(980, 590);
        const QString screenshotSize = qEnvironmentVariable("MCC_SCREENSHOT_SIZE");
        if (!screenshotSize.isEmpty()) {
            const QStringList parts = screenshotSize.split(QLatin1Char('x'));
            if (parts.size() == 2)
                window->resize(parts.at(0).toInt(), parts.at(1).toInt());
        }
        bool ok = false;
        const int tab = qEnvironmentVariableIntValue("MCC_SCREENSHOT_TAB", &ok);
        if (ok)
            window->setProperty("currentTab", tab);

        const QString path = qEnvironmentVariable("MCC_SCREENSHOT");
        QTimer::singleShot(1500, window, [window, path]() {
            window->grabWindow().save(path);
            QCoreApplication::quit();
        });
    } else if (!selfTestMode && settings.isValueExist("MainWindow/Width") &&
               settings.isValueExist("MainWindow/Height")) {
        window->resize(settings.getValue("MainWindow/Width").toInt(),
                       settings.getValue("MainWindow/Height").toInt());
    }

    QObject::connect(window, &QQuickWindow::closing, window,
                     [window, screenshotMode, selfTestMode]() {
        if (screenshotMode || selfTestMode)
            return;
        Settings::setValue("MainWindow/Width", window->width());
        Settings::setValue("MainWindow/Height", window->height());
    });

    QPointer<QQuickWindow> windowGuard(window);
    QObject::connect(&app, &QCoreApplication::aboutToQuit, &app,
                     [windowGuard, screenshotMode, selfTestMode]() {
        if (screenshotMode || selfTestMode || !windowGuard)
            return;
        Settings::setValue("MainWindow/Width", windowGuard->width());
        Settings::setValue("MainWindow/Height", windowGuard->height());
    });

    return app.exec();
}
