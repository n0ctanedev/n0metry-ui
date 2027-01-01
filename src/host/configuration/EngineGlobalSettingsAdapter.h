#pragma once

#include <QObject>
#include <QVariantMap>

class QQmlEngine;

namespace N0metry::Host {

class GlobalConfigurationCoordinator;

class EngineGlobalSettingsAdapter final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap snapshot READ snapshot NOTIFY snapshotChanged)
    Q_PROPERTY(qulonglong revision READ revision NOTIFY revisionChanged)

public:
    QVariantMap snapshot() const;
    qulonglong revision() const;

signals:
    void snapshotChanged();
    void revisionChanged();

private:
    friend class GlobalConfigurationCoordinator;

    explicit EngineGlobalSettingsAdapter(
        const QVariantMap &snapshot,
        qulonglong revision,
        QObject *parent = nullptr
    );

    void applySnapshot(const QVariantMap &snapshot, qulonglong revision);

    QVariantMap m_snapshot;
    qulonglong m_revision = 0;
};

} // namespace N0metry::Host
