# copyForAI.nvim

Copy the current selection together with its LSP diagnostics as a single
Markdown snippet, ready to paste into an AI chat (ChatGPT, Claude, Gemini, …).

No more "here is my code, also I have some errors, see attached" — one keypress
produces a complete, self-contained context block for the AI.

## Features

- Copies the visual selection (or the current line) to the `+` register
- Includes the **file path** and **filetype** so the AI knows the context
- Collects all **LSP diagnostics** intersecting the selection (errors, warnings, …)
- Markdown output with fenced code blocks — paste directly into any AI chat
- Optional `lang` prompt language (`"en"` default, `"zh"`)
- Two closing prompts: `:CopyForAI` = context only (locate), `:CopyForAIFix` = please-fix

## Install

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "cxwx/copyForAI.nvim",
  keys = {
    { ",ya", ":CopyForAI<CR>",    desc = "for ai (locate)", mode = "v" },
    { ",yA", ":CopyForAIFix<CR>", desc = "for ai (fix)",    mode = "v" },
  },
  opts = {},
},
```

## Commands

* `:CopyForAI` — copy selection + LSP diagnostics as **pure context**, no closing instruction (you tell the AI the task yourself)
* `:CopyForAIFix` — same payload, ending with a **"please fix"** instruction

## Usage

1. Select some code in visual mode (or just use the current line).
2. Press your mapped key (`,ya` / `,yA` above) or run `:CopyForAI` / `:CopyForAIFix`.
3. The Markdown snippet below is now on your clipboard — paste it into your AI chat.

## What gets copied

For example, selecting a Lua function that contains an error and pressing
`,yA` puts this on the clipboard:

````markdown
### Dev context (from Neovim)
**File:** `/path/to/project/init.lua`
**Lang:** lua

#### Code:
```lua
local function foo()
  return bar
end
```

#### LSP diagnostics:
```text
[ERROR] line 2: Undefined global `bar`
```

---
Based on the code and diagnostics above, suggest a fix.
````

Everything the AI typically asks for — file location, code, and the exact
diagnostic messages — is in one block. Diagnostics are included verbatim, so
nothing gets lost in retyping.

## Options

```lua
opts = {
  -- Prompt language for the generated snippet: "en" (default) or "zh"
  lang = "en",
}
```

## License

MIT
Everything the AI typically asks for — file location, code, and the exact
