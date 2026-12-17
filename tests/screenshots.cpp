// SPDX-License-Identifier: GPL-3.0-or-later
//
// Renders every screen of the app into PNG files, driving the UI with the
// fake tools in tests/fake-tools (no real drive or root needed).
//
//   f3qt_screenshots <output-dir> [dark] [live] [font=<pt>] [size=<WxH>|size=min]
//
// "live" skips the fake tools and only captures the drive list as the app sees
// this machine right now (useful to check which disks are offered).
// "font=<pt>" sets the app font, as a desktop font setting would (the UI scales
// with it). "size=" renders at a given window size, or at the minimum size.

#include <QDir>
#include <QElapsedTimer>
#include <QEventLoop>
#include <QFont>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QStyleHints>
#include <QTimer>
#include <QtQml/QQmlExtensionPlugin>
#include <functional>

Q_IMPORT_QML_PLUGIN(F3QtPlugin)

namespace {

void wait(int ms)
{
    QEventLoop loop;
    QTimer::singleShot(ms, &loop, &QEventLoop::quit);
    loop.exec();
}

bool waitFor(const std::function<bool()> &pred, int timeoutMs)
{
    QElapsedTimer t;
    t.start();
    while (!pred()) {
        if (t.elapsed() > timeoutMs)
            return false;
        wait(50);
    }
    return true;
}

QObject *findByClass(QObject *root, const char *className)
{
    const auto all = root->findChildren<QObject *>();
    for (QObject *o : all)
        if (qstrcmp(o->metaObject()->className(), className) == 0)
            return o;
    return nullptr;
}

// F3Controller::State
enum { Idle, Running, Finished, Failed, Cancelled };

} // namespace

