# snacks-picker-jsonl

A [snacks.nvim](https://github.com/folke/snacks.nvim) picker for JSONL / NDJSON files: one item per line, with a pretty-printed JSON preview.

<!-- TODO: demo video/gif -->

## Requirements

- [snacks.nvim](https://github.com/folke/snacks.nvim) with the picker enabled
- [`jq`](https://jqlang.github.io/jq/) (optional): keeps key order in the preview; falls back to `vim.json` (sorted keys) when missing

## Install

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "pcastro93/snacks-picker-jsonl",
  dependencies = { "folke/snacks.nvim" },
  cmd = "Jsonl",
  opts = {},
}
```

## Usage

- `:Jsonl [file]` browses the lines of `file`. Without an argument it uses the current buffer if it is a `.jsonl`/`.ndjson` file, otherwise it lists the JSONL files in the cwd so you can pick one.
- The source is registered as `jsonl`, so it also shows up in the `Snacks.picker()` menu, and `Snacks.picker.jsonl()` works.

Try it with the bundled sample: `:Jsonl examples/sample.jsonl`

## Keys

| Key     | Action                                                                  |
| ------- | ----------------------------------------------------------------------- |
| `<CR>`  | Open the pretty-printed JSON in a float and move the file cursor to that line |
| `<C-o>` | Jump to that line in the file                                           |
| `<C-y>` | Yank the pretty-printed JSON                                            |

## Configuration

`opts` is merged into the Snacks source, so any picker option can be overridden:

```lua
opts = {
  layout = { preset = "default" },
}
```
