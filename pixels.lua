-- Pictures of Facets' own, drawn aside and then put down over the game's,
-- for CLEAR HUD. -Elvie
--
-- On Android (and other screens that draw at their density, often 2.75)
-- the picture the game draws on has that density. Two things go wrong if
-- Facets' own picture doesn't match it:
--   - at the screen's density, a one-pixel letter lands on 2 or 3 of the
--     picture's pixels unevenly, and the white edge round it eats into it
--     (Kenth's photo);
--   - at a density of 1 under a 2.75 picture, the rest of the battle went
--     missing behind the scene.
-- So each one is made at the density of the picture it goes on, but with
-- exactly one of its pixels to a game pixel: drawn into at 1/density, put
-- down at density. -Elvie
-- --------------------------------------------------

local pixels = {}

-- the density of what's being drawn on now -Elvie
function pixels.density()
  local G = love.graphics
  local target = G.getCanvas()
  if type(target) == "table" then target = target[1] end
  local d = target and target.getDPIScale and target:getDPIScale()
    or (G.getDPIScale and G.getDPIScale()) or 1
  d = tonumber(d) or 1
  if d <= 0 then d = 1 end
  return d
end

-- A pw x ph picture (in its own pixels, one to a game pixel) at the
-- density of what's being drawn on, kept in `keep` and made again when
-- that changes. Returns the canvas and the density -Elvie
function pixels.canvas(keep, pw, ph)
  local G = love.graphics
  local d = pixels.density()
  local c = keep.canvas
  if not (c and keep.d == d and keep.w == pw and keep.h == ph) then
    c = G.newCanvas(pw / d, ph / d, { dpiscale = d })
    c:setFilter("nearest", "nearest")
    keep.canvas, keep.d, keep.w, keep.h = c, d, pw, ph
  end
  return c, d
end

-- Into the picture: one game pixel to one of its pixels, from 0, 0 -Elvie
function pixels.begin(c, d)
  local G = love.graphics
  G.setCanvas(c)
  G.origin()
  G.scale(1 / d, 1 / d)
  G.setScissor()
end

-- The picture's size in its own pixels, for the shaders -Elvie
function pixels.size(c)
  if c.getPixelDimensions then
    local w, h = c:getPixelDimensions()
    return { w, h }
  end
  return { c:getDimensions() }
end

return pixels
