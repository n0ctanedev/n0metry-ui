#include "GlobalConfigurationCoordinator.h"

#include "EngineGlobalSettingsAdapter.h"

#include <QColor>
#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonParseError>
#include <QLockFile>
#include <QQmlContext>
#include <QQmlEngine>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>
#include <QSet>
#include <QStringList>
#include <QStringDecoder>
#include <QThread>
#include <QTimer>

#include <cmath>
#include <unistd.h>

namespace N0metry::Host {
namespace {

QJsonObject globalDefaults()
{
    return {
        {QStringLiteral("appearance.mode"), QStringLiteral("dark")},
        {QStringLiteral("density.mode"), QStringLiteral("comfortable")},
        {QStringLiteral("ui.scale"), 100},
        {QStringLiteral("text.scale"), 100},
        {QStringLiteral("color.seed"), QStringLiteral("#FF0000")},
        {QStringLiteral("color.chroma"), 100},
        {QStringLiteral("color.contrast"), 100},
        {QStringLiteral("color.neon"), 100}
    };
}

class DuplicateKeyScanner
{
public:
    explicit DuplicateKeyScanner(const QString &input)
        : m_input(input)
    {
    }

    bool scan(QString *diagnostic)
    {
        skipWhitespace();
        if (!scanValue(diagnostic))
            return false;
        skipWhitespace();
        if (m_position != m_input.size()) {
            *diagnostic = QStringLiteral("Unexpected trailing data after JSON value.");
            return false;
        }
        return true;
    }

private:
    void skipWhitespace()
    {
        while (m_position < m_input.size()
               && (m_input.at(m_position) == QLatin1Char(' ')
                   || m_input.at(m_position) == QLatin1Char('\t')
                   || m_input.at(m_position) == QLatin1Char('\r')
                   || m_input.at(m_position) == QLatin1Char('\n'))) {
            ++m_position;
        }
    }

    bool scanString(QString *decoded, QString *diagnostic)
    {
        const qsizetype start = m_position;
        if (m_position >= m_input.size() || m_input.at(m_position) != QLatin1Char('"'))
            return false;

        ++m_position;
        bool closed = false;
        while (m_position < m_input.size()) {
            const QChar character = m_input.at(m_position);
            if (character == QLatin1Char('"')) {
                ++m_position;
                closed = true;
                break;
            }
            if (character.unicode() < 0x20) {
                *diagnostic = QStringLiteral("Control character inside JSON string.");
                return false;
            }
            if (character == QLatin1Char('\\')) {
                ++m_position;
                if (m_position >= m_input.size()) {
                    *diagnostic = QStringLiteral("Unterminated JSON escape sequence.");
                    return false;
                }
                if (m_input.at(m_position) == QLatin1Char('u')) {
                    if (m_position + 4 >= m_input.size()) {
                        *diagnostic = QStringLiteral("Incomplete JSON Unicode escape.");
                        return false;
                    }
                    m_position += 5;
                } else {
                    ++m_position;
                }
            } else {
                ++m_position;
            }
        }

        if (!closed) {
            *diagnostic = QStringLiteral("Unterminated JSON string.");
            return false;
        }

        const QString token = m_input.mid(start, m_position - start);
        QJsonParseError error;
        const QJsonDocument decodedDocument = QJsonDocument::fromJson(
            QByteArray("[") + token.toUtf8() + QByteArray("]"), &error
        );
        if (error.error != QJsonParseError::NoError || !decodedDocument.isArray()
            || decodedDocument.array().size() != 1
            || !decodedDocument.array().at(0).isString()) {
            *diagnostic = QStringLiteral("Invalid JSON string token.");
            return false;
        }
        *decoded = decodedDocument.array().at(0).toString();
        return true;
    }

