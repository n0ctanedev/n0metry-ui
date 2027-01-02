import QtQml

// Test-only proof of the M07 candidate-composition transaction. The production
// host creates/validates provider entries from installed package roots;
// this object proves stable publication and last-known-good retention.
QtObject {
    id: root

    property var activeProviders: ({})
    property int generation: 0
    property string state: "uninitialized"
    property string lastError: ""

    signal activationCommitted(int generation)
    signal activationRejected(string reason)

    function rejectCandidate(reason) {
        lastError = reason
        state = Object.keys(activeProviders).length > 0 ? "ready" : "unavailable"
        activationRejected(reason)
        return false
    }

    function activate(candidate) {
        if (candidate === null || typeof candidate !== "object")
            return rejectCandidate("Candidate provider composition must be an object.")

        const supportedCategories = [
            "Geometry", "Material", "Color", "Effects",
            "Typography", "Iconography", "Motion", "SFX"
        ]
        const categories = Object.keys(candidate)
        if (categories.length === 0)
            return rejectCandidate("Candidate provider composition is empty.")

        const nextSnapshot = ({})
        for (let index = 0; index < categories.length; ++index) {
            const category = categories[index]
            if (supportedCategories.indexOf(category) < 0 || candidate[category] === null)
                return rejectCandidate("Candidate contains an unknown or empty provider category.")
            nextSnapshot[category] = candidate[category]
        }

        // Minimal Surface proof: the candidate Material entry must expose a
        // real QML Component factory for the canonical canvas role.
        if (!nextSnapshot.Material
                || !nextSnapshot.Material.surfaceBackgroundCanvas
                || typeof nextSnapshot.Material.surfaceBackgroundCanvas.createObject !== "function") {
            return rejectCandidate("Candidate Material provider lacks surfaceBackgroundCanvas.")
        }

        // Publish one complete snapshot only after all candidate checks pass.
        activeProviders = Object.freeze(nextSnapshot)
        generation += 1
        state = "ready"
        lastError = ""
        activationCommitted(generation)
        return true
    }
}
