local layout_classes = {
  ["ppt-column"] = true,
  ["layout-text"] = true,
  ["layout-image"] = true,
  ["content-box"] = true,
}

local function is_layout_region(div)
  for _, class_name in ipairs(div.classes) do
    if layout_classes[class_name] then
      return true
    end
  end

  return false
end

local function normalized_subheading(header)
  local classes = { "ppt-subheading" }
  for _, class_name in ipairs(header.classes) do
    table.insert(classes, class_name)
  end

  local attributes = {}
  for name, value in pairs(header.attributes) do
    attributes[name] = value
  end
  attributes["role"] = "heading"
  attributes["aria-level"] = tostring(header.level)

  return pandoc.Div(
    { pandoc.Plain(header.content) },
    pandoc.Attr(header.identifier, classes, attributes)
  )
end

function Div(div)
  if not is_layout_region(div) then
    return nil
  end

  for index, block in ipairs(div.content) do
    if block.t == "Header" and block.level >= 3 then
      div.content[index] = normalized_subheading(block)
    end
  end

  return div
end
