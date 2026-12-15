// AMOLED / Nothing OS inspired theme for MControlCenter.
// Monochrome, hairline borders, muted typography, segmented pills.
#pragma once

inline constexpr const char *kTheme = R"QSS(
* { outline: none; }
QWidget {
    color: #f0f0f0;
    font-family: "Noto Sans";
    font-size: 13px;
}
QMainWindow, QDialog, QMessageBox { background-color: #000000; }
QWidget#centralwidget { background-color: #000000; }

/* ---------------------------------------------------------------- header */
QWidget#headerBar {
    background: transparent;
    border: none;
}
QLabel#brandMark {
    background: #0b0b0b;
    color: #e6e6e6;
    border: 1px solid #272727;
    border-radius: 9px;
    padding: 4px 10px 2px 10px;
    font-size: 16px;
    font-weight: 600;
}
QLabel#appTitleLabel {
    color: #f5f5f5;
    font-size: 18px;
    font-weight: 600;
}
QLabel#appSubtitleLabel {
    color: #6a6a6a;
    font-size: 9px;
    font-weight: 700;
}
QLabel#statusDot {
    color: #b8b8b8;
    background: #0b0b0b;
    border: 1px solid #222222;
    border-radius: 12px;
    padding: 5px 12px;
    font-size: 10px;
    font-weight: 600;
}
QLabel#statusDot[ok="false"] {
    color: #ff7b7b;
    background: #100809;
    border-color: #3a1b1e;
}

/* ------------------------------------------------------------------ tabs */
QTabWidget#tabWidget::pane {
    background: #050505;
    border: 1px solid #1b1b1b;
    border-radius: 18px;
    top: -1px;
}
QTabWidget#tabWidget > QTabBar {
    background: #0a0a0a;
    border: 1px solid #1f1f1f;
    border-radius: 18px;
    padding: 4px;
    margin: 0 24px 12px 24px;
}
QTabWidget#tabWidget > QTabBar::tab {
    background: #181818;
    color: #929292;
    border: 1px solid #262626;
    border-radius: 14px;
    padding: 7px 16px;
    font-weight: 500;
}
QTabWidget#tabWidget > QTabBar::tab:hover {
    color: #e6e6e6;
    background: #1a1a1a;
    border-color: #333333;
}
QTabWidget#tabWidget > QTabBar::tab:selected {
    color: #080808;
    background: #e8e8e8;
    border: 1px solid #e8e8e8;
}
QTabWidget#tabWidget > QTabBar::tab:selected:hover {
    background: #f2f2f2;
    border-color: #f2f2f2;
}
QTabWidget#tabWidget > QTabBar::tab:disabled { color: #3a3a3a; }

QTabWidget#fanControlTabWidget::pane {
    background: #070707;
    border: 1px solid #1c1c1c;
    border-radius: 14px;
    top: -1px;
}
QTabWidget#fanControlTabWidget > QTabBar {
    background: #0a0a0a;
    border: 1px solid #1c1c1c;
    border-radius: 16px;
    padding: 3px;
    margin-bottom: 8px;
}
QTabWidget#fanControlTabWidget > QTabBar::tab {
    background: #111111;
    color: #8a8a8a;
    border: 1px solid #202020;
    border-radius: 12px;
    padding: 6px 16px;
    margin: 0 2px;
    font-weight: 500;
}
QTabWidget#fanControlTabWidget > QTabBar::tab:hover {
    background: #1b1b1b;
    color: #e0e0e0;
    border-color: #303030;
}
QTabWidget#fanControlTabWidget > QTabBar::tab:selected {
    background: #d8d8d8;
    color: #080808;
    border: 1px solid #d8d8d8;
}
QWidget#overviewTab, QWidget#batteryTab, QWidget#fanControlTab,
QWidget#keyboardTab, QWidget#aboutTab, QWidget#debugTab,
QWidget#tabWidgetPage1, QWidget#tabWidgetPage2 {
    background: transparent;
}

