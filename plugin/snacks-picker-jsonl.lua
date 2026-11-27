if vim.g.loaded_snacks_picker_jsonl then
  return
end
vim.g.loaded_snacks_picker_jsonl = true

vim.api.nvim_create_user_command("Jsonl", function(args)
  require("snacks-picker-jsonl").open(args.args ~= "" and args.args or nil)
end, { nargs = "?", complete = "file", desc = "JSONL picker" })