    bool scanObject(QString *diagnostic)
    {
        ++m_position;
        skipWhitespace();
        QSet<QString> keys;
        if (m_position < m_input.size() && m_input.at(m_position) == QLatin1Char('}')) {
            ++m_position;
            return true;
        }

        while (m_position < m_input.size()) {
            QString key;
            if (!scanString(&key, diagnostic))
                return false;
            if (keys.contains(key)) {
                *diagnostic = QStringLiteral("Duplicate JSON object key '%1'.").arg(key);
                return false;
            }
            keys.insert(key);
            skipWhitespace();
            if (m_position >= m_input.size() || m_input.at(m_position) != QLatin1Char(':')) {
                *diagnostic = QStringLiteral("Expected ':' after JSON object key.");
                return false;
            }
            ++m_position;
            skipWhitespace();
            if (!scanValue(diagnostic))
                return false;
            skipWhitespace();

            if (m_position < m_input.size() && m_input.at(m_position) == QLatin1Char('}')) {
                ++m_position;
                return true;
            }
            if (m_position >= m_input.size() || m_input.at(m_position) != QLatin1Char(',')) {
                *diagnostic = QStringLiteral("Expected ',' or '}' in JSON object.");
                return false;
            }
            ++m_position;
            skipWhitespace();
        }

        *diagnostic = QStringLiteral("Unterminated JSON object.");
        return false;
    }

    bool scanArray(QString *diagnostic)
    {
        ++m_position;
        skipWhitespace();
        if (m_position < m_input.size() && m_input.at(m_position) == QLatin1Char(']')) {
            ++m_position;
            return true;
        }

        while (m_position < m_input.size()) {
            if (!scanValue(diagnostic))
                return false;
            skipWhitespace();
            if (m_position < m_input.size() && m_input.at(m_position) == QLatin1Char(']')) {
                ++m_position;
                return true;
            }
            if (m_position >= m_input.size() || m_input.at(m_position) != QLatin1Char(',')) {
                *diagnostic = QStringLiteral("Expected ',' or ']' in JSON array.");
                return false;
            }
            ++m_position;
            skipWhitespace();
        }

        *diagnostic = QStringLiteral("Unterminated JSON array.");
        return false;
    }

    bool scanValue(QString *diagnostic)
    {
        skipWhitespace();
        if (m_position >= m_input.size()) {
            *diagnostic = QStringLiteral("Expected a JSON value.");
            return false;
        }

        const QChar next = m_input.at(m_position);
        if (next == QLatin1Char('{'))
            return scanObject(diagnostic);
        if (next == QLatin1Char('['))
            return scanArray(diagnostic);
        if (next == QLatin1Char('"')) {
            QString ignored;
            return scanString(&ignored, diagnostic);
        }

        const qsizetype start = m_position;
        while (m_position < m_input.size()) {
            const QChar character = m_input.at(m_position);
            if (character == QLatin1Char(',') || character == QLatin1Char('}')
                || character == QLatin1Char(']') || character == QLatin1Char(' ')
                || character == QLatin1Char('\t') || character == QLatin1Char('\r')
                || character == QLatin1Char('\n')) {
                break;
            }
            ++m_position;
        }
        if (m_position == start) {
            *diagnostic = QStringLiteral("Invalid JSON value.");
            return false;
        }
        return true;
    }

