/* Copyright (C) 2022  Dmitry Serov
 *
 * This file is part of MControlCenter.
 *
 * MControlCenter is free software: you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version.
 *
 * MControlCenter is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with MControlCenter. If not, see <https://www.gnu.org/licenses/>.
 */

#include "mainwindow.h"
#include "theme.h"
#include <QApplication>
#include <QFont>
#include <QPalette>
#include <QTranslator>
#include <QDBusConnectionInterface>
#include <QTabWidget>
#include <QTimer>


int main(int argc, char *argv[]) {
    const QString serviceName = "io.github.dmitry_s93.MControlCenter";
    const bool screenshotMode = qEnvironmentVariableIsSet("MCC_SCREENSHOT");

    if (!screenshotMode) {
        if (QDBusConnection::sessionBus().interface()->isServiceRegistered(serviceName)) {
            fprintf(stderr, "Another instance of the application is already running\n");
            return 0;
        }

        if (!QDBusConnection::sessionBus().registerService(serviceName)) {
            fprintf(stderr, "Failed to register D-Bus service\n");
            return 1;
        }
    }

    QApplication a(argc, argv);
    a.setStyle("Fusion");

    QFont font("Noto Sans");
    font.setPointSize(10);
    a.setFont(font);

    QPalette palette;
    palette.setColor(QPalette::Window, QColor("#000000"));
    palette.setColor(QPalette::WindowText, QColor("#e9e9ee"));
    palette.setColor(QPalette::Base, QColor("#0b0b0d"));
    palette.setColor(QPalette::AlternateBase, QColor("#121216"));
    palette.setColor(QPalette::Text, QColor("#e9e9ee"));
    palette.setColor(QPalette::Button, QColor("#121216"));
    palette.setColor(QPalette::ButtonText, QColor("#e9e9ee"));
    palette.setColor(QPalette::BrightText, QColor("#ff5c6c"));
    palette.setColor(QPalette::Highlight, QColor("#ff3b52"));
    palette.setColor(QPalette::HighlightedText, QColor("#ffffff"));
    palette.setColor(QPalette::ToolTipBase, QColor("#0b0b0d"));
    palette.setColor(QPalette::ToolTipText, QColor("#f3f3f6"));
    palette.setColor(QPalette::PlaceholderText, QColor("#71717c"));
    palette.setColor(QPalette::Link, QColor("#ff5c6c"));
    palette.setColor(QPalette::LinkVisited, QColor("#ff8a96"));
    palette.setColor(QPalette::Disabled, QPalette::WindowText, QColor("#55555f"));
    palette.setColor(QPalette::Disabled, QPalette::Text, QColor("#55555f"));
    palette.setColor(QPalette::Disabled, QPalette::ButtonText, QColor("#55555f"));
    a.setPalette(palette);
    a.setStyleSheet(kTheme);

    QTranslator translator;
    const QStringList uiLanguages = QLocale::system().uiLanguages();
    for (const QString &locale: uiLanguages) {
        const QString baseName = "lang_" + QLocale(locale).name();
        if (translator.load(":/translations/" + baseName)) {
            QApplication::installTranslator(&translator);
            break;
        }
    }

    MainWindow w;
    w.show();

    // Development aid: render the window to a PNG without a compositor.
    if (screenshotMode) {
        w.resize(980, 560);
        if (auto *tabs = w.findChild<QTabWidget *>("tabWidget")) {
            bool ok = false;
            const int index = qEnvironmentVariableIntValue("MCC_SCREENSHOT_TAB", &ok);
            if (ok)
                tabs->setCurrentIndex(index);
        }
        const QString path = qEnvironmentVariable("MCC_SCREENSHOT");
        QTimer::singleShot(2500, [&w, path]() {
            w.grab().save(path);
            QCoreApplication::exit(0);
        });
    }

    return QApplication::exec();
}
