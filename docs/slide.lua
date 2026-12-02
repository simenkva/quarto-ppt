--[[
Shortcodes for showing live slides in the documentation.

  {{< slide two-columns >}}
      Shows the source of the slide with this identifier in demo.qmd, followed
      by the slide itself.

  {{< deck examples/talk/example.html "The talk style" >}}
      Shows a whole deck without its source.
]]

local str = pandoc.utils.stringify

local function embed(url, title)
  return pandoc.RawBlock("html", string.format([[
<div class="deck"><iframe src="%s" title="%s" loading="lazy" allowfullscreen></iframe></div>
<p class="deck-link"><a href="%s" target="_blank">Open in a new tab</a></p>]],
    url, title, url))
end

-- Returns the Markdown source and the title of one slide in demo.qmd.
local function slide_source(id)
  local path = pandoc.path.join({ quarto.project.directory, "demo.qmd" })
  local file = assert(io.open(path, "r"), "cannot open " .. path)
  local text = file:read("a")
  file:close()

  local lines, title, in_code = {}, nil, false
  for line in text:gmatch("([^\n]*)\n") do
    if line:match("^```") then
      in_code = not in_code
    end
    if not in_code and line:match("^##? ") then
      if title then
        break
      end
      local header = pandoc.read(line, "markdown").blocks[1]
      if header.identifier == id then
        title = str(header.content)
      end
    end
    if title then
      lines[#lines + 1] = line
    end
  end
  if not title then
    error("slide shortcode: no slide with identifier '" .. id .. "' in demo.qmd")
  end
  return (table.concat(lines, "\n"):gsub("%s+$", "")), title
end

return {
  ["slide"] = function(args)
    local id = str(args[1])
    local source, title = slide_source(id)
    return pandoc.Blocks({
      pandoc.CodeBlock(source, pandoc.Attr("", { "markdown" })),
      embed("demo.html#/" .. id, "Slide: " .. (title ~= "" and title or id)),
    })
  end,
  ["deck"] = function(args)
    return embed(str(args[1]), str(args[2]))
  end,
}
