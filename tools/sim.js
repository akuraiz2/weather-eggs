// Runs tools/sim.lua with the shared rules (same loader as tests/run.js).
const fs = require("fs");
const path = require("path");
const { lua, lauxlib, lualib, to_luastring } = require("fengari");
const root = path.join(__dirname, "..");
const toLua = (src) => src.replace(/^(\s*)([\w.\[\]]+)\s*([+\-*/]|\.\.)=\s*(.+)$/gm, "$1$2 = $2 $3 $4");
const read = (p) => toLua(fs.readFileSync(path.join(root, p), "utf8"));
const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
function exec(code, label) {
  if (lauxlib.luaL_dostring(L, to_luastring(code)) !== lua.LUA_OK) {
    console.log("ERROR in " + label + ": " + lua.lua_tojsstring(L, -1));
    process.exit(1);
  }
}
exec(`script = setmetatable({}, { __index = function()
  return setmetatable({}, { __index = function(_, k) return k end })
end })`, "setup");
for (const f of fs.readdirSync(path.join(root, "src/shared")).filter((n) => n.endsWith(".lua"))) {
  exec(`package.preload["${f.replace(/\.lua$/, "")}"] = function() ${read("src/shared/" + f)}\nend`, f);
}
exec(read("tools/sim.lua"), "sim.lua");
