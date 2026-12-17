cmake_minimum_required(VERSION 3.21)

project(fake-flash-finder VERSION 1.0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
# build/compile_commands.json lets clangd-based editors find Qt's headers.
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 LinguistTools)
qt_standard_project_setup(REQUIRES 6.5 I18N_TRANSLATED_LANGUAGES zh_CN)
if(QT_KNOWN_POLICY_QTP0004)
    qt_policy(SET QTP0004 NEW)
endif()

option(F3QT_BUILD_TESTS "Build unit tests" ON)

# Backend shared by the app and the tests.
qt_add_library(f3qt_backend STATIC
    src/backend/f3output.h src/backend/f3output.cpp
)
target_link_libraries(f3qt_backend PUBLIC Qt6::Core)
target_include_directories(f3qt_backend PUBLIC src/backend)

# The QML UI and its C++ types, as a static QML module. The app and the
# screenshot harness both link it.
qt_add_library(f3qt_ui STATIC)
set_source_files_properties(src/qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

file(GLOB_RECURSE F3QT_QML_FILES RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS src/qml/*.qml)
# Keep the qrc layout flat (qrc:/qt/qml/F3Qt/<File>.qml) so every QML file
# sees the others without extra imports, while the source tree stays organised.
foreach(f IN LISTS F3QT_QML_FILES)
    get_filename_component(_name ${f} NAME)
    set_source_files_properties(${f} PROPERTIES QT_RESOURCE_ALIAS ${_name})
endforeach()
set_source_files_properties(src/qml/icons/app.svg PROPERTIES QT_RESOURCE_ALIAS icons/app.svg)

qt_add_qml_module(f3qt_ui
    URI F3Qt
    VERSION 1.0
    RESOURCE_PREFIX /qt/qml
    OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/F3Qt
    SOURCES
        src/backend/f3controller.h src/backend/f3controller.cpp
        src/backend/drivemodel.h src/backend/drivemodel.cpp
    QML_FILES ${F3QT_QML_FILES}
    RESOURCES src/qml/icons/app.svg
)
# Compile QML to bytecode only. Compiling it to C++ uses Qt's private API, which
# would tie the packages to the exact Qt version they were built against.
set_target_properties(f3qt_ui PROPERTIES QT_QMLCACHEGEN_ARGUMENTS "--only-bytecode")
target_compile_definitions(f3qt_ui PRIVATE APP_VERSION="${PROJECT_VERSION}")
target_compile_options(f3qt_ui PRIVATE $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall -Wextra>)
target_link_libraries(f3qt_ui PRIVATE f3qt_backend Qt6::Gui Qt6::Qml Qt6::Quick)

qt_add_executable(fake-flash-finder src/main.cpp)
target_compile_definitions(fake-flash-finder PRIVATE APP_VERSION="${PROJECT_VERSION}")
target_compile_options(fake-flash-finder PRIVATE $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall -Wextra>)
target_link_libraries(fake-flash-finder PRIVATE f3qt_uiplugin Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2)

# With a shared Qt, Qt's own QML plugins load at runtime; the static-link
# import scan is unnecessary and only produces noise with distro packages.
if(QT6_IS_SHARED_LIBS_BUILD)
    set_target_properties(fake-flash-finder PROPERTIES QT_QML_MODULE_NO_IMPORT_SCAN ON)
endif()

qt_add_lupdate(SOURCE_TARGETS f3qt_ui fake-flash-finder TS_FILES src/translations/fake-flash-finder_zh_CN.ts)
qt_add_lrelease(TS_FILES src/translations/fake-flash-finder_zh_CN.ts QM_FILES_OUTPUT_VARIABLE F3QT_QM_FILES)
qt_add_resources(fake-flash-finder "translations" PREFIX /i18n BASE ${CMAKE_CURRENT_BINARY_DIR} FILES ${F3QT_QM_FILES})

include(GNUInstallDirs)
install(TARGETS fake-flash-finder RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES packaging/fake-flash-finder.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES src/qml/icons/app.svg
        DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps
        RENAME fake-flash-finder.svg)

# .deb package: `cpack -G DEB` in the build directory (see build.sh).
# Library dependencies are found by dpkg-shlibdeps; the QML modules and the
# tools the app runs are not linked, so they are listed by hand.
install(FILES LICENSE DESTINATION ${CMAKE_INSTALL_DOCDIR} RENAME copyright)
set(CPACK_GENERATOR DEB)
set(CPACK_PACKAGE_NAME fake-flash-finder)
set(CPACK_PACKAGE_CONTACT "Peter van der Woude <pandawoude@gmail.com>")
set(CPACK_PACKAGE_DESCRIPTION_SUMMARY "Check whether a USB drive or memory card is fake")
set(CPACK_PACKAGE_DESCRIPTION "A desktop app that finds out whether a USB drive or memory card\n really holds as much as it claims, using F3 (Fight Flash Fraud).")
set(CPACK_PACKAGING_INSTALL_PREFIX /usr)
set(CPACK_INSTALL_DEFAULT_DIRECTORY_PERMISSIONS
    OWNER_READ OWNER_WRITE OWNER_EXECUTE GROUP_READ GROUP_EXECUTE WORLD_READ WORLD_EXECUTE)
set(CPACK_STRIP_FILES ON)
set(CPACK_DEBIAN_FILE_NAME DEB-DEFAULT)
set(CPACK_DEBIAN_PACKAGE_RELEASE 1)
set(CPACK_DEBIAN_PACKAGE_SECTION utils)
set(CPACK_DEBIAN_PACKAGE_SHLIBDEPS ON)
set(CPACK_DEBIAN_PACKAGE_DEPENDS
    "f3, udisks2, pkexec, util-linux, qml6-module-qtquick, qml6-module-qtquick-controls, qml6-module-qtquick-layouts, qml6-module-qtquick-shapes, qml6-module-qtquick-templates, qml6-module-qtquick-window, qml6-module-qtqml-workerscript")
include(CPack)

if(F3QT_BUILD_TESTS)
    enable_testing()
    find_package(Qt6 REQUIRED COMPONENTS Test)
    find_package(Qt6 REQUIRED COMPONENTS QmlIntegration)
    add_executable(tst_f3output tests/tst_f3output.cpp src/backend/drivemodel.cpp src/backend/drivemodel.h)
    target_link_libraries(tst_f3output PRIVATE f3qt_backend Qt6::Test Qt6::QmlIntegration)
    target_compile_definitions(tst_f3output PRIVATE FIXTURE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/tests/fixtures")
    add_test(NAME tst_f3output COMMAND tst_f3output)

    # Whole runs through the controller, with the fake tools.
    add_executable(tst_f3controller tests/tst_f3controller.cpp
        src/backend/f3controller.cpp src/backend/f3controller.h
        src/backend/drivemodel.cpp src/backend/drivemodel.h)
    target_link_libraries(tst_f3controller PRIVATE f3qt_backend Qt6::Gui Qt6::Test Qt6::QmlIntegration)
    target_compile_definitions(tst_f3controller PRIVATE
        FAKE_TOOLS_DIR="${CMAKE_CURRENT_SOURCE_DIR}/tests/fake-tools")
    add_test(NAME tst_f3controller COMMAND tst_f3controller)

    # Renders every screen with fake tools into PNGs (for design review).
    qt_add_executable(f3qt_screenshots tests/screenshots.cpp)
    target_link_libraries(f3qt_screenshots PRIVATE f3qt_uiplugin f3qt_ui Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2)
    target_compile_definitions(f3qt_screenshots PRIVATE
        FAKE_TOOLS_DIR="${CMAKE_CURRENT_SOURCE_DIR}/tests/fake-tools")
    if(QT6_IS_SHARED_LIBS_BUILD)
        set_target_properties(f3qt_screenshots PROPERTIES QT_QML_MODULE_NO_IMPORT_SCAN ON)
    endif()
endif()
