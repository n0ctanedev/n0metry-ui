.pragma library

// Provider-local vector assets. These names are N0ir package assets, not an
// extension point for canonical Surface roles or Component interaction semantics.
var icons = Object.freeze({
    "arrow-left": "M 19 12 L 5 12 M 12 5 L 5 12 L 12 19",
    "arrow-right": "M 5 12 L 19 12 M 12 5 L 19 12 L 12 19",
    "check": "M 4 12 L 10 18 L 20 6",
    "chevron-down": "M 6 9 L 12 15 L 18 9",
    "chevron-left": "M 15 6 L 9 12 L 15 18",
    "chevron-right": "M 9 6 L 15 12 L 9 18",
    "close": "M 6 6 L 18 18 M 18 6 L 6 18",
    "info": "M 12 3 C 7 3 3 7 3 12 C 3 17 7 21 12 21 C 17 21 21 17 21 12 C 21 7 17 3 12 3 M 12 10 L 12 16 M 12 7 L 12 7.1",
    "menu": "M 4 6 L 20 6 M 4 12 L 20 12 M 4 18 L 20 18",
    "minus": "M 5 12 L 19 12",
    "plus": "M 12 5 L 12 19 M 5 12 L 19 12",
    "search": "M 10.5 3.5 C 6.6 3.5 3.5 6.6 3.5 10.5 C 3.5 14.4 6.6 17.5 10.5 17.5 C 14.4 17.5 17.5 14.4 17.5 10.5 C 17.5 6.6 14.4 3.5 10.5 3.5 M 15.5 15.5 L 21 21",
    "warning": "M 12 3 L 22 21 L 2 21 Z M 12 9 L 12 14 M 12 17 L 12 17.1"
})

function pathFor(name) {
    return typeof icons[name] === "string" ? icons[name] : ""
}
