const assert = require("node:assert/strict")
const fs = require("node:fs")
const vm = require("node:vm")

const source = fs.readFileSync("quickshell/rice-desktop/BarLayout.js", "utf8").replace(/^\.pragma library\s*/, "")
const layout = {}
vm.createContext(layout)
vm.runInContext(source, layout)

const defaults = layout.defaults()
assert.deepEqual(JSON.parse(JSON.stringify(defaults.left)), ["launcher", "workspaces", "title"])
assert.equal(layout.contains(defaults, "island"), true)
assert.equal(layout.contains(defaults, "missing"), false)
assert.deepEqual(JSON.parse(JSON.stringify(layout.noClock(["clock", "music"]))), ["island", "music"])
assert.deepEqual(JSON.parse(JSON.stringify(layout.withIsland(["a", "b", "c"]))), ["a", "island", "b", "c"])
assert.deepEqual(JSON.parse(JSON.stringify(layout.withIsland(["a", "b"]))), ["a", "island", "b"])

const sourceLayout = { left: ["clock", "clock"], center: ["music"], right: [] }
const removed = layout.remove(sourceLayout, "clock")
assert.deepEqual(JSON.parse(JSON.stringify(removed)), { left: [], center: ["music"], right: [] })
assert.deepEqual(sourceLayout.left, ["clock", "clock"])
assert.deepEqual(JSON.parse(JSON.stringify(layout.add(removed, "right", "clock"))), { left: [], center: ["music"], right: ["clock"] })
assert.deepEqual(JSON.parse(JSON.stringify(layout.add(removed, "right", "music"))), { left: [], center: ["music"], right: [] })
assert.deepEqual(JSON.parse(JSON.stringify(layout.normalize({ left: "bad", center: ["tray"] }))), { left: [], center: ["tray"], right: [] })

console.log("ok - shared bar layout helpers")
