-- Colores del tema actual del escritorio. Los lee de themes/current-colors, que escribe theme-set.sh
-- con el contraste ya corregido.
local mix = require("base46.colors").mix
local c, mode = {}, "dark"
for line in io.lines(vim.env.HOME .. "/.config/themes/current-colors") do
  line = line:gsub("%s#.*", "")
  mode = line:match "^mode=(%a+)" or mode
  for key, value in line:gmatch "(%w+)=(%x%x%x%x%x%x)%f[%W]" do
    c[key] = "#" .. value
  end
end

local function shade(amount) -- del fondo hacia el texto
  return mix(c.bg, c.fg, amount)
end

local M = { type = mode }

M.base_30 = {
  white = c.fg,
  darker_black = mix(c.bg, "#000000", 15),
  black = c.bg,
  black2 = shade(4),
  one_bg = shade(6),
  one_bg2 = shade(10),
  one_bg3 = shade(14),
  grey = shade(40), -- números de línea
  grey_fg = c.dim, -- comentarios
  grey_fg2 = c.dim,
  light_grey = c.dim,
  red = c.c1,
  baby_pink = c.c9,
  pink = c.c13,
  line = shade(12),
  green = c.c2,
  vibrant_green = c.c10,
  nord_blue = c.c4,
  blue = c.c4,
  yellow = c.c3,
  sun = c.c11,
  purple = c.c5,
  dark_purple = c.c5,
  teal = c.c6,
  orange = mix(c.c1, c.c3, 50),
  cyan = c.c6,
  statusline_bg = shade(5),
  lightbg = shade(12),
  pmenu_bg = c.accent,
  folder_bg = c.c4,
}

M.base_16 = {
  base00 = c.bg,
  base01 = shade(6),
  base02 = c.selection,
  base03 = shade(30),
  base04 = shade(80),
  base05 = c.fg,
  base06 = c.fg,
  base07 = c.c15,
  base08 = c.c6,
  base09 = c.c3,
  base0A = c.c3,
  base0B = c.c2,
  base0C = c.c6,
  base0D = c.c4,
  base0E = c.c5,
  base0F = shade(80),
}

return M
