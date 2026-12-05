-- Green Vortex: nested-polygon vortex backgrounds for the green-vortex-revealjs format.
--
--   vortex: square                     (front matter) shape behind the title slide
--   # Section                          section slide on a vortex; shapes cycle per section
--   # Section {vortex="hexagon"}       pick the shape: triangle, square, pentagon, hexagon, octagon
--   # Section {background-color="…"}   any background of your own wins over the vortex
--
-- Each polygon is inscribed in the one before it, its corners a tenth of the way along
-- the outer polygon's edges, so the stack turns and shrinks into a bright spiral.

if not quarto.doc.is_format("revealjs") then
  return {}
end

local DEEP = "#002813"
local RAMP = { { 0x00, 0x28, 0x13 }, { 0x00, 0x5c, 0x31 }, { 0x2f, 0xb2, 0x6a }, { 0x7b, 0xe0, 0x91 }, { 0xdb, 0xfd, 0xce } }
local SIDES = { triangle = 3, square = 4, pentagon = 5, hexagon = 6, octagon = 8 }
local CYCLE = { "square", "triangle", "hexagon", "octagon" }

-- the background is drawn at 16:9 and scaled to cover, so it fills 4:3 and 16:10 too
local W, H = 1600, 900
-- corner cut per layer, and how far the spiral winds in: the innermost polygon is
-- DEPTH of the outermost, so a triangle needs few layers and an octagon many
local CUT, DEPTH = 0.1, 0.05

local function color(t)
  local x = math.max(0, math.min(1, t)) * (#RAMP - 1)
  local i = math.min(#RAMP - 2, math.floor(x))
  local f, a, b = x - i, RAMP[i + 1], RAMP[i + 2]
  return string.format("#%02x%02x%02x",
    math.floor(a[1] + (b[1] - a[1]) * f + 0.5),
    math.floor(a[2] + (b[2] - a[2]) * f + 0.5),
    math.floor(a[3] + (b[3] - a[3]) * f + 0.5))
end

local cache = {}
local function vortex(shape)
  if cache[shape] then return cache[shape] end
  local n = SIDES[shape] or 4
  local e = 2 * math.pi / n
  -- first inner corner, for an outer corner at (1, 0): one fixed turn and shrink per layer
  local zx, zy = (1 - CUT) + CUT * math.cos(e), CUT * math.sin(e)
  local shrink, turn = math.sqrt(zx * zx + zy * zy), math.atan(zy, zx)
  local layers = math.ceil(math.log(DEPTH) / math.log(shrink)) + 1
  -- the spiral sits right of centre, leaving the left for text
  local ox, oy = W * 0.737, H * 0.5
  local unit = H * 1.91 * math.sqrt(2)
  local parts = {
    string.format('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" preserveAspectRatio="xMidYMid slice">', W, H),
    '<defs><linearGradient id="shade" x1="0" x2="1" y1="0" y2="0">'
      .. '<stop offset="0" stop-color="' .. DEEP .. '" stop-opacity="0.82"/>'
      .. '<stop offset="0.38" stop-color="' .. DEEP .. '" stop-opacity="0.6"/>'
      .. '<stop offset="0.72" stop-color="' .. DEEP .. '" stop-opacity="0"/></linearGradient></defs>',
    string.format('<rect width="%d" height="%d" fill="%s"/>', W, H, DEEP),
  }
  for i = 1, layers - 1 do
    local r = unit * shrink ^ i
    local a = math.pi / n + i * turn
    local pts = {}
    for k = 0, n - 1 do
      pts[#pts + 1] = string.format("%.1f,%.1f", ox + r * math.cos(a + k * e), oy + r * math.sin(a + k * e))
    end
    parts[#parts + 1] = string.format('<polygon points="%s" fill="%s"/>', table.concat(pts, " "), color(i / (layers - 1)))
  end
  -- a soft shade on the left keeps headings legible over the brighter layers
  parts[#parts + 1] = string.format('<rect width="%d" height="%d" fill="url(#shade)"/>', W, H)
  parts[#parts + 1] = "</svg>"
  cache[shape] = "data:image/svg+xml;base64," .. quarto.base64.encode(table.concat(parts))
  return cache[shape]
end

local function has_background(attrs)
  for k in pairs(attrs) do
    k = tostring(k)
    if k:match("^background") or k:match("^data%-background") then return true end
  end
  return false
end

local function shape_of(value, fallback)
  value = value and pandoc.utils.stringify(value):lower() or nil
  if value and SIDES[value] then return value end
  if value and value ~= "" then
    quarto.log.warning("green-vortex: unknown vortex shape '" .. value .. "', using " .. fallback)
  end
  return fallback
end

local title_shape = "square"

local function Meta(meta)
  title_shape = shape_of(meta.vortex, "square")
  local attrs = meta["title-slide-attributes"]
  if type(attrs) ~= "table" or attrs.t == "MetaList" then attrs = {} end
  if not has_background(attrs) then
    attrs["data-background-color"] = DEEP
    attrs["data-background-image"] = vortex(title_shape)
    attrs["data-background-size"] = "cover"
    attrs["data-background-position"] = "center"
  end
  meta["title-slide-attributes"] = pandoc.MetaMap(attrs)
  return meta
end

local section_count = 0

local function Header(header)
  if header.level ~= 1 then return nil end
  section_count = section_count + 1
  local shape = shape_of(header.attributes.vortex, CYCLE[(section_count - 1) % #CYCLE + 1])
  header.attributes.vortex = nil
  if has_background(header.attributes) then return header end
  header.classes:insert("vortex-section")
  header.attributes["background-color"] = DEEP
  header.attributes["background-image"] = vortex(shape)
  header.attributes["background-size"] = "cover"
  header.attributes["background-position"] = "center"
  return header
end

-- only top-level headings make slides; walking doc.blocks skips headings nested in divs
local function Pandoc(doc)
  for i, block in ipairs(doc.blocks) do
    if block.t == "Header" then doc.blocks[i] = Header(block) or block end
  end
  return doc
end

return {
  { Meta = Meta },
  { Pandoc = Pandoc },
}
