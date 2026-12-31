
pragma Singleton

import QtQml

QtObject {
    id: root

    property var pendingContexts: []

    function set(group, context) {
        if (!group)
            return
        const next = pendingContexts.slice()
        let found = false
        for (let i = 0; i < next.length; ++i) {
            if (next[i].group === group) {
                next[i] = { group: group, context: Object.assign({}, context || ({})) }
                found = true
                break
            }
        }
        if (!found)
            next.push({ group: group, context: Object.assign({}, context || ({})) })
        pendingContexts = next
    }

    function take(group) {
        if (!group)
            return null
        const next = pendingContexts.slice()
        for (let i = 0; i < next.length; ++i) {
            if (next[i].group === group) {
                const context = next[i].context
                next.splice(i, 1)
                pendingContexts = next
                return context
            }
        }
        return null
    }

    function clear(group) {
        if (!group)
            return
        pendingContexts = pendingContexts.filter(function (entry) {
            return entry.group !== group
        })
    }
}
