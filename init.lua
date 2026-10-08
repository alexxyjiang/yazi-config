-- Show git branch in header right side when inside a git repo
Header:children_add(function()
  local cwd = tostring(cx.active.current.cwd)
  local handle = io.popen("git -C " .. string.format("%q", cwd) .. " symbolic-ref --short HEAD 2>/dev/null")
  if not handle then return ui.Line({}) end
  local branch = handle:read("*a"):gsub("%s+$", "")
  handle:close()
  if branch == "" then return ui.Line({}) end
  return ui.Line({
    ui.Span(" "):style(ui.Style():fg("yellow")),
    ui.Span(" " .. branch .. " "):style(ui.Style():fg("blue"):bold()),
  })
end, 500, Header.RIGHT)
