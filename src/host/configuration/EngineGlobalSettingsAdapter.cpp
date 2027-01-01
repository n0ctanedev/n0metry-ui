#include "EngineGlobalSettingsAdapter.h"

namespace N0metry::Host {

EngineGlobalSettingsAdapter::EngineGlobalSettingsAdapter(
    const QVariantMap &snapshot,
    qulonglong revision,
    QObject *parent
)
    : QObject(parent)
    , m_snapshot(snapshot)
    , m_revision(revision)
{
}

QVariantMap EngineGlobalSettingsAdapter::snapshot() const
{
    return m_snapshot;
}

qulonglong EngineGlobalSettingsAdapter::revision() const
{
    return m_revision;
}

void EngineGlobalSettingsAdapter::applySnapshot(
    const QVariantMap &snapshot,
    qulonglong revision
)
{
    if (m_snapshot == snapshot && m_revision == revision)
        return;

    const bool valuesChanged = m_snapshot != snapshot;
    const bool revisionChangedValue = m_revision != revision;
    m_snapshot = snapshot;
    m_revision = revision;

    if (valuesChanged)
        emit snapshotChanged();
    if (revisionChangedValue)
        emit revisionChanged();
}

} // namespace N0metry::Host
