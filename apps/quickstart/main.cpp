#include <QGuiApplication>
#include <QLoggingCategory>
#include <QLibraryInfo>
#include <QQmlApplicationEngine>
#include <QCoreApplication>
#include <QDebug>
#include <QUrl>

int main(int argc, char *argv[])
{
    QGuiApplication application(argc, argv);
    QCoreApplication::setApplicationName(QStringLiteral("N0metry Quickstart"));
    QCoreApplication::setOrganizationName(QStringLiteral("N0metry"));

    QQmlApplicationEngine engine;
    engine.addImportPath(QString::fromUtf8(N0METRY_QML_IMPORT_ROOT));
    engine.addImportPath(QLibraryInfo::path(QLibraryInfo::QmlImportsPath));
    engine.load(QUrl(QStringLiteral("qrc:/n0metry-quickstart/Main.qml")));

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "N0metry Quickstart could not load its QML entry point.";
        return 1;
    }

    return application.exec();
}
