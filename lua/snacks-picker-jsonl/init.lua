local M = {}

--- Pretty-print one JSON line. jq keeps key order; vim.json is the fallback.
---@param text string
---@return string[] lines, boolean ok
function M.pretty(text)
  if vim.fn.executable("jq") == 1 then
    local res = vim.system({ "jq", "." }, { stdin = text, text = true }):wait()
    if res.code == 0 then
      return vim.split(vim.trim(res.stdout), "\n", { plain = true }), true
    end
  else
    local ok, obj = pcall(vim.json.decode, text)
    if ok then
      local enc = vim.json.encode(obj, { indent = "  ", sort_keys = true })
      return vim.split(enc, "\n", { plain = true }), true
    end
  end
  return { "-- invalid JSON --", "", text }, false
end

--- Open the picker. Without `file`, uses the current buffer if it is a
--- .jsonl/.ndjson file, otherwise lists JSONL files in the cwd.
---@param file? string
function M.open(file)
  require("snacks").picker.pick("jsonl", { file = file })
end

--- Register the "jsonl" source in Snacks. `opts` is merged into the source.
---@param opts? snacks.picker.Config
function M.setup(opts)
  local Snacks = require("snacks")
  Snacks.config.picker = Snacks.config.picker or {}
  local sources = Snacks.config.picker.sources or {}
  Snacks.config.picker.sources = sources
  sources.jsonl = vim.tbl_deep_extend("force", require("snacks-picker-jsonl.source"), opts or {})
  -- Snacks.picker.jsonl() is resolved through the picker's __index; make it explicit.
  if Snacks.picker then
    Snacks.picker.jsonl = function(o)
      return Snacks.picker.pick("jsonl", o)
    end
  end
end

return M