/* ----------------------------------------------------------------- cards */
QFrame#batteryTile, QFrame#chargeLimitTile, QFrame#cpuTempTile,
QFrame#gpuTempTile, QFrame#cpuFanTile, QFrame#gpuFanTile {
    background: #0b0b0b;
    border: 1px solid #1d1d1d;
    border-radius: 16px;
}
QFrame#modeFormWidget, QFrame#quickCard, QFrame#batteryCard,
QFrame#keyboardCard, QFrame#aboutCard, QFrame#warningCard {
    background: #0a0a0a;
    border: 1px solid #1d1d1d;
    border-radius: 18px;
}
QFrame#line_3, QFrame#quickLine, QFrame#batteryLine {
    background: #1b1b1b;
    border: none;
    min-height: 1px;
    max-height: 1px;
}

QLabel#BatteryChargeLabel, QLabel#batteryThresholdLabel,
QLabel#cpuTempLabel, QLabel#gpuTempLabel, QLabel#cpuFanLabel,
QLabel#gpuFanLabel {
    color: #747474;
    font-size: 10px;
    font-weight: 600;
}
QLabel#BatteryChargeValueLabel, QLabel#batteryThresholdValueLabel,
QLabel#cpuTempValueLabel, QLabel#gpuTempValueLabel,
QLabel#fan1ValueLabel, QLabel#fan2ValueLabel {
    color: #f4f4f4;
    font-size: 22px;
    font-weight: 500;
}
QLabel#performanceHeading, QLabel#quickHeading, QLabel#batteryHeading,
QLabel#keyboardBacklightLabel {
    color: #eeeeee;
    font-size: 14px;
    font-weight: 600;
}
QLabel#performanceHint, QLabel#label_5, QLabel#label_4, QLabel#label_6,
QLabel#label_7, QLabel#label_15, QLabel#label_16, QLabel#label_17,
QLabel#label_18 {
    color: #777777;
    font-size: 12px;
}
QLabel#label_19, QLabel#chargingStatusLabel { color: #777777; }
QLabel#chargingStatusValueLabel { color: #d6d6d6; font-weight: 500; }
QLabel#fanModeValueLabel {
    color: #d6d6d6;
    background: #141414;
    border: 1px solid #262626;
    border-radius: 9px;
    padding: 3px 10px;
    font-size: 11px;
    font-weight: 600;
}

/* --------------------------------------------------------------- about */
QLabel#versionLabel, QLabel#label_13, QLabel#label_12,
QLabel#ecVersionLabel, QLabel#ecBuildLabel, QLabel#gitHubLabel,
QLabel#label_11, QLabel#bugTrackerLabel, QLabel#keyboardModeLabel,
QLabel#keyboardBrightnessLabel {
    color: #777777;
}
QLabel#versionValueLabel, QLabel#QtVersionValue,
QLabel#MsiEcStatusLabel, QLabel#ecVersionValueLabel,
QLabel#ecBuildValueLabel, QLabel#gitHubValueLabel,
QLabel#MsiEcGitHubLabel, QLabel#bugTrackerValueLabel,
QLabel#label_10 {
    color: #dcdcdc;
    font-weight: 500;
}

