cmake_minimum_required(VERSION 3.25)

project(MSIControl VERSION 0.5.2 LANGUAGES CXX)

set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_POSITION_INDEPENDENT_CODE ON)

option(MCC_UI_PREVIEW
    "Build the Qt Quick UI without the MSI-EC backend (no hardware control)" OFF)
if(WIN32)
    # MSI Control talks to msi-ec over the Linux D-Bus system bus. On
    # Windows only the UI preview build is available; see README.
    set(MCC_UI_PREVIEW ON)
endif()

find_package(Qt6 6.4 REQUIRED COMPONENTS
    Qml
    Quick
    QuickControls2
    LinguistTools
)
if(NOT MCC_UI_PREVIEW)
    find_package(Qt6 6.4 REQUIRED COMPONENTS DBus)
endif()

qt_standard_project_setup()

set(PROJECT_SOURCES
    src/qmlmain.cpp
    src/mcccontroller.cpp src/mcccontroller.h
    src/operate.cpp src/operate.h
    src/powermonitor.cpp src/powermonitor.h
    src/helper.cpp src/helper.h
    src/msi-ec_helper.cpp src/msi-ec_helper.h
    src/settings.cpp src/settings.h
    src/resources.qrc
    src/qml/qml.qrc
)

#TODO: use I18N_SOURCE_LANGUAGE in qt_standard_project_setup() for translation
#when buntu/mint ship qt6.8
set(TS_FILES
    MSIControl_de_DE.ts
    MSIControl_en.ts
    MSIControl_es.ts
    MSIControl_eu.ts
    MSIControl_fi_FI.ts
    MSIControl_fr.ts
    MSIControl_hu.ts
    MSIControl_it.ts
    MSIControl_nb.ts
    MSIControl_nl_NL.ts
    MSIControl_pt_BR.ts
    MSIControl_pt_PT.ts
    MSIControl_ru.ts
    MSIControl_tr.ts
    MSIControl_vi.ts
    MSIControl_zh_CN.ts
)

qt_add_executable(msi-control
    ${PROJECT_SOURCES}
)

if(WIN32)
    enable_language(RC)
    target_sources(msi-control PRIVATE src/msi-control.rc)
endif()

qt_add_translations(msi-control
    TS_FILES ${TS_FILES}
    LUPDATE_OPTIONS
        -no-obsolete
        -locations none
)

if(NOT MCC_UI_PREVIEW)
    add_subdirectory(src/helper ${CMAKE_BINARY_DIR}/helper)
endif()

target_link_libraries(msi-control PRIVATE
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
)

if(NOT MCC_UI_PREVIEW)
    target_link_libraries(msi-control PRIVATE Qt6::DBus)
else()
    target_compile_definitions(msi-control PRIVATE MCC_NO_EC_BACKEND)
endif()

target_compile_definitions(msi-control PRIVATE
    MSI_CONTROL_VERSION="${PROJECT_VERSION}")
