#include "ProviderSettingsStore.h"

#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonParseError>
#include <QRegularExpression>
#include <QSet>
#include <QStandardPaths>
#include <QStringList>
#include <QStringDecoder>

#include <unistd.h>

namespace N0metry::Host {
namespace {

const QStringList categories{
    QStringLiteral("Geometry"),
    QStringLiteral("Material"),
    QStringLiteral("Color"),
    QStringLiteral("Effects"),
    QStringLiteral("Typography"),
    QStringLiteral("Iconography"),
    QStringLiteral("Motion"),
    QStringLiteral("SFX")
};

bool pathContainsSymlink(const QString &path)
{
    const QString absolute = QDir::cleanPath(QFileInfo(path).absoluteFilePath());
    const QStringList parts = absolute.split(QLatin1Char('/'), Qt::SkipEmptyParts);
    QString current = QDir::rootPath();
    for (const QString &part : parts) {
        current = QDir(current).filePath(part);
        if (QFileInfo(current).isSymLink())
            return true;
    }
    return false;
}

bool restrictDirectory(QString const &path, QString *diagnostic)
{
    const QFileInfo info(path);
    if (!info.exists() || info.isSymLink() || !info.isDir()
        || info.ownerId() != static_cast<uint>(::getuid())) {
        *diagnostic = QStringLiteral("The provider settings directory is missing, unsafe, or not owned by the current user.");
        return false;
    }

    if (!QFile::setPermissions(path,
            QFileDevice::ReadOwner | QFileDevice::WriteOwner | QFileDevice::ExeOwner)) {
        *diagnostic = QStringLiteral("Could not restrict the provider settings directory permissions.");
        return false;
    }

    const QFileDevice::Permissions unsafe =
        QFileDevice::ReadGroup | QFileDevice::WriteGroup | QFileDevice::ExeGroup
        | QFileDevice::ReadOther | QFileDevice::WriteOther | QFileDevice::ExeOther;
    if (QFile::permissions(path) & unsafe) {
        *diagnostic = QStringLiteral("The provider settings directory is not owner-only.");
        return false;
    }
    return true;
}

class DuplicateKeyScanner final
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
                if (m_input.at(m_position) == QLatin1Char('u'))
                    m_position += 5;
                else
                    ++m_position;
            } else {
                ++m_position;
            }
        }
        if (!closed) {
            *diagnostic = QStringLiteral("Unterminated JSON string.");
            return false;
        }

        const QByteArray token = m_input.mid(start, m_position - start).toUtf8();
        QJsonParseError error;
        const QJsonDocument document = QJsonDocument::fromJson(
            QByteArray("[") + token + QByteArray("]"), &error
        );
        if (error.error != QJsonParseError::NoError || !document.isArray()
            || document.array().size() != 1 || !document.array().at(0).isString()) {
            *diagnostic = QStringLiteral("Invalid JSON string token.");
            return false;
        }
        *decoded = document.array().at(0).toString();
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

} // namespace

ProviderSettingsStore::ProviderSettingsStore(const QString &configurationDirectory)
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
}

QString ProviderSettingsStore::settingsFilePath(
    const QString &packageId,
    const QString &category
) const
{
    static const QRegularExpression packagePattern(
        QStringLiteral("^[A-Za-z][A-Za-z0-9_]*\\.[A-Za-z][A-Za-z0-9_]*$")
    );
    if (!packagePattern.match(packageId).hasMatch() || !categories.contains(category)
        || m_configurationDirectory.isEmpty()) {
        return {};
    }

    return QDir(QDir(m_configurationDirectory).filePath(packageId))
        .filePath(category + QStringLiteral(".json"));
}

bool ProviderSettingsStore::loadOverrides(
    const QString &packageId,
    const QString &category,
    int schemaVersion,
    QJsonObject *overrides,
    QString *diagnostic
) const
{
    if (!overrides || !diagnostic)
        return false;

    *overrides = QJsonObject{};
    diagnostic->clear();

    const QString path = settingsFilePath(packageId, category);
    if (path.isEmpty() || schemaVersion < 1) {
        *diagnostic = QStringLiteral("The provider settings identity or schema version is invalid.");
        return false;
    }

    if (pathContainsSymlink(m_configurationDirectory)) {
        *diagnostic = QStringLiteral("The provider settings directory contains a symbolic link.");
        return false;
    }

    const QFileInfo baseInfo(m_configurationDirectory);
    if (!baseInfo.exists()) {
        return true;
    }
    if (!restrictDirectory(m_configurationDirectory, diagnostic))
        return false;

    const QString packageDirectory = QFileInfo(path).absolutePath();
    if (pathContainsSymlink(packageDirectory)) {
        *diagnostic = QStringLiteral("The provider settings package directory contains a symbolic link.");
        return false;
    }
    const QFileInfo packageInfo(packageDirectory);
    if (!packageInfo.exists())
        return true;
    if (!restrictDirectory(packageDirectory, diagnostic))
        return false;

    const QFileInfo info(path);
    if (info.isSymLink()) {
        *diagnostic = QStringLiteral("The provider settings file is a symbolic link.");
        return false;
    }
    if (!info.exists())
        return true;
    if (!info.isFile() || info.ownerId() != static_cast<uint>(::getuid())) {
        *diagnostic = QStringLiteral("The provider settings file is not a regular file owned by the current user.");
        return false;
    }
    if (info.size() < 0 || info.size() > 1024 * 1024) {
        *diagnostic = QStringLiteral("The provider settings file exceeds the 1 MiB safety limit.");
        return false;
    }
    if (!QFile::setPermissions(path, QFileDevice::ReadOwner | QFileDevice::WriteOwner)) {
        *diagnostic = QStringLiteral("Could not restrict provider settings file permissions.");
        return false;
    }

    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        *diagnostic = QStringLiteral("Could not read provider settings.");
        return false;
    }
    const QByteArray bytes = file.readAll();
    QStringDecoder decoder(QStringDecoder::Utf8);
    const QString json = decoder.decode(bytes);
    if (decoder.hasError()) {
        *diagnostic = QStringLiteral("Provider settings are not valid UTF-8.");
        return false;
    }

    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(bytes, &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
        *diagnostic = QStringLiteral("Provider settings are invalid JSON: %1.")
                          .arg(parseError.errorString());
        return false;
    }

    QString duplicateDiagnostic;
    DuplicateKeyScanner scanner(json);
    if (!scanner.scan(&duplicateDiagnostic)) {
        *diagnostic = QStringLiteral("Provider settings: %1").arg(duplicateDiagnostic);
        return false;
    }

    const QJsonObject root = document.object();
    if (root.size() != 2 || !root.contains(QStringLiteral("schemaVersion"))
        || !root.contains(QStringLiteral("settings"))
        || !root.value(QStringLiteral("schemaVersion")).isDouble()
        || root.value(QStringLiteral("schemaVersion")).toInt(-1) != schemaVersion
        || root.value(QStringLiteral("schemaVersion")).toDouble() != schemaVersion
        || !root.value(QStringLiteral("settings")).isObject()) {
        *diagnostic = QStringLiteral("Provider settings have an unsupported schema version or document shape.");
        return false;
    }

    *overrides = root.value(QStringLiteral("settings")).toObject();
    diagnostic->clear();
    return true;
}

} // namespace N0metry::Host
