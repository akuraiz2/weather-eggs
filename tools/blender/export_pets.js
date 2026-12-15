// Dumps pet box lists (src/shared/PetShapes.lua) to JSON for Blender,
// with every colour key turned into real RGB (same palette as Models.pet).
// The game's box data stays the one source of truth.
//
//   node tools/blender/export_pets.js Rain Rain#2 Rain#3   -> build/pets/*.json
//   node tools/blender/export_pets.js --all
const fs = require("fs");
const path = require("path");
const { lua, lauxlib, lualib, to_luastring } = require("fengari");

const root = path.join(__dirname, "..", "..");
const toLua = (src) => src.replace(/^(\s*)([\w.\[\]]+)\s*([+\-*/]|\.\.)=\s*(.+)$/gm, "$1$2 = $2 $3 $4");
const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
function exec(code, label) {
  if (lauxlib.luaL_dostring(L, to_luastring(code)) !== lua.LUA_OK) {
    throw new Error(label + ": " + lua.lua_tojsstring(L, -1));
  }
}
exec(`script = setmetatable({}, { __index = function()
  return setmetatable({}, { __index = function(_, k) return k end })
end })`, "setup");
for (const f of fs.readdirSync(path.join(root, "src/shared"))) {
  if (!f.endsWith(".lua")) continue;
  const name = f.replace(/\.lua$/, "");
  const src = toLua(fs.readFileSync(path.join(root, "src/shared", f), "utf8"));
  exec(`package.preload["${name}"] = function() ${src}\nend`, name);
}

// Lua side: build the shape, resolve colours, return JSON text.
exec(`
local PetShapes = require("PetShapes")
local Eggs = require("Eggs")
local Catalog = require("PetCatalog")
local function lerp(a, b, t) return { a[1] + (b[1]-a[1])*t, a[2] + (b[2]-a[2])*t, a[3] + (b[3]-a[3])*t } end
local W, K = {255,255,255}, {0,0,0}
local function palette(name)
  local egg = Eggs.byName(name)
  local main = egg and egg.color or W
  local accent = egg and egg.accent or {20,15,43}
  local dark = lerp(main, K, 0.22)
  if name == "Snow" or name == "Fog" or name == "Hail" then dark = lerp(main, accent, 0.55) end
  return { main = main, accent = accent, light = lerp(main, W, 0.45), dark = dark,
    white = W, ink = {20,15,43}, gold = {255,214,80}, cloud = {240,244,252},
    navy = {62,91,140}, cream = {232,237,245}, plate = {238,242,250}, pink = {244,160,184},
    gem = {124,196,255}, gemlight = {214,240,255}, glow = {110,198,255} }, main
end
local function num(x) return string.format("%.4f", x) end
local function vec(v) return "[" .. num(v[1]) .. "," .. num(v[2]) .. "," .. num(v[3]) .. "]" end
function exportPet(id)
  local name = Catalog.parse(id)
  local pal, main = palette(name)
  local shape = PetShapes.build(id)
  local out = {}
  for _, s in ipairs(shape.parts) do
    local c = type(s.c) == "table" and s.c or pal[s.c] or main
    out[#out+1] = string.format('{"n":"%s","s":%s,"p":%s,"r":%s,"c":%s,"neon":%s}',
      s.n, vec(s.s), vec(s.p), vec(s.r or {0,0,0}), vec(c), tostring(s.neon == true))
  end
  return string.format('{"id":"%s","plan":"%s","ground":%s,"parts":[%s]}',
    id, shape.plan, num(PetShapes.GROUND), table.concat(out, ","))
end
`, "export");

function call(fn, arg) {
  lua.lua_getglobal(L, fn);
  if (arg !== undefined) lua.lua_pushstring(L, to_luastring(arg));
  if (lua.lua_pcall(L, arg !== undefined ? 1 : 0, 1, 0) !== lua.LUA_OK) {
    throw new Error(fn + "(" + arg + "): " + lua.lua_tojsstring(L, -1));
  }
  const s = lua.lua_tojsstring(L, -1);
  lua.lua_pop(L, 1);
  return s;
}

let ids = process.argv.slice(2);
if (ids[0] === "--all") {
  const fams = ["Rain", "Snow", "Fog", "Sun", "Wind", "Thunder", "Hail", "Tornado", "Aurora", "Eclipse", "Cosmic", "Rainbow"];
  ids = fams.flatMap((f) => [f, f + "#2", f + "#3"]);
}
if (ids.length === 0) {
  console.log("usage: node tools/blender/export_pets.js Rain Rain#2 ... | --all");
  process.exit(1);
}
const outDir = path.join(root, "build", "pets");
fs.mkdirSync(outDir, { recursive: true });
for (const id of ids) {
  const json = call("exportPet", id);
  JSON.parse(json); // fail loudly on bad output
  const file = path.join(outDir, id.replace("#", "_") + ".json");
  fs.writeFileSync(file, json);
  console.log("wrote " + path.relative(root, file));
}
