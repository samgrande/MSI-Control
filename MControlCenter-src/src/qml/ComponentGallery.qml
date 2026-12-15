import QtQuick
import QtQuick.Layouts

Rectangle {
    id: galleryRoot
    width: Theme.windowWidth
    height: Theme.windowHeight
    color: Theme.bg
    radius: Theme.windowRadius
    border.width: Theme.windowBorderWidth
    border.color: Theme.windowBorder

    property int activeNav: 0
    property int activeSeg: 3
    property bool toggleOffState: false
    property bool toggleOnState: true
    property int fanLow: 30
    property int fanMid: 85
    property int fanHot: 135
    property int fanMax: 150

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Left rail showcase: NavItem & StatusChip states
        Rectangle {
            Layout.preferredWidth: Theme.railWidth
            Layout.fillHeight: true
            color: "transparent"

            Rectangle {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                width: Theme.dividerHeight
                color: Theme.border
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.topMargin: Theme.railPadV
                anchors.bottomMargin: Theme.railPadV
                anchors.leftMargin: Theme.railPadH
                anchors.rightMargin: Theme.railPadH
                spacing: Theme.railGap

                Text {
                    Layout.leftMargin: Theme.logoMarginLeft
                    Layout.bottomMargin: Theme.logoMarginBottom
                    text: "COMPONENT\nGALLERY"
                    color: Theme.text
                    font.family: Theme.fontDisplay
                    font.weight: Font.Black
                    font.pixelSize: Theme.logoFontSize
                    font.letterSpacing: Theme.logoLetterSpacing
                    lineHeight: Theme.logoLineHeight
                }

                Text {
                    Layout.leftMargin: Theme.logoMarginLeft
                    Layout.bottomMargin: Theme.subMarginBottom
                    text: "NAV / STATUS"
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                }

                NavItem {
                    Layout.fillWidth: true
                    text: "Selected"
                    active: galleryRoot.activeNav === 0
                    onClicked: galleryRoot.activeNav = 0
                }
                NavItem {
                    Layout.fillWidth: true
                    text: "Unselected"
                    active: galleryRoot.activeNav === 1
                    onClicked: galleryRoot.activeNav = 1
                }
                NavItem {
                    Layout.fillWidth: true
                    text: "Disabled"
                    active: false
                    enabled: false
                }
                NavItem {
                    Layout.fillWidth: true
                    text: "Disabled active"
                    active: true
                    enabled: false
                }

                Item { Layout.fillHeight: true }

                Text {
                    Layout.leftMargin: Theme.logoMarginLeft
                    text: "STATUS CHIP"
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                }

                StatusChip {
                    Layout.fillWidth: true
                    text: "MSI-EC"
                    offline: false
                }
                StatusChip {
                    Layout.fillWidth: true
                    text: "EC OFFLINE"
                    offline: true
                }
            }
        }

        // Main area showcase
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: Theme.mainPadV
            Layout.bottomMargin: Theme.mainPadV
            Layout.leftMargin: Theme.mainPadH
            Layout.rightMargin: Theme.mainPadH
            spacing: Theme.mainGap

            ColumnLayout {
                spacing: Theme.rsMarginTop
                Text {
                    text: "THEME / DOTO + SPACE GROTESK + SPACE MONO"
                    color: Theme.label
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.labelFontSize
                    font.letterSpacing: Theme.labelLetterSpacing
                }
                Text {
                    text: "Design System"
                    color: Theme.text
                    font.family: Theme.fontDisplay
                    font.weight: Font.Black
                    font.pixelSize: Theme.headingFontSize
                    font.letterSpacing: Theme.headingLetterSpacing
                }
            }

            // StatCard & DotBar states
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gridGap

                StatCard {
                    Layout.fillWidth: true
                    label: "CPU TEMP (HOT)"
                    value: "77"
                    unit: " °C"
                    progress: 0.77
                    accent: true
                }
                StatCard {
                    Layout.fillWidth: true
                    label: "GPU TEMP"
                    value: "67"
                    unit: " °C"
                    progress: 0.67
                }
                StatCard {
                    Layout.fillWidth: true
                    label: "GPU FAN (OFF)"
                    value: "OFF"
                    unit: ""
                    progress: 0
                }
                StatCard {
                    Layout.fillWidth: true
                    label: "UNAVAILABLE"
                    value: "-"
                    unit: ""
                    progress: 0
                    available: false
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.gridGap

                // Left column: SegmentedControl, ToggleSwitch, StepperButton, DotBar
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 2
                    spacing: Theme.gridGap

                    Card {
                        Layout.fillWidth: true
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: Theme.gridGap

                            Text {
                                Layout.fillWidth: true
                                text: "SEGMENTED CONTROL (ENABLED / DISABLED)"
                                color: Theme.label
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.labelFontSize
                                font.letterSpacing: Theme.labelLetterSpacing
                                elide: Text.ElideRight
                            }

                            SegmentedControl {
                                Layout.fillWidth: true
                                items: ["Performance", "Balanced", "Silent", "Super battery"]
                                currentIndex: galleryRoot.activeSeg
                                onActivated: (i) => galleryRoot.activeSeg = i
                            }

                            SegmentedControl {
                                Layout.fillWidth: true
                                items: ["Performance", "Balanced", "Silent", "Super battery"]
                                currentIndex: 0
                                enabled: false
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: Theme.gridGap

                        Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            ColumnLayout {
                                anchors.fill: parent
                                spacing: Theme.gridGap

                                Text {
                                    Layout.fillWidth: true
                                    text: "TOGGLE SWITCH (54X30)"
                                    color: Theme.label
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.labelFontSize
                                    font.letterSpacing: Theme.labelLetterSpacing
                                    elide: Text.ElideRight
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.rowGap
                                    Text {
                                        Layout.fillWidth: true
                                        text: "Off / On"
                                        color: Theme.text
                                        font.family: Theme.fontBody
                                        font.pixelSize: Theme.rowTitleFontSize
                                        elide: Text.ElideRight
                                    }
                                    ToggleSwitch {
                                        checked: galleryRoot.toggleOffState
                                        onToggled: (v) => galleryRoot.toggleOffState = v
                                    }
                                    ToggleSwitch {
                                        checked: galleryRoot.toggleOnState
                                        onToggled: (v) => galleryRoot.toggleOnState = v
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.rowGap
                                    Text {
                                        Layout.fillWidth: true
                                        text: "Disabled"
                                        color: Theme.muted
                                        font.family: Theme.fontBody
                                        font.pixelSize: Theme.rowTitleFontSize
                                        elide: Text.ElideRight
                                    }
                                    ToggleSwitch {
                                        checked: false
                                        enabled: false
                                    }
                                    ToggleSwitch {
                                        checked: true
                                        enabled: false
                                    }
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }

                        Card {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            ColumnLayout {
                                anchors.fill: parent
                                spacing: Theme.gridGap

                                Text {
                                    Layout.fillWidth: true
                                    text: "STEPPER & PILL BUTTONS"
                                    color: Theme.label
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.labelFontSize
                                    font.letterSpacing: Theme.labelLetterSpacing
                                    elide: Text.ElideRight
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.navGap
                                    StepperButton { text: "−" }
                                    StepperButton { text: "+" }
                                    StepperButton { text: "Reset" }
                                    Item { Layout.fillWidth: true }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.navGap
                                    StepperButton { text: "Apply"; primary: true }
                                    StepperButton { text: "Off"; enabled: false }
                                    StepperButton { text: "Off"; primary: true; enabled: false }
                                    Item { Layout.fillWidth: true }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "DOTBAR (0 / 60 / 85%)"
                                    color: Theme.label
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.labelFontSize
                                    font.letterSpacing: Theme.labelLetterSpacing
                                    elide: Text.ElideRight
                                }
                                DotBar { Layout.fillWidth: true; progress: 0.0 }
                                DotBar { Layout.fillWidth: true; progress: 0.60 }
                                DotBar { Layout.fillWidth: true; progress: 0.85; accent: true }
                                Item { Layout.fillHeight: true }
                            }
                        }
                    }
                }

                // Right column: FanSlider states
                Card {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    ColumnLayout {
                        anchors.fill: parent
                        spacing: Theme.gridGap

                        Text {
                            Layout.fillWidth: true
                            text: "FAN SLIDER (<135 / >=135 / OFF)"
                            color: Theme.label
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.labelFontSize
                            font.letterSpacing: Theme.labelLetterSpacing
                            elide: Text.ElideRight
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: Theme.segPad

                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: "<45°"
                                value: galleryRoot.fanLow
                                onMoved: (v) => galleryRoot.fanLow = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: "60°"
                                value: galleryRoot.fanMid
                                onMoved: (v) => galleryRoot.fanMid = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: "75°"
                                value: galleryRoot.fanHot
                                onMoved: (v) => galleryRoot.fanHot = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: "82°"
                                value: galleryRoot.fanMax
                                onMoved: (v) => galleryRoot.fanMax = v
                            }
                            FanSlider {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                tempLabel: "OFF"
                                value: 60
                                enabled: false
                            }
                        }
                    }
                }
            }
        }
    }
}
