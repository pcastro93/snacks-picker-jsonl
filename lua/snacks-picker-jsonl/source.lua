-- Snacks picker source "jsonl": one item per line, pretty-printed JSON preview.

local function pretty(text)
  return require("snacks-picker-jsonl").pretty(text)
end

local function is_jsonl(path)
  return path ~= nil and (path:match("%.jsonl$") or path:match("%.ndjson$")) ~= nil
end

--- Lines of the file; uses the loaded buffer if any (includes unsaved edits).
local function read_lines(file)
  local buf = vim.fn.bufnr(file)
  if buf ~= -1 and vim.api.nvim_buf_is_loaded(buf) then
    return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  end
  return vim.fn.readfile(file)
end

local function find_jsonl_files(cwd)
  if vim.fn.executable("fd") == 1 then
    local res = vim
      .system({ "fd", "-t", "f", "-e", "jsonl", "-e", "ndjson", "--hidden", "--exclude", ".git" }, { cwd = cwd, text = true })
      :wait()
    return vim.tbl_filter(function(l)
      return l ~= ""
    end, vim.split(res.stdout or "", "\n"))
  end
  local found = vim.fs.find(function(name)
    return is_jsonl(name)
  end, { path = cwd, type = "file", limit = math.huge })
  return vim.tbl_map(function(p)
    return vim.fn.fnamemodify(p, ":.")
  end, found)
end

--- Show the item's file in the current window (opening it if needed) and put
--- the cursor on the item's line.
local function goto_line(item)
  if vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p") ~= item.file then
    vim.cmd.edit(vim.fn.fnameescape(item.file))
  end
  vim.api.nvim_win_set_cursor(0, { math.min(item.idx, vim.api.nvim_buf_line_count(0)), 0 })
  vim.cmd("normal! zz")
end

local function title_for(item)
  return ("%s:%d"):format(vim.fn.fnamemodify(item.file, ":t"), item.idx)
end

---@type snacks.picker.Config
return {
  title = "JSONL",
  -- left sidebar list; the preview uses the main editor window
  layout = { preset = "left" },
  finder = function(opts, ctx)
    local file = opts.file
    if not file then
      local cur = vim.api.nvim_buf_get_name(ctx.filter.current_buf)
      file = is_jsonl(cur) and cur or nil
    end

    -- No JSONL in context: list JSONL files instead (confirm opens one).
    if not file then
      local cwd = opts.cwd or vim.fn.getcwd()
      return vim.tbl_map(function(path)
        local full = vim.fs.joinpath(cwd, path)
        return { file = full, text = path, kind = "jsonl_file" }
      end, find_jsonl_files(cwd))
    end

    file = vim.fn.fnamemodify(file, ":p")
    local items = {}
    for i, line in ipairs(read_lines(file)) do
      if line:match("%S") then
        items[#items + 1] = { text = line, idx = i, file = file, pos = { i, 0 } }
      end
    end
    return items
  end,
  format = function(item, picker)
    if item.kind == "jsonl_file" then
      return Snacks.picker.format.file(item, picker)
    end
    -- Truncate very long lines for rendering; matching still uses the full text.
    local shown = #item.text > 400 and item.text:sub(1, 400) .. "…" or item.text
    return { { ("%5d "):format(item.idx), "LineNr" }, { shown } }
  end,
  preview = function(ctx)
    local item = ctx.item
    if item.kind == "jsonl_file" then
      return Snacks.picker.preview.file(ctx)
    end
    ctx.preview:reset()
    ctx.preview:set_lines((pretty(item.text)))
    ctx.preview:highlight({ ft = "json" })
    ctx.preview:set_title(title_for(item))
  end,
  confirm = function(picker, item)
    if not item then
      return
    end
    picker:close()
    if item.kind == "jsonl_file" then
      vim.schedule(function()
        require("snacks-picker-jsonl").open(item.file)
      end)
      return
    end
    -- Move the file's cursor to this line so it's there after closing the float.
    goto_line(item)
    local lines = pretty(item.text)
    Snacks.win({
      text = lines,
      ft = "json",
      width = 0.7,
      height = 0.8,
      border = "rounded",
      title = " " .. title_for(item) .. " ",
      title_pos = "center",
      enter = true,
      bo = { filetype = "json", modifiable = false, buftype = "nofile", bufhidden = "wipe" },
      wo = { wrap = false, foldmethod = "indent", foldenable = false, number = true },
      keys = { q = "close", ["<Esc>"] = "close" },
    })
  end,
  actions = {
    jsonl_jump = function(picker, item)
      if not item or item.kind == "jsonl_file" then
        return
      end
      picker:close()
      goto_line(item)
    end,
    jsonl_yank = function(_, item)
      if not item or item.kind == "jsonl_file" then
        return
      end
      vim.fn.setreg(vim.v.register, table.concat(pretty(item.text), "\n"))
      vim.notify(("Yanked %s"):format(title_for(item)))
    end,
  },
  win = {
    input = {
      keys = {
        ["<c-o>"] = { "jsonl_jump", mode = { "n", "i" } },
        ["<c-y>"] = { "jsonl_yank", mode = { "n", "i" } },
      },
    },
  },
}
