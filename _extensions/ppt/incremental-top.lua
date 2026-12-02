--[[
incremental-top.lua: build only the top level of a list.

  ::: {.incremental-top}
  - First point        <- one build step
    - detail           <- appears together with "First point"
  - Second point       <- next build step
  :::

The div becomes an ordinary .incremental div, and every list nested inside a
top-level item is wrapped in a .nonincremental div, which Pandoc's reveal.js
writer shows all at once together with its parent item.
]]

local function is_list(block)
  return block.t == "BulletList" or block.t == "OrderedList"
end

local function freeze_sublists(list)
  for i, item in ipairs(list.content) do
    for j, block in ipairs(item) do
      if is_list(block) then
        item[j] = pandoc.Div({ block }, pandoc.Attr("", { "nonincremental" }))
      end
    end
    list.content[i] = item
  end
  return list
end

function Div(div)
  if not div.classes:includes("incremental-top") then
    return nil
  end
  div.classes = div.classes:filter(function(c) return c ~= "incremental-top" end)
  div.classes:insert("incremental")
  for i, block in ipairs(div.content) do
    if is_list(block) then
      div.content[i] = freeze_sublists(block)
    end
  end
  return div
end
