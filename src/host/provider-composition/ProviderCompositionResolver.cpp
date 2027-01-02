#include "ProviderCompositionResolver.h"

#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonParseError>
#include <QRegularExpression>
#include <QSet>
#include <QStringDecoder>

#include <algorithm>
#include <functional>

namespace N0metry::Host {
namespace {

const QStringList canonicalCategories = {
    QStringLiteral("Geometry"),
    QStringLiteral("Material"),
    QStringLiteral("Color"),
    QStringLiteral("Effects"),
    QStringLiteral("Typography"),
    QStringLiteral("Iconography"),
    QStringLiteral("Motion"),
    QStringLiteral("SFX")
};

const QFileDevice::Permissions unsafeWritePermissions =
    QFileDevice::WriteGroup | QFileDevice::WriteOther;

bool hasExactKeys(const QJsonObject &object, const QStringList &keys)
{
    if (object.size() != keys.size())
        return false;
    for (const QString &key : keys) {
        if (!object.contains(key))
            return false;
    }
    return true;
}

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

bool isContainedPath(const QString &root, const QString &path)
{
    const QString canonicalRoot = QFileInfo(root).canonicalFilePath();
    const QString canonicalPath = QFileInfo(path).canonicalFilePath();
    if (canonicalRoot.isEmpty() || canonicalPath.isEmpty())
        return false;
    const QString prefix = canonicalRoot.endsWith(QLatin1Char('/'))
        ? canonicalRoot : canonicalRoot + QLatin1Char('/');
    return canonicalPath.startsWith(prefix);
}

bool validateTrustedEntry(
    const QFileInfo &info,
    qint64 trustedOwnerId,
    const QString &description,
    QString *diagnostic
)
{
    if (!info.exists() || info.isSymLink()) {
        *diagnostic = QStringLiteral("%1 is missing or is a symbolic link.").arg(description);
        return false;
    }
    if (info.ownerId() != static_cast<uint>(trustedOwnerId)) {
        *diagnostic = QStringLiteral("%1 is not owned by the trusted system owner.").arg(description);
        return false;
    }
    if (info.permissions() & unsafeWritePermissions) {
        *diagnostic = QStringLiteral("%1 is writable by an untrusted group or other user.").arg(description);
        return false;
    }
    return true;
}

bool validateTrustedTree(
    const QString &root,
    qint64 trustedOwnerId,
    const QString &description,
    QString *diagnostic
)
{
    const QFileInfo rootInfo(root);
    if (!validateTrustedEntry(rootInfo, trustedOwnerId, description, diagnostic)
        || !rootInfo.isDir()) {
        if (diagnostic->isEmpty())
            *diagnostic = QStringLiteral("%1 is not a directory.").arg(description);
        return false;
    }
    if (pathContainsSymlink(root)) {
        *diagnostic = QStringLiteral("%1 traverses a symbolic link.").arg(description);
        return false;
    }

    QDirIterator iterator(root, QDir::AllEntries | QDir::NoDotAndDotDot
                              | QDir::Hidden | QDir::System,
                          QDirIterator::Subdirectories);
    while (iterator.hasNext()) {
        const QFileInfo entry(iterator.next());
        if (!validateTrustedEntry(entry, trustedOwnerId,
                                  QStringLiteral("%1 entry '%2'").arg(description, entry.fileName()),
                                  diagnostic)) {
            return false;
        }
        if (!isContainedPath(root, entry.absoluteFilePath())) {
            *diagnostic = QStringLiteral("%1 contains an entry outside its trusted root.").arg(description);
            return false;
        }
    }
    return true;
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

bool readStrictJsonObject(
    const QString &path,
    qint64 trustedOwnerId,
    const QString &description,
    QJsonObject *object,
    QString *diagnostic
)
{
    const QFileInfo info(path);
    if (!validateTrustedEntry(info, trustedOwnerId, description, diagnostic)
        || !info.isFile()) {
        if (diagnostic->isEmpty())
            *diagnostic = QStringLiteral("%1 is not a regular file.").arg(description);
        return false;
    }
    constexpr qint64 maxBytes = 1024 * 1024;
    if (info.size() < 0 || info.size() > maxBytes) {
        *diagnostic = QStringLiteral("%1 exceeds the 1 MiB manifest safety limit.").arg(description);
        return false;
    }
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        *diagnostic = QStringLiteral("Could not read %1.").arg(description);
        return false;
    }
    const QByteArray bytes = file.readAll();
    QStringDecoder decoder(QStringDecoder::Utf8);
    const QString json = decoder.decode(bytes);
    if (decoder.hasError()) {
        *diagnostic = QStringLiteral("%1 is not valid UTF-8.").arg(description);
        return false;
    }
    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(bytes, &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject()) {
        *diagnostic = QStringLiteral("%1 is invalid JSON: %2.")
                          .arg(description, parseError.errorString());
        return false;
    }
    QString duplicateDiagnostic;
    DuplicateKeyScanner scanner(json);
    if (!scanner.scan(&duplicateDiagnostic)) {
        *diagnostic = QStringLiteral("%1: %2").arg(description, duplicateDiagnostic);
        return false;
    }
    *object = document.object();
    diagnostic->clear();
    return true;
}

bool validateGroup(
    const QString &providerRoot,
    const QString &packageId,
    qint64 trustedOwnerId,
    QSet<QString> *categories,
    QString *diagnostic
)
{
    static const QRegularExpression packagePattern(
        QStringLiteral("^[A-Za-z][A-Za-z0-9_]*\\.[A-Za-z][A-Za-z0-9_]*$")
    );
    if (!packagePattern.match(packageId).hasMatch()) {
        *diagnostic = QStringLiteral("Provider group identity '%1' is invalid.").arg(packageId);
        return false;
    }
    const QString groupPath = QDir(providerRoot).filePath(packageId);
    if (!isContainedPath(providerRoot, groupPath)
        || !validateTrustedTree(groupPath, trustedOwnerId,
                                QStringLiteral("Provider group '%1'").arg(packageId),
                                diagnostic)) {
        if (diagnostic->isEmpty())
            *diagnostic = QStringLiteral("Provider group '%1' escapes the trusted provider root.").arg(packageId);
        return false;
    }

    QJsonObject manifest;
    if (!readStrictJsonObject(QDir(groupPath).filePath(QStringLiteral("provider-group.json")),
                              trustedOwnerId, QStringLiteral("Provider group manifest"), &manifest, diagnostic))
        return false;
    if (!hasExactKeys(manifest, {QStringLiteral("schemaVersion"), QStringLiteral("categories")})
        || !manifest.value(QStringLiteral("schemaVersion")).isDouble()
        || manifest.value(QStringLiteral("schemaVersion")).toInt() != 1
        || !manifest.value(QStringLiteral("categories")).isArray()) {
        *diagnostic = QStringLiteral("Provider group '%1' has an unsupported manifest schema or shape.").arg(packageId);
        return false;
    }

    QSet<QString> declared;
    const QJsonArray values = manifest.value(QStringLiteral("categories")).toArray();
    for (const QJsonValue &value : values) {
        const QString category = value.toString();
        if (!value.isString() || !canonicalCategories.contains(category) || declared.contains(category)) {
            *diagnostic = QStringLiteral("Provider group '%1' has an unknown or duplicate category.").arg(packageId);
            return false;
        }
        declared.insert(category);
    }
    if (declared.isEmpty()) {
        *diagnostic = QStringLiteral("Provider group '%1' declares no categories.").arg(packageId);
        return false;
    }

    QSet<QString> actual;
    const QFileInfoList entries = QDir(groupPath).entryInfoList(
        QDir::AllEntries | QDir::NoDotAndDotDot | QDir::Hidden | QDir::System,
        QDir::Name
    );
    for (const QFileInfo &entry : entries) {
        if (entry.fileName() == QStringLiteral("provider-group.json") && entry.isFile())
            continue;
        if (!entry.isDir() || entry.isSymLink()) {
            *diagnostic = QStringLiteral("Provider group '%1' contains an unexpected top-level entry '%2'.")
                              .arg(packageId, entry.fileName());
            return false;
        }
        actual.insert(entry.fileName());
    }
    if (actual != declared) {
        *diagnostic = QStringLiteral("Provider group '%1' category manifest does not exactly match installed category directories.")
                          .arg(packageId);
        return false;
    }
    *categories = declared;
    diagnostic->clear();
    return true;
}

bool validateProviderPackage(
    const QString &providerRoot,
    const QString &packageId,
    const QString &category,
    const QJsonObject &skinPin,
    qint64 trustedOwnerId,
    ProviderPackageSelection *selection,
    QString *diagnostic
)
{
    const QString packageDirectory = QDir(QDir(providerRoot).filePath(packageId)).filePath(category);
    if (!isContainedPath(providerRoot, packageDirectory)
        || !validateTrustedTree(packageDirectory, trustedOwnerId,
                                QStringLiteral("Provider package '%1/%2'").arg(packageId, category),
                                diagnostic)) {
        if (diagnostic->isEmpty())
            *diagnostic = QStringLiteral("Provider package '%1/%2' escapes the trusted provider root.")
                              .arg(packageId, category);
        return false;
    }

    const QStringList requiredFiles = {
        QStringLiteral("Provider.qml"),
        QStringLiteral("metadata.json"),
        QStringLiteral("defaults.json")
    };
    for (const QString &name : requiredFiles) {
        const QFileInfo info(QDir(packageDirectory).filePath(name));
        if (!validateTrustedEntry(info, trustedOwnerId,
                                  QStringLiteral("Provider package file '%1/%2/%3'")
                                      .arg(packageId, category, name), diagnostic)
            || !info.isFile()) {
            if (diagnostic->isEmpty())
                *diagnostic = QStringLiteral("Required provider file '%1' is not a regular file.").arg(name);
            return false;
        }
    }

    const QFileInfo publicQml(QDir(packageDirectory).filePath(QStringLiteral("qml")));
    if (publicQml.exists()) {
        const QFileInfo publicQmldir(QDir(publicQml.absoluteFilePath()).filePath(QStringLiteral("qmldir")));
        if (!validateTrustedEntry(publicQml, trustedOwnerId, QStringLiteral("Provider public qml directory"), diagnostic)
            || !publicQml.isDir()
            || !validateTrustedEntry(publicQmldir, trustedOwnerId, QStringLiteral("Provider public qml/qmldir"), diagnostic)
            || !publicQmldir.isFile()) {
            if (diagnostic->isEmpty())
                *diagnostic = QStringLiteral("Provider public qml/ must be a directory with a flat qmldir listing.");
            return false;
        }
    }
    const QFileInfo dataDirectory(QDir(packageDirectory).filePath(QStringLiteral("data.d")));
    if (dataDirectory.exists()
        && (!validateTrustedEntry(dataDirectory, trustedOwnerId, QStringLiteral("Provider data.d directory"), diagnostic)
            || !dataDirectory.isDir())) {
        if (diagnostic->isEmpty())
            *diagnostic = QStringLiteral("Provider data.d/ must be a directory when present.");
        return false;
    }

    QJsonObject metadata;
    if (!readStrictJsonObject(QDir(packageDirectory).filePath(QStringLiteral("metadata.json")),
                              trustedOwnerId, QStringLiteral("Provider category metadata"), &metadata, diagnostic))
        return false;
    if (!hasExactKeys(metadata, {
            QStringLiteral("schemaVersion"), QStringLiteral("packageId"),
            QStringLiteral("category"), QStringLiteral("providerVersion"),
            QStringLiteral("apiMajor"), QStringLiteral("dependencies")
        })
        || metadata.value(QStringLiteral("schemaVersion")).toInt() != 1
        || metadata.value(QStringLiteral("packageId")).toString() != packageId
        || metadata.value(QStringLiteral("category")).toString() != category
        || metadata.value(QStringLiteral("providerVersion")).toString() != skinPin.value(QStringLiteral("providerVersion")).toString()
        || metadata.value(QStringLiteral("apiMajor")).toInt(-1) != skinPin.value(QStringLiteral("apiMajor")).toInt(-2)
        || skinPin.value(QStringLiteral("packageId")).toString() != packageId
        || !QRegularExpression(QStringLiteral("^[0-9]+\\.[0-9]+\\.[0-9]+$"))
                .match(metadata.value(QStringLiteral("providerVersion")).toString()).hasMatch()
        || !metadata.value(QStringLiteral("dependencies")).isArray()) {
        *diagnostic = QStringLiteral("Provider metadata for '%1/%2' does not match its exact skin pin or API contract.")
                          .arg(packageId, category);
        return false;
    }

    QSet<QString> dependencyCategories;
    const QJsonArray dependencies = metadata.value(QStringLiteral("dependencies")).toArray();
    for (const QJsonValue &dependencyValue : dependencies) {
        if (!dependencyValue.isObject()) {
            *diagnostic = QStringLiteral("Provider '%1/%2' has a malformed dependency entry.").arg(packageId, category);
            return false;
        }
        const QJsonObject dependency = dependencyValue.toObject();
        const QString dependencyCategory = dependency.value(QStringLiteral("category")).toString();
        if (!hasExactKeys(dependency, {QStringLiteral("category"), QStringLiteral("apiMajor")})
            || !canonicalCategories.contains(dependencyCategory)
            || dependencyCategory == category
            || dependencyCategories.contains(dependencyCategory)
            || dependency.value(QStringLiteral("apiMajor")).toInt(-1) < 1) {
            *diagnostic = QStringLiteral("Provider '%1/%2' has an invalid or duplicate dependency.").arg(packageId, category);
            return false;
        }
        dependencyCategories.insert(dependencyCategory);
    }

    QJsonObject defaults;
    if (!readStrictJsonObject(QDir(packageDirectory).filePath(QStringLiteral("defaults.json")),
                              trustedOwnerId, QStringLiteral("Provider installed defaults"), &defaults, diagnostic))
        return false;

    selection->category = category;
    selection->packageId = packageId;
    selection->providerVersion = metadata.value(QStringLiteral("providerVersion")).toString();
    selection->packageDirectory = QFileInfo(packageDirectory).canonicalFilePath();
    selection->apiMajor = metadata.value(QStringLiteral("apiMajor")).toInt();
    selection->metadata = metadata;
    selection->defaults = defaults;
    diagnostic->clear();
    return true;
}

} // namespace

ProviderCompositionResolver::ProviderCompositionResolver(qint64 trustedOwnerId)
    : m_trustedOwnerId(trustedOwnerId)
{
}

bool ProviderCompositionResolver::resolve(
    const QString &providerRoot,
    const QString &skinRoot,
    const QString &skinId,
    ProviderCompositionSelection *selection,
    QString *diagnostic
) const
{
    if (!selection || !diagnostic) {
        return false;
    }
    selection->providers.clear();
    selection->skinId.clear();
    selection->skinDirectory.clear();
    diagnostic->clear();

    // Do not expose a partial provider set while validating a candidate skin.
    ProviderCompositionSelection candidate;

    if (!validateTrustedTree(providerRoot, m_trustedOwnerId,
                             QStringLiteral("Trusted provider root"), diagnostic)
        || !validateTrustedTree(skinRoot, m_trustedOwnerId,
                                QStringLiteral("Trusted skin root"), diagnostic)) {
        return false;
    }
    static const QRegularExpression skinPattern(
        QStringLiteral("^[A-Za-z][A-Za-z0-9_]*\\.[A-Za-z][A-Za-z0-9_]*$")
    );
    if (!skinPattern.match(skinId).hasMatch()) {
        *diagnostic = QStringLiteral("Skin identity '%1' is invalid.").arg(skinId);
        return false;
    }

    const QString skinDirectory = QDir(skinRoot).filePath(skinId);
    if (!isContainedPath(skinRoot, skinDirectory)
        || !validateTrustedTree(skinDirectory, m_trustedOwnerId,
                                QStringLiteral("Skin pack '%1'").arg(skinId), diagnostic)) {
        if (diagnostic->isEmpty())
            *diagnostic = QStringLiteral("Skin pack '%1' escapes the trusted skin root.").arg(skinId);
        return false;
    }

    QJsonObject skin;
    if (!readStrictJsonObject(QDir(skinDirectory).filePath(QStringLiteral("skin.json")),
                              m_trustedOwnerId, QStringLiteral("Skin manifest"), &skin, diagnostic))
        return false;
    if (!hasExactKeys(skin, {QStringLiteral("schemaVersion"), QStringLiteral("providers")})
        || skin.value(QStringLiteral("schemaVersion")).toInt() != 1
        || !skin.value(QStringLiteral("providers")).isObject()) {
        *diagnostic = QStringLiteral("Skin pack '%1' has an unsupported manifest schema or shape.").arg(skinId);
        return false;
    }

    const QJsonObject pins = skin.value(QStringLiteral("providers")).toObject();
    if (!hasExactKeys(pins, canonicalCategories)) {
        *diagnostic = QStringLiteral("Skin pack '%1' must pin exactly the eight canonical provider categories.").arg(skinId);
        return false;
    }

    QHash<QString, QSet<QString>> groupCategories;
    for (const QString &category : canonicalCategories) {
        const QJsonObject pin = pins.value(category).toObject();
        if (!hasExactKeys(pin, {
                QStringLiteral("packageId"),
                QStringLiteral("providerVersion"),
                QStringLiteral("apiMajor")
            })) {
            *diagnostic = QStringLiteral("Skin pack '%1' has an invalid pin for '%2'.").arg(skinId, category);
            return false;
        }
        const QString packageId = pin.value(QStringLiteral("packageId")).toString();
        if (!groupCategories.contains(packageId)) {
            QSet<QString> categories;
            if (!validateGroup(providerRoot, packageId, m_trustedOwnerId, &categories, diagnostic))
                return false;
            groupCategories.insert(packageId, categories);
        }
        if (!groupCategories.value(packageId).contains(category)) {
            *diagnostic = QStringLiteral("Selected provider group '%1' does not contain category '%2'.")
                              .arg(packageId, category);
            return false;
        }

        ProviderPackageSelection package;
        if (!validateProviderPackage(providerRoot, packageId, category, pin,
                                     m_trustedOwnerId, &package, diagnostic))
            return false;
        candidate.providers.insert(category, package);
    }

    QHash<QString, int> visitState;
    std::function<bool(const QString &)> visit = [&](const QString &category) {
        const int state = visitState.value(category, 0);
        if (state == 1) {
            *diagnostic = QStringLiteral("The selected provider composition contains a dependency cycle at '%1'.")
                              .arg(category);
            return false;
        }
        if (state == 2)
            return true;
        visitState.insert(category, 1);
        const auto package = candidate.providers.constFind(category);
        if (package == candidate.providers.cend()) {
            *diagnostic = QStringLiteral("The selected provider composition is missing dependency '%1'.").arg(category);
            return false;
        }
        const QJsonArray dependencies = package->metadata.value(QStringLiteral("dependencies")).toArray();
        for (const QJsonValue &dependencyValue : dependencies) {
            const QJsonObject dependency = dependencyValue.toObject();
            const QString dependencyCategory = dependency.value(QStringLiteral("category")).toString();
            const auto selectedDependency = selection->providers.constFind(dependencyCategory);
            if (selectedDependency == selection->providers.cend()
                || selectedDependency->apiMajor != dependency.value(QStringLiteral("apiMajor")).toInt()) {
                *diagnostic = QStringLiteral("Provider '%1' requires missing or incompatible '%2' API.")
                                  .arg(category, dependencyCategory);
                return false;
            }
            if (!visit(dependencyCategory))
                return false;
        }
        visitState.insert(category, 2);
        return true;
    };

    for (const QString &category : canonicalCategories) {
        if (!visit(category))
            return false;
    }

    candidate.skinId = skinId;
    candidate.skinDirectory = QFileInfo(skinDirectory).canonicalFilePath();
    *selection = candidate;
    diagnostic->clear();
    return true;
}

} // namespace N0metry::Host