int main(int argc, char *argv[])
{
    const QString fakeRoot = QDir::temp().filePath(QStringLiteral("f3qt-shots-%1").arg(QCoreApplication::applicationPid()));
    bool live = false;
    for (int i = 1; i < argc; ++i)
        live |= qstrcmp(argv[i], "live") == 0;
    if (!live) {
        qputenv("F3QT_TOOL_DIR", FAKE_TOOLS_DIR);
        qputenv("FAKE_ROOT", fakeRoot.toLocal8Bit());
        qputenv("FAKE_SECONDS", "3");
    }

    QGuiApplication app(argc, argv);
    const QStringList args = app.arguments();
    const QDir out(args.value(1, QStringLiteral(".")));
    QDir().mkpath(out.path());
    const bool dark = args.contains(QStringLiteral("dark"));
    const QString suffix = dark ? QStringLiteral("-dark") : QString();
    QGuiApplication::styleHints()->setColorScheme(dark ? Qt::ColorScheme::Dark : Qt::ColorScheme::Light);
    QQuickStyle::setStyle(QStringLiteral("Basic"));
    // font=<points> mimics a desktop font size (offscreen has no desktop settings).
    for (const QString &arg : args) {
        if (arg.startsWith(QStringLiteral("font="))) {
            QFont font = QGuiApplication::font();
            font.setPointSizeF(arg.mid(5).toDouble());
            QGuiApplication::setFont(font);
        }
    }

    QQmlApplicationEngine engine;
    engine.loadFromModule("F3Qt", "Main");
    if (engine.rootObjects().isEmpty())
        return 1;
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
    if (QObject *theme = engine.singletonInstance<QObject *>("F3Qt", "Theme"))
        theme->setProperty("dark", dark);   // offscreen platforms ignore color scheme requests
    QObject *f3 = findByClass(window, "F3Controller");
    QObject *drives = findByClass(window, "DriveModel");
    QObject *testPage = window->findChild<QObject *>(QStringLiteral("testPage"));
    if (!f3 || !drives || !testPage)
        qFatal("could not find app objects");

    auto state = [f3] { return f3->property("state").toInt(); };
    auto shot = [&](const QString &name) {
        wait(450);   // let transitions settle
        const QString path = out.filePath(name + suffix + QStringLiteral(".png"));
        window->grabWindow().save(path);
        qInfo("%s", qPrintable(path));
    };
    auto refreshDrives = [&] {
        QMetaObject::invokeMethod(drives, "refresh");
        wait(600);
    };
    auto finish = [&] {
        if (!waitFor([&] { return state() != Running; }, 30000))
            qWarning("timed out waiting for the test to finish");
        wait(500);
    };
    // Opens a popup (a QML type such as ConfirmDialog, optionally the one with
    // this title), captures it, and closes it again.
    auto shotPopup = [&](const QString &name, const char *type, const QString &title = {}) {
        QObject *popup = nullptr;
        const auto all = window->findChildren<QObject *>();
        for (QObject *o : all) {
            if (QByteArray(o->metaObject()->className()).startsWith(type)
                && (title.isEmpty() || o->property("title").toString() == title)) {
                popup = o;
                break;
            }
        }
        if (!popup) {
            qWarning("no %s popup to capture", type);
            return;
        }
        QMetaObject::invokeMethod(popup, "open");
        shot(name);
        QMetaObject::invokeMethod(popup, "close");
        wait(300);
    };
    // The fake USB drive, as the pages pass it to the controller.
    auto fakeDrive = [&] {
        int row = -1;
        QMetaObject::invokeMethod(drives, "indexOfPath", qReturnArg(row), QStringLiteral("/dev/sdz"));
        QVariantMap drive;
        QMetaObject::invokeMethod(drives, "get", qReturnArg(drive), row);
        return drive;
    };
    auto resetTo = [&](int page) {
        QMetaObject::invokeMethod(f3, "reset");
        window->setProperty("page", page);
    };

    // The window's own default size, unless size=WxH or size=min is given.
    for (const QString &arg : args) {
        if (arg == QStringLiteral("size=min")) {
            window->resize(window->minimumSize());
        } else if (arg.startsWith(QStringLiteral("size="))) {
            const QStringList wh = arg.mid(5).split(u'x');
            window->resize(wh.value(0).toInt(), wh.value(1).toInt());
        }
    }
    wait(300);

    if (live) {
        wait(1500);
        shot(QStringLiteral("00-live-drives"));
        return 0;
    }

    qputenv("FAKE_DRIVES", "0");
    refreshDrives();
    shot(QStringLiteral("01-drives-empty"));

    qputenv("FAKE_DRIVES", "1");
    refreshDrives();
    shot(QStringLiteral("02-drives"));

    window->setProperty("selectedPath", QStringLiteral("/dev/sdz"));
    shot(QStringLiteral("03-drives-selected"));
    shotPopup(QStringLiteral("03b-help"), "HelpDrawer");

    window->setProperty("page", 1);
    shot(QStringLiteral("04-test-probe"));
    testPage->setProperty("mode", QStringLiteral("full"));
    shot(QStringLiteral("05-test-full"));

    // Quick probe: counterfeit, then fix.
    qputenv("FAKE_VERDICT", "counterfeit");
    QMetaObject::invokeMethod(f3, "startProbe", fakeDrive(), false, false);
    wait(1200);
    shot(QStringLiteral("06-progress-probe"));
    finish();
    shot(QStringLiteral("07-result-counterfeit"));
    shotPopup(QStringLiteral("07b-fix-dialog"), "ConfirmDialog", QStringLiteral("Fix this drive?"));

    QMetaObject::invokeMethod(f3, "startFix");
    finish();
    shot(QStringLiteral("08-result-fixed"));

    // Full test: passes.
    resetTo(1);
    QMetaObject::invokeMethod(f3, "startFullTest", fakeDrive(), false, false);
    wait(2200);
    shot(QStringLiteral("09-progress-full"));
    finish();
    shot(QStringLiteral("10-result-full-ok"));

    // Full test: nothing lost, but files filled half the drive.
    resetTo(1);
    QVariantMap halfFree = fakeDrive();
    halfFree[QStringLiteral("sizeBytes")] = 2 * halfFree.value(QStringLiteral("sizeBytes")).toLongLong();
    QMetaObject::invokeMethod(f3, "startFullTest", halfFree, false, false);
    finish();
    shot(QStringLiteral("10b-result-full-partial"));

    // Full test: data lost.
    qputenv("FAKE_LOST", "1");
    resetTo(1);
    QMetaObject::invokeMethod(f3, "startFullTest", fakeDrive(), false, false);
    finish();
    shot(QStringLiteral("11-result-full-lost"));
    qunsetenv("FAKE_LOST");

    // Probe: genuine.
    qputenv("FAKE_VERDICT", "genuine");
    resetTo(1);
    QMetaObject::invokeMethod(f3, "startProbe", fakeDrive(), false, false);
    finish();
    shot(QStringLiteral("12-result-genuine"));

    // Probe: password prompt dismissed.
    qputenv("FAKE_PKEXEC_DENY", "1");
    resetTo(1);
    QMetaObject::invokeMethod(f3, "startProbe", fakeDrive(), false, false);
    finish();
    shot(QStringLiteral("13-result-auth-failed"));

    QDir(fakeRoot).removeRecursively();
    return 0;
}
