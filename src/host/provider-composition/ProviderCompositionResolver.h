#pragma once

#include <QHash>
#include <QJsonObject>
#include <QString>

namespace N0metry::Host {

struct ProviderPackageSelection
{
    QString category;
    QString packageId;
    QString providerVersion;
    QString packageDirectory;
    int apiMajor = 0;
    QJsonObject metadata;
    QJsonObject defaults;
};

struct ProviderCompositionSelection
{
    QString skinId;
    QString skinDirectory;
    QHash<QString, ProviderPackageSelection> providers;
};

class ProviderCompositionResolver final
{
public:
    explicit ProviderCompositionResolver(qint64 trustedOwnerId = 0);

    bool resolve(
        const QString &providerRoot,
        const QString &skinRoot,
        const QString &skinId,
        ProviderCompositionSelection *selection,
        QString *diagnostic
    ) const;

private:
    qint64 m_trustedOwnerId;
};

} // namespace N0metry::Host
