-- GEMINI:
local M = {}

-- lang: "en" (default) or "zh"
local lang = "en"

-- 结尾指令 task: fix=请修复; locate=仅上下文定位(AI 好消化)
local templates = {
  en = {
    header = "### Dev context (from Neovim)",
    file = "**File:** `%s`",
    ft = "**Lang:** %s",
    code = "#### Code:",
    diag = "#### LSP diagnostics:",
    diag_ok = "No LSP issues.",
    diag_line = "[%s] line %d: %s",
    task = {
      fix = "Based on the code and diagnostics above, suggest a fix.",
      -- locate = "The code and diagnostics above are context for orientation only — read and understand them first; no fix is needed for now.", -- FUTURE: locate 无尾句, 留档
    },
    notify = "Copied %d lines, %d diagnostics",
  },
  zh = {
    header = "### 开发者上下文 (来自 Neovim)",
    file = "**文件路径:** `%s`",
    ft = "**语言:** %s",
    code = "#### 源代码片段:",
    diag = "#### LSP 诊断与报错:",
    diag_ok = "未发现 LSP 问题。",
    diag_line = "[%s] 行 %d: %s",
    task = {
      fix = "请根据以上代码和报错信息给出修复建议。",
      -- locate = "以上代码与诊断信息仅作为上下文定位参考，请先阅读理解，暂不需要修改。", -- FUTURE: locate 无尾句, 留档
    },
    notify = "已捕获 %d 行及 %d 条报错",
  },
}

local function copy_for_ai(prompt_key)
  local T = templates[lang]

  local bufnr = vim.api.nvim_get_current_buf()

  -- 1. 获取选区行号 (使用内置标记 '< 和 '>)
  -- '< 是选区起点，'> 是选区终点
  local start_line = vim.fn.getpos("'<")[2] - 1
  local end_line = vim.fn.getpos("'>")[2]

  -- 容错处理：如果没在可视化模式选过，则获取当前行
  if start_line < 0 then
    start_line = vim.fn.line(".") - 1
    end_line = vim.fn.line(".")
  end

  -- 2. 获取代码内容
  local lines = vim.api.nvim_buf_get_lines(bufnr, start_line, end_line, false)
  local code = table.concat(lines, "\n")

  -- 3. 获取 LSP 诊断信息
  local diags = vim.diagnostic.get(bufnr)
  local diag_list = {}
  for _, d in ipairs(diags) do
    if d.lnum >= start_line and d.lnum < end_line then
      local severity = vim.diagnostic.severity[d.severity] or "INFO"
      table.insert(diag_list, string.format(T.diag_line, severity, d.lnum + 1, d.message))
    end
  end
  local diag_str = #diag_list > 0 and table.concat(diag_list, "\n") or T.diag_ok

  -- 4. 构造最终 Markdown 文本
  local file_path = vim.fn.expand("%:p")
  local ft = vim.bo.filetype
  local parts = {
    T.header,
    string.format(T.file, file_path),
    string.format(T.ft, ft),
    "",
    T.code,
    "```" .. ft,
    code,
    "```",
    "",
    T.diag,
    "```text",
    diag_str,
    "```",
  }
  -- fix 才带尾句指令; locate 纯上下文, 做什么由用户自己告诉 AI
  if prompt_key == "fix" then
    table.insert(parts, "")
    table.insert(parts, "---")
    table.insert(parts, T.task.fix)
  end
  local final_text = table.concat(parts, "\n")

  -- 5. 写入剪贴板
  vim.fn.setreg("+", final_text)

  -- 反馈通知
  vim.notify("[" .. prompt_key .. "] " .. string.format(T.notify, end_line - start_line, #diag_list),
    vim.log.levels.INFO,
    { title = "AI Exporter" })

  -- 强制退出 Visual 模式
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", true)
end

function M.setup(opts)
  opts = opts or {}
  if opts.lang then lang = opts.lang end

  -- 【关键修复】：添加 { range = true } 允许命令处理选区
  vim.api.nvim_create_user_command("CopyForAI", function()
    copy_for_ai("locate")
  end, { range = true, desc = "Copy selection + diagnostics as context (locate only)" })
  vim.api.nvim_create_user_command("CopyForAIFix", function()
    copy_for_ai("fix")
  end, { range = true, desc = "Copy selection + diagnostics, ask AI to fix" })

  -- 建议：绑定一个快捷键方便在 Visual 模式下直接呼叫
  -- vim.keymap.set("v", "<leader>ca", ":CopyForAI<CR>", { desc = "Copy selection for AI" })
end

return M
