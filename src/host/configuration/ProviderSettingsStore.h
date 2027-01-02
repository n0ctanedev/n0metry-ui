#pragma once

#include <QJsonObject>
#include <QString>

namespace N0metry::Host {

class ProviderSettingsStore final
{
public:
    explicit ProviderSettingsStore(const QString &configurationDirectory = QString());

    QString settingsFilePath(const QString &packageId, const QString &category) const;

    bool loadOverrides(
        const QString &packageId,
        const QString &category,
        int schemaVersion,
        QJsonObject *overrides,
        QString *diagnostic
    ) const;

private:
    QString m_configurationDirectory;
};

} // namespace N0metry::Host