/* ------------------------------------------------------------- selection */
QCheckBox, QRadioButton { spacing: 10px; color: #dcdcdc; }
QCheckBox::indicator, QGroupBox::indicator {
    width: 18px;
    height: 18px;
    border: 1px solid #333333;
    border-radius: 5px;
    background: #0a0a0a;
}
QCheckBox::indicator:hover, QGroupBox::indicator:hover { border-color: #5a5a5a; }
QCheckBox::indicator:checked, QGroupBox::indicator:checked {
    background: #e8e8e8;
    border-color: #e8e8e8;
    image: url(:/images/check);
}
QCheckBox::indicator:checked:hover, QGroupBox::indicator:checked:hover {
    background: #ffffff;
    border-color: #ffffff;
}
QCheckBox::indicator:disabled, QGroupBox::indicator:disabled {
    background: #080808;
    border-color: #1c1c1c;
}

QRadioButton::indicator {
    width: 18px;
    height: 18px;
    border: 1px solid #333333;
    border-radius: 9px;
    background: #0a0a0a;
}
QRadioButton::indicator:hover { border-color: #5a5a5a; }
QRadioButton::indicator:checked {
    border: 1px solid #e8e8e8;
    background: #e8e8e8;
    image: url(:/images/radio-dot);
}
QRadioButton::indicator:disabled {
    border-color: #1c1c1c;
    background: #080808;
}

/* --------------------------------------------------------------- buttons */
QPushButton {
    background: #141414;
    color: #e6e6e6;
    border: 1px solid #2a2a2a;
    border-radius: 9px;
    padding: 8px 18px;
    font-weight: 500;
    min-height: 18px;
}
QPushButton:hover { background: #1d1d1d; border-color: #3a3a3a; }
QPushButton:pressed { background: #0d0d0d; }
QPushButton:focus { border-color: #bdbdbd; }
QPushButton:disabled {
    background: #101010;
    color: #4a4a4a;
    border-color: #1c1c1c;
}
QPushButton#fanSpeedApplyButton, QPushButton#customBatteryApplyButton {
    background: #e8e8e8;
    color: #080808;
    border: 1px solid #e8e8e8;
}
QPushButton#fanSpeedApplyButton:hover,
QPushButton#customBatteryApplyButton:hover {
    background: #ffffff;
    border-color: #ffffff;
}
QPushButton#fanSpeedApplyButton:disabled,
QPushButton#customBatteryApplyButton:disabled {
    background: #141414;
    color: #505050;
    border-color: #202020;
}

/* ---------------------------------------------------------------- inputs */
QLineEdit, QSpinBox, QComboBox {
    background: #0a0a0a;
    color: #eeeeee;
    border: 1px solid #282828;
    border-radius: 9px;
    padding: 7px 10px;
    selection-background-color: #d8d8d8;
    selection-color: #080808;
}
QLineEdit:hover, QSpinBox:hover, QComboBox:hover { border-color: #3a3a3a; }
QLineEdit:focus, QSpinBox:focus, QComboBox:focus { border-color: #bdbdbd; }
QLineEdit:disabled, QSpinBox:disabled, QComboBox:disabled {
    background: #080808;
    color: #4f4f4f;
    border-color: #191919;
}
QSpinBox { padding-right: 24px; }
QSpinBox::up-button, QSpinBox::down-button {
    subcontrol-origin: border;
    width: 20px;
    background: transparent;
    border-left: 1px solid #282828;
}
QSpinBox::up-button {
    subcontrol-position: top right;
    border-top-right-radius: 9px;
}
QSpinBox::down-button {
    subcontrol-position: bottom right;
    border-bottom-right-radius: 9px;
}
QSpinBox::up-button:hover, QSpinBox::down-button:hover { background: #1a1a1a; }
QSpinBox::up-arrow { image: url(:/images/chevron-up); width: 10px; height: 10px; }
QSpinBox::down-arrow { image: url(:/images/chevron-down); width: 10px; height: 10px; }
QComboBox { padding-right: 30px; }
QComboBox::drop-down {
    subcontrol-origin: padding;
    subcontrol-position: top right;
    width: 28px;
    border-left: 1px solid #282828;
}
QComboBox::down-arrow {
    image: url(:/images/chevron-down);
    width: 12px;
    height: 12px;
}
QComboBox QAbstractItemView {
    background: #0c0c0c;
    color: #e0e0e0;
    border: 1px solid #2a2a2a;
    border-radius: 8px;
    padding: 4px;
    selection-background-color: #d8d8d8;
    selection-color: #080808;
    outline: none;
}
QComboBox QAbstractItemView::item {
    min-height: 28px;
    padding: 2px 8px;
}

/* ---------------------------------------------------------------- sliders */
QSlider::groove:horizontal {
    height: 6px;
    background: #242424;
    border-radius: 3px;
}
QSlider::sub-page:horizontal { background: #d8d8d8; border-radius: 3px; }
QSlider::add-page:horizontal { background: #242424; border-radius: 3px; }
QSlider::handle:horizontal {
    width: 16px;
    height: 16px;
    margin: -6px 0;
    background: #f0f0f0;
    border: 2px solid #080808;
    border-radius: 8px;
}
QSlider::groove:vertical {
    width: 6px;
    background: #242424;
    border-radius: 3px;
}
QSlider::sub-page:vertical { background: #242424; border-radius: 3px; }
QSlider::add-page:vertical { background: #d8d8d8; border-radius: 3px; }
QSlider::handle:vertical {
    width: 16px;
    height: 16px;
    margin: 0 -6px;
    background: #f0f0f0;
    border: 2px solid #080808;
    border-radius: 9px;
}
QSlider::handle:hover { background: #ffffff; }
QSlider::handle:disabled { background: #343434; border-color: #080808; }
QSlider::sub-page:horizontal:disabled,
QSlider::add-page:horizontal:disabled { background: #1a1a1a; }
QSlider::sub-page:vertical:disabled,
QSlider::add-page:vertical:disabled { background: #1a1a1a; }

/* ----------------------------------------------------------- fan labels */
QTabWidget#fanControlTabWidget QLabel {
    color: #7f7f7f;
    font-size: 11px;
}
QLabel#fan1Speed1Label, QLabel#fan1Speed2Label, QLabel#fan1Speed3Label,
QLabel#fan1Speed4Label, QLabel#fan1Speed5Label, QLabel#fan1Speed6Label,
QLabel#fan1Speed7Label, QLabel#fan2Speed1Label, QLabel#fan2Speed2Label,
QLabel#fan2Speed3Label, QLabel#fan2Speed4Label, QLabel#fan2Speed5Label,
QLabel#fan2Speed6Label, QLabel#fan2Speed7Label {
    color: #e0e0e0;
    font-size: 12px;
    font-weight: 600;
}

/* --------------------------------------------------------- group / menu */
QGroupBox {
    background: #0a0a0a;
    border: 1px solid #1d1d1d;
    border-radius: 16px;
    margin-top: 20px;
    padding: 12px 18px 18px 18px;
    font-weight: 600;
}
QGroupBox::title {
    subcontrol-origin: margin;
    subcontrol-position: top left;
    left: 18px;
    top: 2px;
    padding: 0 6px;
    color: #bdbdbd;
    font-size: 12px;
}

QScrollArea { background: transparent; border: none; }
QScrollArea > QWidget > QWidget { background: transparent; }
QScrollBar:vertical {
    width: 9px;
    margin: 2px;
    background: transparent;
}
QScrollBar::handle:vertical {
    min-height: 28px;
    background: #2a2a2a;
    border-radius: 3px;
}
QScrollBar::handle:vertical:hover { background: #444444; }
QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical { height: 0; }
QScrollBar::add-page:vertical, QScrollBar::sub-page:vertical { background: transparent; }
QScrollBar:horizontal {
    height: 9px;
    margin: 2px;
    background: transparent;
}
QScrollBar::handle:horizontal {
    min-width: 28px;
    background: #2a2a2a;
    border-radius: 3px;
}
QScrollBar::handle:horizontal:hover { background: #444444; }
QScrollBar::add-line:horizontal, QScrollBar::sub-line:horizontal { width: 0; }
QScrollBar::add-page:horizontal, QScrollBar::sub-page:horizontal { background: transparent; }

QMenu {
    background: #0c0c0c;
    color: #e0e0e0;
    border: 1px solid #2a2a2a;
    border-radius: 10px;
    padding: 5px;
}
QMenu::item { padding: 6px 22px 6px 12px; border-radius: 6px; }
QMenu::item:selected { background: #d8d8d8; color: #080808; }
QMenu::separator { height: 1px; background: #242424; margin: 5px 8px; }
QToolTip {
    background: #0c0c0c;
    color: #f0f0f0;
    border: 1px solid #3a3a3a;
    border-radius: 6px;
    padding: 5px 8px;
}

QWidget:disabled { color: #4a4a4a; }
)QSS";
