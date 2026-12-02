-- Git status colors: clean is green, leading is cyan, other is yellow.
local git_colors = { clean = "green", leading = "cyan", other = "yellow" }

-- Show git branch in header right side when inside a git repo
Header:children_add(function()
  local cwd = tostring(cx.active.current.cwd)
  local handle = io.popen("git --no-optional-locks -C " .. string.format("%q", cwd) .. " status --porcelain=v2 --branch 2>/dev/null")
  if not handle then return ui.Line({}) end
  local status = handle:read("*a")
  local ok = handle:close()
  if not ok then return ui.Line({}) end

  local branch, ahead, behind, dirty = nil, 0, 0, false
  for line in status:gmatch("[^\n]+") do
    if line:sub(1, 14) == "# branch.head " then
      branch = line:sub(15)
    elseif line:sub(1, 12) == "# branch.ab " then
      local a, b = line:match("^# branch%.ab %+(%d+) %-(%d+)$")
      ahead, behind = tonumber(a) or 0, tonumber(b) or 0
    elseif line:sub(1, 1) ~= "#" then
      dirty = true
    end
  end
  if not branch or branch == "(detached)" then return ui.Line({}) end

  -- A dirty, behind, or diverged branch takes precedence over leading.
  local state = "other"
  if not dirty and behind == 0 then
    state = ahead > 0 and "leading" or "clean"
  end
  return ui.Line({
    ui.Span(" " .. branch .. " "):style(ui.Style():fg(git_colors[state]):bold()),
  })
end, 500, Header.RIGHT)
