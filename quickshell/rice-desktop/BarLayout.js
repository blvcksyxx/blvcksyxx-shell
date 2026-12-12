.pragma library

function defaults() {
    return {
        left: ["launcher", "workspaces", "title"],
        center: ["island"],
        right: ["music", "tray", "volume", "bluetooth", "network", "battery", "notifications", "power"]
    }
}

function normalize(layout) {
    return {
        left: Array.isArray(layout && layout.left) ? layout.left.slice() : [],
        center: Array.isArray(layout && layout.center) ? layout.center.slice() : [],
        right: Array.isArray(layout && layout.right) ? layout.right.slice() : []
    }
}

function noClock(modules) {
    return (modules || []).map(function(module) { return module === "clock" ? "island" : module })
}

function contains(layout, module) {
    const zones = [layout.left || [], layout.center || [], layout.right || []]
    return zones.some(function(zone) { return zone.indexOf(module) >= 0 })
}

function withIsland(modules) {
    const copy = (modules || []).slice()
    copy.splice(Math.floor(copy.length / 2), 0, "island")
    return copy
}

function remove(layout, module) {
    const copy = normalize(layout);
    ["left", "center", "right"].forEach(function(zone) {
        copy[zone] = copy[zone].filter(function(item) { return item !== module })
    })
    return copy
}

function add(layout, zone, module) {
    const copy = normalize(layout)
    if (["left", "center", "right"].indexOf(zone) < 0 || contains(copy, module)) return copy
    copy[zone].push(module)
    return copy
}
