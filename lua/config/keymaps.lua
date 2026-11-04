-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Custom keymaps

local map = vim.keymap.set

-- Helper: notify messages
local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO)
end

-- F1: Insert or update 42 header
map("n", "<F1>", "<cmd>Stdheader<CR>", {
  desc = "Insert or update 42 header",
})

-- F5: Format C and header files using 42 formatter

local function is_c_file()
  local extension = vim.fn.expand("%:e")
  return extension == "c" or extension == "h"
end

map("n", "<F5>", function()
  if not is_c_file() then
    notify("F5 is reserved for C and header files", vim.log.levels.WARN)
    return
  end

  local file = vim.fn.expand("%:p")

  if file == "" or vim.fn.filereadable(file) == 0 then
    notify("Save your file first", vim.log.levels.WARN)
    return
  end

  if vim.fn.executable("c_formatter_42") == 0 then
    notify("c_formatter_42 is not installed", vim.log.levels.ERROR)
    return
  end

  vim.cmd("write")

  local output = vim.fn.system({
    "c_formatter_42",
    file,
  })

  if vim.v.shell_error ~= 0 then
    notify("Formatting failed: " .. output, vim.log.levels.ERROR)
    return
  end

  vim.cmd("edit!")
  notify("Code formatted successfully!")
end, { desc = "Format C and header files" })


-- F6: Run Norminette on C and header files
local norminette_win = nil

map("n", "<F6>", function()
  -- Check file extension
  if not is_c_file() then
    notify("F6 is reserved for .c and .h files", vim.log.levels.WARN)
    return
  end

  -- Get current file
  local file = vim.fn.expand("%:p")

  if file == "" or vim.fn.filereadable(file) == 0 then
    notify("Save your file first", vim.log.levels.WARN)
    return
  end

  -- Check Norminette installation
  if vim.fn.executable("norminette") == 0 then
    notify("Norminette is not installed", vim.log.levels.ERROR)
    return
  end

  -- Save current buffer
  vim.cmd("write")

  -- Run Norminette directly on the original file
  local output = vim.fn.systemlist({
    "norminette",
    file,
  })

  local exit_code = vim.v.shell_error

  if #output == 0 then
    output = { "No output from Norminette." }
  end

  -- Close previous results window
  if norminette_win and vim.api.nvim_win_is_valid(norminette_win) then
    vim.api.nvim_win_close(norminette_win, true)
  end

  -- Create floating results buffer
  local buf = vim.api.nvim_create_buf(false, true)

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, output)

  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "text"
  vim.bo[buf].bufhidden = "wipe"

  -- Calculate floating window dimensions
  local width = math.min(75, vim.o.columns - 4)
  local height = math.min(math.max(#output, 3), 15)

  -- Open floating window
  norminette_win = vim.api.nvim_open_win(buf, false, {
    relative = "editor",
    width = width,
    height = height,
    row = 1,
    col = math.max(0, vim.o.columns - width - 2),
    style = "minimal",
    border = "rounded",
    title = exit_code == 0 and " Norminette: OK " or " Norminette: Errors ",
    title_pos = "center",
  })
end, { desc = "Run Norminette" })


-- F7: Run previously compiled C program
map("n", "<F7>", function()
  local binary = "/tmp/nvim_c_test"

  if vim.fn.executable(binary) == 0 then
    notify("No compiled program. Use F8 first.", vim.log.levels.WARN)
    return
  end

  vim.cmd("!" .. vim.fn.shellescape(binary))
end, { desc = "Run C program" })

-- F8: Compile and run C
map("n", "<F8>", function()
  local file = vim.fn.expand("%:p")

  if vim.bo.filetype ~= "c" then
    notify("F8 is reserved for C files", vim.log.levels.WARN)
    return
  end

  if file == "" or vim.fn.filereadable(file) == 0 then
    notify("Save your file first", vim.log.levels.WARN)
    return
  end

  vim.cmd("write")

  local command = "cc -Wall -Wextra -Werror " .. vim.fn.shellescape(file) .. " -o /tmp/nvim_c_test && /tmp/nvim_c_test"

  vim.cmd("!" .. command)
end, { desc = "Compile and run C" })

-- F9: Format Python code
map("n", "<F9>", function()
  if vim.bo.filetype ~= "python" then
    notify("F9 is reserved for Python files", vim.log.levels.WARN)
    return
  end

  local ok, conform = pcall(require, "conform")
  if not ok then
    notify("Conform is not installed yet", vim.log.levels.WARN)
    return
  end

  conform.format({ async = true, lsp_fallback = true })
end, { desc = "Format Python code" })

-- Escape terminal mode
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
