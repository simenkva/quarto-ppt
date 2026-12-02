-- Transforms `.ppt-callout` Divs into a positioned box with a leader line,
-- rendered as an SVG overlay plus an ordinary HTML box so Pandoc's own HTML
-- writer (not this filter) is what renders the callout body, preserving
-- math, emphasis, links, etc.

-- This extension only contributes this filter under formats.revealjs in
-- _extension.yml, so it never runs for other formats in practice. The
-- explicit check below is a defensive fallback in case the file is ever
-- reused outside that scope.
local function is_revealjs()
  return quarto.doc.is_format("revealjs")
end

-- Reveal.js fragment class vocabulary: these must move to the wrapper
-- Div (not the visible box) so the line, box, and text animate as one unit.
local fragment_classes = {
  fragment = true,
  grow = true,
  shrink = true,
  strike = true,
  ["semi-fade-out"] = true,
  ["fade-out"] = true,
  ["fade-up"] = true,
  ["fade-down"] = true,
  ["fade-left"] = true,
  ["fade-right"] = true,
  ["fade-in-then-out"] = true,
  ["fade-in-then-semi-out"] = true,
  ["highlight-red"] = true,
  ["highlight-green"] = true,
  ["highlight-blue"] = true,
  ["highlight-current-red"] = true,
  ["highlight-current-green"] = true,
  ["highlight-current-blue"] = true,
  ["current-visible"] = true,
}

local reserved_attributes = {
  x = true,
  y = true,
  dx = true,
  dy = true,
  x2 = true,
  y2 = true,
  target = true,
  relx = true,
  rely = true,
}

local callout_count = 0
local dependency_added = false

local function warn(label, message)
  quarto.log.warning(string.format("ppt-callout %s: %s", label, message))
end

-- ppt-callout.js resolves target="name" against an element elsewhere on the
-- same slide marked data-ppt-anchor="name", at render time in the browser
-- (Lua/Pandoc has no access to actual rendered layout). It also narrows boxes
-- with wrapped text to their longest line, which CSS cannot do.
local function ensure_dependency()
  if dependency_added then
    return
  end
  dependency_added = true
  quarto.doc.add_html_dependency({
    name = "ppt-callout",
    version = "1.1.0",
    scripts = { "ppt-callout.js" },
  })
end

local function parse_percentage(raw, default, name, label)
  if raw == nil then
    return default
  end
  local value = tonumber(raw)
  if value == nil then
    warn(label, string.format('invalid %s="%s"; using default %s.', name, tostring(raw), tostring(default)))
    return default
  end
  return value
end

-- Returns nil, meaning "fit the text", if the size is missing or invalid.
local function parse_dimension(raw, name, label)
  if raw == nil then
    return nil
  end
  local value = tonumber(raw)
  if value == nil or value <= 0 then
    warn(label, string.format('invalid %s="%s"; fitting the box to its text.', name, tostring(raw)))
    return nil
  end
  return value
end

local function leader_line_svg(x, y, x2, y2)
  local ends = string.format(
    'x1="%s" y1="%s" x2="%s" y2="%s"',
    tostring(x), tostring(y), tostring(x2), tostring(y2)
  )
  return '<svg class="ppt-callout-line-svg" viewBox="0 0 100 100" preserveAspectRatio="none" aria-hidden="true" focusable="false">'
    .. '<line class="ppt-callout-casing" ' .. ends .. ' />'
    .. '<line class="ppt-callout-line" ' .. ends .. ' /></svg>'
    .. string.format(
      '<div class="ppt-callout-dot" style="left:%s%%;top:%s%%;" aria-hidden="true"></div>',
      tostring(x2), tostring(y2)
    )
end

function Div(el)
  if not el.classes:includes("ppt-callout") then
    return nil
  end

  if not is_revealjs() then
    el.classes = el.classes:filter(function(c) return c ~= "ppt-callout" end)
    return el
  end

  callout_count = callout_count + 1
  ensure_dependency()
  local label = el.identifier ~= "" and ("#" .. el.identifier) or ("#" .. tostring(callout_count) .. " (no id)")

  local attrs = el.attributes
  local x = parse_percentage(attrs["x"], 50, "x", label)
  local y = parse_percentage(attrs["y"], 50, "y", label)
  local dx = parse_dimension(attrs["dx"], "dx", label)
  local dy = parse_dimension(attrs["dy"], "dy", label)
  local x2 = parse_percentage(attrs["x2"], x, "x2", label)
  local y2 = parse_percentage(attrs["y2"], y, "y2", label)

  -- Split classes: fragment-related classes drive the wrapper (so the line,
  -- box, and text reveal together); everything else stays on the visible box.
  local wrapper_classes = pandoc.List({ "ppt-callout-wrapper" })
  local box_classes = pandoc.List({ "ppt-callout-box" })
  for _, class_name in ipairs(el.classes) do
    if class_name == "ppt-callout" then
      -- consumed
    elseif fragment_classes[class_name] then
      wrapper_classes:insert(class_name)
    else
      box_classes:insert(class_name)
    end
  end

  local wrapper_attributes = {}
  if not dx then
    wrapper_attributes["data-ppt-fit"] = "true"
  end
  if attrs["data-fragment-index"] then
    wrapper_attributes["data-fragment-index"] = attrs["data-fragment-index"]
  end

  -- target="name" points the leader line at whatever element on this slide
  -- carries data-ppt-anchor="name", resolved at runtime by ppt-callout.js.
  -- The x2/y2 above (explicit or defaulted to the box center) remain the
  -- fallback position until the script measures the real target.
  local target = attrs["target"]
  if target == "" then
    target = nil
  end
  if target then
    wrapper_attributes["data-ppt-target"] = target
  end

  -- relx/rely reposition the box relative to the resolved target, once it's
  -- resolved at runtime (box center = anchor + (relx, rely)). They only mean
  -- something in combination with target; x/y remain the fallback box
  -- position until then (or permanently, if relx/rely are unused or invalid).
  local has_relx = attrs["relx"] ~= nil
  local has_rely = attrs["rely"] ~= nil
  if (has_relx or has_rely) and not target then
    warn(label, "relx/rely require target to be set; ignoring and using x/y instead.")
  elseif (has_relx or has_rely) and target then
    local relx = parse_percentage(attrs["relx"], 0, "relx", label)
    local rely = parse_percentage(attrs["rely"], 0, "rely", label)
    wrapper_attributes["data-ppt-relx"] = tostring(relx)
    wrapper_attributes["data-ppt-rely"] = tostring(rely)
  end

  local box_attributes = {}
  for key, value in pairs(attrs) do
    if not reserved_attributes[key] and key ~= "data-fragment-index" then
      box_attributes[key] = value
    end
  end

  local position_style = string.format("left:%s%%;top:%s%%;", tostring(x), tostring(y))
  if dx then
    position_style = position_style .. string.format("width:%s%%;max-width:none;", tostring(dx))
  end
  if dy then
    position_style = position_style .. string.format("min-height:%s%%;", tostring(dy))
  end
  box_attributes["style"] = position_style .. (box_attributes["style"] or "")

  local wrapper = pandoc.Div({}, pandoc.Attr("", wrapper_classes, wrapper_attributes))
  -- Without a target or an end point there is nothing to point at.
  if target or attrs["x2"] or attrs["y2"] then
    wrapper.content:insert(pandoc.RawBlock("html", leader_line_svg(x, y, x2, y2)))
  end
  wrapper.content:insert(pandoc.Div(el.content, pandoc.Attr(el.identifier, box_classes, box_attributes)))

  return wrapper
end
