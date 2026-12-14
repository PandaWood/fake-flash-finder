// SPDX-License-Identifier: GPL-3.0-or-later

#include <QGuiApplication>
#include <QIcon>
#include <QLocale>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QTranslator>
#include <QtQml/QQmlExtensionPlugin>

// The UI lives in a static QML module (see CMakeLists.txt).
Q_IMPORT_QML_PLUGIN(F3QtPlugin)

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName(QStringLiteral("fake-flash-finder"));
    QGuiApplication::setApplicationDisplayName(QStringLiteral("Fake Flash Finder"));
    QGuiApplication::setApplicationVersion(QStringLiteral(APP_VERSION));
    QGuiApplication::setOrganizationName(QStringLiteral("fake-flash-finder"));
    QGuiApplication::setDesktopFileName(QStringLiteral("fake-flash-finder"));
    QGuiApplication::setWindowIcon(QIcon(QStringLiteral(":/qt/qml/F3Qt/icons/app.svg")));

    QTranslator translator;
    if (translator.load(QLocale(), QStringLiteral("fake-flash-finder"), QStringLiteral("_"),
                        QStringLiteral(":/i18n")))
        QGuiApplication::installTranslator(&translator);

    // The UI draws its own look; Basic is the style designed for customization.
    if (qEnvironmentVariableIsEmpty("QT_QUICK_CONTROLS_STYLE"))
        QQuickStyle::setStyle(QStringLiteral("Basic"));

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule("F3Qt", "Main");
    return app.exec();
}