    const QString &m_input;
    qsizetype m_position = 0;
};

bool pathContainsSymlink(const QString &path)
{
    const QString absolute = QDir::cleanPath(QFileInfo(path).absoluteFilePath());
    const QStringList parts = absolute.split(QLatin1Char('/'), Qt::SkipEmptyParts);
    QString current = QDir::rootPath();
    for (const QString &part : parts) {
        current = QDir(current).filePath(part);
        const QFileInfo information(current);
        if (information.isSymLink())
            return true;
    }
    return false;
}

QString redactedPath(const QString &path)
{
    Q_UNUSED(path);
    return QStringLiteral("the N0metry configuration file");
}

bool isIntegerValue(const QJsonValue &value, int minimum, int maximum)
{
    if (!value.isDouble())
        return false;
    const double number = value.toDouble();
    return std::isfinite(number) && std::floor(number) == number
        && number >= minimum && number <= maximum
        && std::fmod(number - minimum, 5.0) == 0.0;
}

} // namespace

GlobalConfigurationCoordinator::GlobalConfigurationCoordinator(
    const QString &configurationDirectory,
    QObject *parent
)
    : QObject(parent)
{
    if (!configurationDirectory.isEmpty()) {
        m_configurationDirectory = QDir::cleanPath(
            QFileInfo(configurationDirectory).absoluteFilePath()
        );
    } else {
        const QString dataRoot = QStandardPaths::writableLocation(
            QStandardPaths::GenericDataLocation
        );
        m_configurationDirectory = dataRoot.isEmpty()
            ? QString()
            : QDir(dataRoot).filePath(QStringLiteral("n0metry"));
    }

    m_snapshot = globalDefaults().toVariantMap();
    m_watcher = new QFileSystemWatcher(this);
    m_reloadTimer = new QTimer(this);
    m_reloadTimer->setSingleShot(true);
    m_reloadTimer->setInterval(75);

    connect(m_watcher, &QFileSystemWatcher::directoryChanged,
            this, &GlobalConfigurationCoordinator::scheduleReload);
    connect(m_reloadTimer, &QTimer::timeout,
            this, [this] { reloadFromDisk(); });
}

QString GlobalConfigurationCoordinator::configurationDirectory() const
{
    return m_configurationDirectory;
}

QString GlobalConfigurationCoordinator::globalFilePath() const
{
    return QDir(m_configurationDirectory).filePath(QStringLiteral("global.json"));
}

QVariantMap GlobalConfigurationCoordinator::snapshot() const
{
    return m_snapshot;
}

qulonglong GlobalConfigurationCoordinator::revision() const
{
    return m_revision;
}

QString GlobalConfigurationCoordinator::lastDiagnostic() const
{
    return m_lastDiagnostic;
}

bool GlobalConfigurationCoordinator::ensureConfigurationDirectory(QString *diagnostic)
{
    if (m_configurationDirectory.isEmpty()) {
        *diagnostic = QStringLiteral("N0metry has no writable user data directory.");
        return false;
    }
    if (pathContainsSymlink(m_configurationDirectory)) {
        *diagnostic = QStringLiteral("The N0metry configuration directory contains a symbolic link.");
        return false;
    }

    if (!QDir().mkpath(m_configurationDirectory)) {
        *diagnostic = QStringLiteral("Could not create the N0metry configuration directory.");
        return false;
    }

    const QFileInfo directoryInfo(m_configurationDirectory);
    if (!directoryInfo.isDir() || directoryInfo.isSymLink()
        || directoryInfo.ownerId() != static_cast<uint>(::getuid())) {
        *diagnostic = QStringLiteral("The N0metry configuration directory is not owned by the current user.");
        return false;
    }

    const QFileDevice::Permissions ownerOnlyDirectory =
        QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner;
    if (!QFile::setPermissions(m_configurationDirectory, ownerOnlyDirectory)) {
        *diagnostic = QStringLiteral("Could not restrict the N0metry configuration directory permissions.");
        return false;
    }

    const QFileDevice::Permissions unsafePermissions =
        QFileDevice::ReadGroup | QFileDevice::WriteGroup | QFileDevice::ExeGroup
        | QFileDevice::ReadOther | QFileDevice::WriteOther | QFileDevice::ExeOther;
    if (QFile::permissions(m_configurationDirectory) & unsafePermissions) {
        *diagnostic = QStringLiteral("The N0metry configuration directory is not owner-only.");
        return false;
    }
    return true;
}

bool GlobalConfigurationCoordinator::initialize(QString *diagnostic)
{
    if (m_initialized) {
        if (diagnostic)
            *diagnostic = m_lastDiagnostic;
        return m_lastDiagnostic.isEmpty();
    }

    QString localDiagnostic;
    if (!ensureConfigurationDirectory(&localDiagnostic)) {
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    QJsonObject overrides;
    if (!readOverrides(&overrides, &localDiagnostic)) {
        m_initialized = true;
        ensureDirectoryWatch();
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    m_overrides = overrides;
    m_initialized = true;
    publish(m_overrides);
    ensureDirectoryWatch();
    setDiagnostic({});
    if (diagnostic)
        diagnostic->clear();
    return true;
}

bool GlobalConfigurationCoordinator::reloadFromDisk(QString *diagnostic)
{
    if (!m_initialized && !initialize(diagnostic))
        return false;

    QString localDiagnostic;
    QJsonObject overrides;
    if (!readOverrides(&overrides, &localDiagnostic)) {
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        ensureDirectoryWatch();
        return false;
    }

    m_overrides = overrides;
    publish(m_overrides);
    ensureDirectoryWatch();
    setDiagnostic({});
    if (diagnostic)
        diagnostic->clear();
    return true;
}

bool GlobalConfigurationCoordinator::setOverride(
    const QString &settingId,
    const QJsonValue &value,
    QString *diagnostic
)
{
    if (!m_initialized && !initialize(diagnostic))
        return false;

    QString localDiagnostic;
    if (!validateSetting(settingId, value, &localDiagnostic)) {
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    const QString lockPath = globalFilePath() + QStringLiteral(".lock");
    if (pathContainsSymlink(lockPath)) {
        localDiagnostic = QStringLiteral("The N0metry configuration lock path is unsafe.");
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    QLockFile lock(lockPath);
    lock.setStaleLockTime(30000);
    if (!lock.tryLock(5000)) {
        localDiagnostic = QStringLiteral("Could not acquire the N0metry configuration writer lock.");
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }
    if (!QFile::setPermissions(lockPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner)) {
        lock.unlock();
        localDiagnostic = QStringLiteral("Could not restrict the N0metry configuration lock permissions.");
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    QJsonObject latest;
    if (!readOverrides(&latest, &localDiagnostic)) {
        lock.unlock();
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    QJsonObject candidate = latest;
    candidate.insert(settingId, value);
    if (!validateSettings(candidate, &localDiagnostic)
        || !writeOverrides(candidate, &localDiagnostic)) {
        lock.unlock();
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    lock.unlock();
    m_overrides = candidate;
    publish(m_overrides);
    setDiagnostic({});
    if (diagnostic)
        diagnostic->clear();
    ensureDirectoryWatch();
    return true;
}

bool GlobalConfigurationCoordinator::resetOverride(
    const QString &settingId,
    QString *diagnostic
)
{
    if (!m_initialized && !initialize(diagnostic))
        return false;

    if (!globalDefaults().contains(settingId)) {
        const QString message = QStringLiteral("Unknown N0metry global setting '%1'.").arg(settingId);
        setDiagnostic(message);
        if (diagnostic)
            *diagnostic = message;
        return false;
    }

    QString localDiagnostic;
    const QString lockPath = globalFilePath() + QStringLiteral(".lock");
    if (pathContainsSymlink(lockPath)) {
        localDiagnostic = QStringLiteral("The N0metry configuration lock path is unsafe.");
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    QLockFile lock(lockPath);
    lock.setStaleLockTime(30000);
    if (!lock.tryLock(5000)) {
        localDiagnostic = QStringLiteral("Could not acquire the N0metry configuration writer lock.");
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }
    if (!QFile::setPermissions(lockPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner)) {
        lock.unlock();
        localDiagnostic = QStringLiteral("Could not restrict the N0metry configuration lock permissions.");
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    QJsonObject latest;
    if (!readOverrides(&latest, &localDiagnostic)) {
        lock.unlock();
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    latest.remove(settingId);
    if (!writeOverrides(latest, &localDiagnostic)) {
        lock.unlock();
        setDiagnostic(localDiagnostic);
        if (diagnostic)
            *diagnostic = localDiagnostic;
        return false;
    }

    lock.unlock();
    m_overrides = latest;
    publish(m_overrides);
    setDiagnostic({});
    if (diagnostic)
        diagnostic->clear();
    ensureDirectoryWatch();
    return true;
}

EngineGlobalSettingsAdapter *GlobalConfigurationCoordinator::attachEngine(
    QQmlEngine *engine,
    const QString &contextPropertyName,
    QString *diagnostic
)
{
    if (!engine || QThread::currentThread() != engine->thread()) {
        const QString message = QStringLiteral("An engine adapter must be created on its owning QQmlEngine thread.");
        if (diagnostic)
            *diagnostic = message;
        return nullptr;
    }
    if (!m_initialized && !initialize(diagnostic))
        return nullptr;

    auto *adapter = new EngineGlobalSettingsAdapter(m_snapshot, m_revision, engine);
    connect(this, &GlobalConfigurationCoordinator::snapshotChanged,
            adapter, [adapter](const QVariantMap &snapshot, qulonglong revision) {
                adapter->applySnapshot(snapshot, revision);
            }, Qt::QueuedConnection);
    engine->rootContext()->setContextProperty(contextPropertyName, adapter);
    if (diagnostic)
        diagnostic->clear();
    return adapter;
}

bool GlobalConfigurationCoordinator::readOverrides(
    QJsonObject *overrides,
    QString *diagnostic
) const
{
    if (m_configurationDirectory.isEmpty() || pathContainsSymlink(m_configurationDirectory)) {
        *diagnostic = QStringLiteral("The N0metry configuration directory is unavailable or contains a symbolic link.");
        return false;
    }

    const QString filePath = globalFilePath();
    const QFileInfo fileInfo(filePath);
    if (fileInfo.isSymLink()) {
        *diagnostic = QStringLiteral("The N0metry configuration file must not be a symbolic link.");
        return false;
    }
    if (!fileInfo.exists()) {
        *overrides = {};
        diagnostic->clear();
        return true;
    }
    if (!fileInfo.isFile() || fileInfo.ownerId() != static_cast<uint>(::getuid())) {
        *diagnostic = QStringLiteral("The N0metry configuration file is not a regular file owned by the current user.");
        return false;
    }
    constexpr qint64 maximumConfigurationBytes = 1024 * 1024;
    if (fileInfo.size() < 0 || fileInfo.size() > maximumConfigurationBytes) {
        *diagnostic = QStringLiteral("The N0metry configuration file exceeds the 1 MiB safety limit.");
        return false;
    }
    const QFileDevice::Permissions unsafePermissions =
        QFileDevice::ReadGroup | QFileDevice::WriteGroup | QFileDevice::ExeGroup
        | QFileDevice::ReadOther | QFileDevice::WriteOther | QFileDevice::ExeOther;
    if (fileInfo.permissions() & unsafePermissions) {
        *diagnostic = QStringLiteral("The N0metry configuration file must use owner-only permissions.");
        return false;
    }

    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly)) {
        *diagnostic = QStringLiteral("Could not read %1.").arg(redactedPath(filePath));
        return false;
    }
    const QByteArray bytes = file.readAll();
    QStringDecoder decoder(QStringDecoder::Utf8);
    const QString json = decoder.decode(bytes);
    if (decoder.hasError()) {
        *diagnostic = QStringLiteral("The N0metry configuration document is not valid UTF-8.");
        return false;
    }

    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(bytes, &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
        *diagnostic = QStringLiteral("The N0metry configuration document is invalid JSON: %1.")
                          .arg(parseError.errorString());
        return false;
    }

    // Parse syntax before the duplicate-key pass so malformed documents report
    // the JSON parser's diagnostic instead of a secondary scanner error.
    QString duplicateDiagnostic;
    DuplicateKeyScanner scanner(json);
    if (!scanner.scan(&duplicateDiagnostic)) {
        *diagnostic = duplicateDiagnostic;
        return false;
    }

    const QJsonObject root = document.object();
    if (root.size() != 2 || !root.contains(QStringLiteral("schemaVersion"))
        || !root.contains(QStringLiteral("settings"))
        || !root.value(QStringLiteral("schemaVersion")).isDouble()
        || root.value(QStringLiteral("schemaVersion")).toDouble() != 1
        || !root.value(QStringLiteral("settings")).isObject()) {
        *diagnostic = QStringLiteral("The N0metry global configuration root must contain schemaVersion 1 and a settings object only.");
        return false;
    }

    const QJsonObject settings = root.value(QStringLiteral("settings")).toObject();
    if (!validateSettings(settings, diagnostic))
        return false;

    *overrides = settings;
    diagnostic->clear();
    return true;
}

bool GlobalConfigurationCoordinator::writeOverrides(
    const QJsonObject &overrides,
    QString *diagnostic
) const
{
    if (!validateSettings(overrides, diagnostic))
        return false;
    if (m_configurationDirectory.isEmpty() || pathContainsSymlink(m_configurationDirectory)) {
        *diagnostic = QStringLiteral("The N0metry configuration directory is unavailable or contains a symbolic link.");
        return false;
    }

    QJsonObject document{
        {QStringLiteral("schemaVersion"), 1},
        {QStringLiteral("settings"), overrides}
    };

    QSaveFile file(globalFilePath());
    file.setDirectWriteFallback(false);
    file.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (!file.open(QIODevice::WriteOnly)) {
        *diagnostic = QStringLiteral("Could not prepare an atomic N0metry configuration update.");
        return false;
    }

    const QByteArray bytes = QJsonDocument(document).toJson(QJsonDocument::Indented);
    if (file.write(bytes) != bytes.size() || !file.commit()) {
        *diagnostic = QStringLiteral("Could not commit the atomic N0metry configuration update.");
        return false;
    }

    if (!QFile::setPermissions(globalFilePath(),
                               QFileDevice::ReadOwner | QFileDevice::WriteOwner)) {
        *diagnostic = QStringLiteral("The N0metry configuration file was committed but its permissions could not be restricted.");
        return false;
    }
    diagnostic->clear();
    return true;
}

bool GlobalConfigurationCoordinator::validateSettings(
    const QJsonObject &settings,
    QString *diagnostic
) const
{
    for (auto iterator = settings.constBegin(); iterator != settings.constEnd(); ++iterator) {
        if (!validateSetting(iterator.key(), iterator.value(), diagnostic))
            return false;
    }
    diagnostic->clear();
    return true;
}

bool GlobalConfigurationCoordinator::validateSetting(
    const QString &settingId,
    const QJsonValue &value,
    QString *diagnostic
) const
{
    const auto invalid = [diagnostic, &settingId](const QString &constraint) {
        *diagnostic = QStringLiteral("Invalid global setting '%1': %2").arg(settingId, constraint);
        return false;
    };

    if (settingId == QStringLiteral("appearance.mode")) {
        return value.isString()
            && (value.toString() == QStringLiteral("light")
                || value.toString() == QStringLiteral("dark"))
            ? true : invalid(QStringLiteral("expected 'light' or 'dark'."));
    }
    if (settingId == QStringLiteral("density.mode")) {
        const QString mode = value.toString();
        return value.isString()
            && (mode == QStringLiteral("compact") || mode == QStringLiteral("comfortable")
                || mode == QStringLiteral("spacious"))
            ? true : invalid(QStringLiteral("expected compact, comfortable or spacious."));
    }
    if (settingId == QStringLiteral("ui.scale")) {
        return isIntegerValue(value, 75, 200)
            ? true : invalid(QStringLiteral("expected an integer percentage from 75 to 200 in 5-point steps."));
    }
    if (settingId == QStringLiteral("text.scale")) {
        return isIntegerValue(value, 100, 200)
            ? true : invalid(QStringLiteral("expected an integer percentage from 100 to 200 in 5-point steps."));
    }
    if (settingId == QStringLiteral("color.seed")) {
        static const QRegularExpression pattern(QStringLiteral("^#[0-9A-Fa-f]{6}$"));
        const QColor color(value.toString());
        return value.isString() && pattern.match(value.toString()).hasMatch()
                && color.isValid() && color.saturation() == 255
            ? true : invalid(QStringLiteral("expected a fully saturated sRGB #RRGGBB color."));
    }

    double maximum = 0;
    if (settingId == QStringLiteral("color.chroma")
        || settingId == QStringLiteral("color.contrast")) {
        maximum = 100;
    } else if (settingId == QStringLiteral("color.neon")) {
        maximum = 300;
    } else {
        return invalid(QStringLiteral("the setting ID is not part of the N0metry global schema."));
    }

    if (!value.isDouble() || !std::isfinite(value.toDouble())
        || value.toDouble() < 0 || value.toDouble() > maximum) {
        return invalid(QStringLiteral("expected a finite number from 0 to %1.").arg(maximum));
    }
    return true;
}

QVariantMap GlobalConfigurationCoordinator::resolveSnapshot(
    const QJsonObject &overrides
) const
{
    QJsonObject effective = globalDefaults();
    for (auto iterator = overrides.constBegin(); iterator != overrides.constEnd(); ++iterator)
        effective.insert(iterator.key(), iterator.value());
    return effective.toVariantMap();
}

void GlobalConfigurationCoordinator::publish(const QJsonObject &overrides)
{
    const QVariantMap candidate = resolveSnapshot(overrides);
    if (candidate == m_snapshot)
        return;

    m_snapshot = candidate;
    ++m_revision;
    emit snapshotChanged(m_snapshot, m_revision);
}

void GlobalConfigurationCoordinator::setDiagnostic(const QString &diagnostic)
{
    if (m_lastDiagnostic == diagnostic)
        return;
    m_lastDiagnostic = diagnostic;
    emit diagnosticChanged(m_lastDiagnostic);
}

void GlobalConfigurationCoordinator::ensureDirectoryWatch()
{
    if (!m_watcher || m_configurationDirectory.isEmpty()
        || pathContainsSymlink(m_configurationDirectory)
        || !QDir(m_configurationDirectory).exists())
        return;
    if (!m_watcher->directories().contains(m_configurationDirectory))
        m_watcher->addPath(m_configurationDirectory);
}

void GlobalConfigurationCoordinator::scheduleReload()
{
    ensureDirectoryWatch();
    if (m_reloadTimer)
        m_reloadTimer->start();
}

} // namespace N0metry::Host
