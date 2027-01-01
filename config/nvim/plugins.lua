--============================ PLUGINS =============================--
vim.pack.add({
  "https://github.com/echasnovski/mini.nvim",
  "https://github.com/christoomey/vim-tmux-navigator",
  "https://github.com/vimpostor/vim-tpipeline",
  "https://github.com/folke/persistence.nvim",
  "https://github.com/folke/flash.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/rachartier/tiny-inline-diagnostic.nvim",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/lervag/vimtex",
  "https://github.com/let-def/texpresso.vim",
  "https://github.com/L3MON4D3/LuaSnip",
})

require('gitsigns').setup()
require('tiny-inline-diagnostic').setup()
require('mini.icons').setup()
require('mini.indentscope').setup()
require('mini.pairs').setup()
require('mini.map').setup()
require('mini.surround').setup()
require('mini.completion').setup()
require('mini.cursorword').setup()
require('mini.move').setup()
require('mini.cmdline').setup()

require('mini.statusline').setup()
MiniStatusline.section_fileinfo = function() return '' end
MiniStatusline.section_filename = function() return '' end
MiniStatusline.section_location = function()
  local mode = vim.fn.mode()
  local recording_reg = vim.fn.reg_recording()
  local macro = recording_reg ~= "" and ("󰑊 REC @" .. recording_reg .. " ") or ""
  local visual = ""
  if mode:find('[Vv\22]') then
    local starts = vim.fn.line('v')
    local ends = vim.fn.line('.')
    local lines = math.abs(ends - starts) + 1
    local wc = vim.fn.wordcount()
    local chars = wc.visual_chars or 0
    visual = string.format("[%dL, %dC] ", lines, chars)
  end
  local location = '%l:%v'
  return macro .. visual .. location
end

require('mini.tabline').setup({
  format = function(buf_id, label)
    return MiniTabline.default_format(buf_id, label)
      .. (vim.bo[buf_id].modified and '● ' or '')
  end,
})

local hipatterns = require('mini.hipatterns')
hipatterns.setup({
  highlighters = {
    fixme = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
    todo  = { pattern = '%f[%w]()TODO()%f[%W]',  group = 'MiniHipatternsTodo'  },
    note  = { pattern = '%f[%w]()NOTE()%f[%W]',  group = 'MiniHipatternsNote'  },
    hex_color = hipatterns.gen_highlighter.hex_color(),
  },
})

local miniclue = require('mini.clue')
miniclue.setup({
  window = {
    delay = 250,
    config = { width = 'auto', },
  },
  triggers = {
    { mode = { 'n', 'x' }, keys = '<Leader>' },
    { mode = 'n', keys = '[' },
    { mode = 'n', keys = ']' },
    { mode = 'i', keys = '<C-x>' },
    { mode = { 'n', 'x' }, keys = 'g' },
    { mode = { 'n', 'x' }, keys = "'" },
    { mode = { 'n', 'x' }, keys = '`' },
    { mode = { 'n', 'x' }, keys = '"' },
    { mode = { 'i', 'c' }, keys = '<C-r>' },
    { mode = 'n', keys = '<C-w>' },
    { mode = { 'n', 'x' }, keys = 'z' },
  },
  clues = {
    { mode = 'n', keys = '<Leader>b', desc = '+Buffer' },
    { mode = 'n', keys = '<Leader>s', desc = '+Set' },
    { mode = 'n', keys = '<Leader>p', desc = '+Persistence' },
    miniclue.gen_clues.square_brackets(),
    miniclue.gen_clues.builtin_completion(),
    miniclue.gen_clues.g(),
    miniclue.gen_clues.marks(),
    miniclue.gen_clues.registers(),
    miniclue.gen_clues.windows(),
    miniclue.gen_clues.z(),
  },
})

local pick = require('mini.pick')
pick.setup({
  source = {
    show = pick.default_show,
  },
  window = {
    config = function()
      local height = math.floor(0.618 * vim.o.lines)
      local width = math.floor(0.618 * vim.o.columns)
      return {
        anchor = 'NW',
        height = height,
        width = width,
        row = math.floor(0.5 * (vim.o.lines - height)),
        col = math.floor(0.5 * (vim.o.columns - width)),
      }
    end,
  },
})

local minifiles = require("mini.files")
minifiles.setup({
  windows = {
    preview = true,
  },
})
vim.keymap.set("n", "<leader>e", function()
  minifiles.open(vim.api.nvim_buf_get_name(0), true)
end, { desc = "File Explorer" })
vim.keymap.set("n", "<leader><space>", "<cmd>Pick files<cr>", { desc = "Find Files" })
vim.keymap.set("n", "<leader>f", "<cmd>Pick grep_live<cr>", { desc = "Live Grep" })
vim.keymap.set("n", "<leader>m", "<Cmd>lua MiniMap.toggle()<CR>", { desc = "Map" })
vim.keymap.set("n", "<leader>bb", "<cmd>Pick buffers<cr>", { desc = "Show Buffers" })

local pers = require("persistence")
pers.setup()
vim.keymap.set("n", "<leader>ps", function() pers.load() end, { desc = "Restore Session" })
vim.keymap.set("n", "<leader>pS", function() pers.select() end, { desc = "Select Session" })
vim.keymap.set("n", "<leader>pl", function() pers.load({ last = true })
  end, { desc = "Restore Last Session" })
vim.keymap.set("n", "<leader>pd", function()pers.stop()
  end, { desc = "Don't Save Current Session" })

require("flash").setup({ modes = { char = { enabled = false } } })
vim.keymap.set({ "n", "x", "o" }, "f", function() require("flash").jump()
  end, { desc = "Flash Jump" })

vim.lsp.enable({
  'pyright',
  'nixd',
  'clangd',
  'html',
  'cssls',
  'arduino_language_server',
  'jdtls',
  'texlab',
})
