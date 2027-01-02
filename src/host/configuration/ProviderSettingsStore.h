#pragma once

#include <QJsonObject>
#include <QJsonValue>
#include <QString>
#include <QStringList>

#include <functional>

namespace N0metry::Host {

class ProviderSettingsStore final
{
public:
    using OverrideValidator = std::function<bool(const QJsonObject &, QString *)>;

    explicit ProviderSettingsStore(const QString &configurationDirectory = QString());

    QString settingsFilePath(const QString &packageId, const QString &category) const;

    bool loadOverrides(
        const QString &packageId,
        const QString &category,
        int schemaVersion,
        QJsonObject *overrides,
        QString *diagnostic
    ) const;

    bool updateOverride(
        const QString &packageId,
        const QString &category,
        int schemaVersion,
        const QStringList &settingPath,
        const QJsonValue &value,
        bool reset,
        const OverrideValidator &validator,
        QJsonObject *publishedOverrides,
        QString *diagnostic
    ) const;

private:
    QString m_configurationDirectory;
};

} // namespace N0metry::Host
