// Runs outside Studio with plain Lua (fengari).
// 1) Syntax-checks every .lua file in src/ (Luau "+=" is rewritten first).
// 2) Runs the pure-logic tests in tests/*.test.lua.
const fs = require("fs");
const path = require("path");
const { lua, lauxlib, lualib, to_luastring } = require("fengari");

const root = path.join(__dirname, "..");
const toLua = (src) => src.replace(/^(\s*)([\w.\[\]]+)\s*([+\-*/]|\.\.)=\s*(.+)$/gm, "$1$2 = $2 $3 $4");
const read = (p) => toLua(fs.readFileSync(path.join(root, p), "utf8"));

function walk(dir) {
  return fs.readdirSync(path.join(root, dir), { withFileTypes: true }).flatMap((e) =>
    e.isDirectory() ? walk(path.join(dir, e.name)) : e.name.endsWith(".lua") ? [path.join(dir, e.name)] : []
  );
}

let failed = 0;

// 1) Syntax check (compile only, nothing runs).
for (const file of walk("src").filter((f) => !f.includes("Lib"))) { // Lib = third-party code
  const L = lauxlib.luaL_newstate();
  if (lauxlib.luaL_loadstring(L, to_luastring(read(file))) !== lua.LUA_OK) {
    console.log("SYNTAX " + file + ": " + lua.lua_tojsstring(L, -1));
    failed++;
  } else {
    console.log("syntax ok  " + file);
  }
}

// 2) Logic tests. `script.Parent.X` resolves to the module named X.
const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
function exec(code, label) {
  if (lauxlib.luaL_dostring(L, to_luastring(code)) !== lua.LUA_OK) {
    console.log("ERROR in " + label + ": " + lua.lua_tojsstring(L, -1));
    failed++;
    return false;
  }
  return true;
}
exec(`script = setmetatable({}, { __index = function()
  return setmetatable({}, { __index = function(_, k) return k end })
end })`, "setup");
for (const f of fs.readdirSync(path.join(root, "src/shared"))) {
  if (!f.endsWith(".lua")) continue;
  const name = f.replace(/\.lua$/, "");
  exec(`package.preload["${name}"] = function() ${read("src/shared/" + f)}\nend`, name);
}
for (const f of fs.readdirSync(__dirname).filter((n) => n.endsWith(".test.lua"))) {
  exec(read("tests/" + f), f);
}

if (failed > 0) {
  console.log(failed + " problem(s)");
  process.exit(1);
}
console.log("all passed");
