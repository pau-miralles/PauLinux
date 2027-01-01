--========================== TRANSPARENCY ==========================--
local function clear_bg()
  local bgs, get_hl, set_hl = {}, vim.api.nvim_get_hl, vim.api.nvim_set_hl
  for _, g in ipairs({
    -- "Normal",
    -- "NormalNC",
    "NormalFloat",
    "Pmenu",
    "TelescopeNormal",
    "SignColumn",
    "EndOfBuffer",
  }) do
    local h = get_hl(0, {name=g, link=false})
    if h.bg then bgs[h.bg] = true end
    if h.ctermbg then bgs[h.ctermbg] = true end
    h.bg, h.ctermbg = "NONE", "NONE"; set_hl(0, g, h)
  end

  for n, h in pairs(get_hl(0, {})) do
    if n ~= "CursorLine" and ((h.bg and bgs[h.bg]) or (h.ctermbg and bgs[h.ctermbg])) then
      h.bg, h.ctermbg = "NONE", "NONE"; set_hl(0, n, h)
    end
  end

  for p, l in pairs({
    ModeNormal = "CursorLineNr",
    ModeInsert = "String",
    ModeVisual = "Visual",
    ModeCommand = "DiffAdd",
    DevInfo = "Constant",
    Fileinfo = "Directory",
    Filename = "Normal",
  }) do
    local h = get_hl(0, {name=l, link=false})
    h.bg, h.ctermbg = "NONE", "NONE"; set_hl(0, "MiniStatusline"..p, h)
  end
  local src = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false })
  set_hl(0, "ColorColumn", { bg = src.bg, ctermbg = src.ctermbg })
end
local cb = function() vim.schedule(clear_bg) end
vim.api.nvim_create_autocmd({"ColorScheme", "VimEnter"}, {callback=cb})
clear_bg()

--========================= BASIC SETTINGS =========================--
vim.o.number = true          -- Line numbers
vim.o.relativenumber = true  -- Relative line numbers
vim.o.cursorline = true      -- Highlight current line
vim.o.wrap = false           -- Set nowrap
vim.o.linebreak = true       -- Wrap at word boundaries (no mid-word splits)
vim.o.breakindent = true     -- Preserve indentation on wrapped lines
vim.o.scrolloff = 10         -- Keep 10 lines above/below cursor
vim.o.sidescrolloff = 10      -- Keep 10 columns left/right of cursor
vim.o.list = true            -- Show invisible characters
vim.o.confirm = true         -- Ask to save instead of failing
vim.o.inccommand = "split"   -- Live substitution preview
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' } -- Must use vim.opt for tables
vim.o.autochdir = true       -- Change directory to current file's
vim.o.termguicolors = true
vim.o.updatetime = 250

-- Indentation
vim.o.tabstop = 4            -- Tab width
vim.o.shiftwidth = 4         -- Indent width
vim.o.softtabstop = 4        -- Soft tab stop
vim.o.expandtab = true       -- Use spaces instead of tabs

-- Search settings
vim.o.ignorecase = true      -- Case insensitive search
vim.o.smartcase = true       -- Case sensitive if uppercase in search

-- Visual settings
vim.o.winborder = 'single'        -- Global borders: none single double rounded solid shadow
vim.o.signcolumn = "yes"          -- Always show sign column
vim.o.synmaxcol = 300             -- Syntax highlighting limit
vim.opt.fillchars = { eob = " " } -- Hide ~ on empty lines
vim.o.cmdheight = 0               -- Hides the command line when not in use
vim.o.completeopt = "menuone,noinsert,fuzzy" -- Insert mode completion options

-- File handling
vim.o.undofile = true
vim.o.swapfile = true
vim.o.directory = vim.fn.stdpath("state") .. "/swap//"
vim.opt.shortmess:append("A") -- No annoying popup

-- Behavior settings
vim.opt.iskeyword:append("-")-- Treat dash as part of word
vim.opt.path:append("**")    -- Include subdirectories in search
vim.schedule(function() vim.opt.clipboard:append("unnamedplus") end)

-- Folding settings
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldtext = ""
vim.o.foldlevelstart = 99
vim.o.foldenable = true

-- Split behavior
vim.o.splitbelow = true      -- Horizontal splits go below
vim.o.splitright = true      -- Vertical splits go right

-- Command-line & Diff
vim.o.wildmode = "noselect,full"
vim.opt.wildignore:append({ "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })
vim.opt.diffopt:append("linematch:60")

--========================== KEY MAPPINGS ==========================--
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.keymap.set('n', '<Esc>', '<cmd>noh<CR>')
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
vim.keymap.set('n', '<leader>q', '<cmd>q<CR>', { desc = 'Quit buffer' })
vim.keymap.set('n', '<leader>bd', '<cmd>bd<CR>', { desc = 'Delete Buffer' })
vim.keymap.set('n', '<leader>y', '<cmd>silent %y<CR>', { desc = 'Yank Buffer' })
vim.keymap.set('n', '<leader>w', '<cmd>w<CR>', { desc = 'Write buffer' })
vim.keymap.set('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
vim.keymap.set("x", "p", '"_dP', { desc = "Paste without replacing clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>d", '"_d', { desc = "Delete without yanking" })
vim.keymap.set("n", "<leader>ss", "[s1z=``", { desc = "Fix previous misspelled word" })
vim.keymap.set("i", "<C-c>", "<Esc>[s1z=``i", { desc = "Fix previous misspelled word", })
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })
vim.keymap.set("n", "0", function()
  return vim.wo.wrap and "g0" or "0"
end, { expr = true, silent = true })

vim.keymap.set("n", "$", function()
  return vim.wo.wrap and "g$" or "$"
end, { expr = true, silent = true })

vim.keymap.set("n", "<leader>sw", function()
  vim.wo.wrap = not vim.wo.wrap
end, { desc = "Toggle wrap" })

vim.keymap.set("n", "<leader>l", function()
  vim.wo.colorcolumn = vim.wo.colorcolumn == "100" and "" or "100"
end, { desc = "Toggle column guide" })

vim.cmd('packadd nvim.undotree')
vim.keymap.set('n', '<leader>u', '<cmd>Undotree<CR>', { desc = 'Undotree' })
-- Open terminal
vim.keymap.set('n', '<leader>t', function()
  vim.cmd('split')
  vim.cmd('terminal')
  vim.cmd('startinsert')
end, { desc = 'Terminal' })

-- Run project
vim.keymap.set('n', '<leader>r', function()
  vim.cmd('write')
  local ft = vim.bo.filetype
  local path = vim.api.nvim_buf_get_name(0)
  local dir = vim.fn.fnamemodify(path, ':h')
  local q = vim.fn.shellescape
  local cmd

  if ft == 'python' then
    cmd = 'python3 ' .. q(path)
  elseif ft == 'java' then
    cmd = 'java ' .. q(path)
  elseif ft == 'cpp' then
    local input = dir .. '/in.txt'
    local output = dir .. '/solution'
    local has_input = vim.fn.filereadable(input) == 1

    vim.notify(has_input and 'Using in.txt for input' or 'No in.txt; terminal input is available')

    cmd = ('cd %s && g++ -O3 %s -o %s && %s%s; status=$?; rm -f %s; exit "$status"')
      :format(q(dir), q(path), q(output), q(output),
        has_input and (' < ' .. q(input)) or '', q(output))
  else
    vim.notify('Unsupported filetype: ' .. ft, vim.log.levels.ERROR)
    return
  end

  vim.cmd('split')
  vim.cmd('resize ' .. math.floor(vim.o.lines * 0.7))
  vim.cmd('terminal ' .. cmd)
  vim.cmd('startinsert')
end, { desc = 'Save and run file' })

-- Force SDL2 applications (like TeXpresso) to run natively in Wayland
vim.env.SDL_VIDEODRIVER = "wayland"
-- TeXpresso keymap
vim.keymap.set('n', '<leader>x', function()
  -- Search upwards for main.tex starting from the current file's directory
  local main_tex = vim.fn.findfile('main.tex', '.;')

  if main_tex ~= "" then
    local abs_main = vim.fn.fnamemodify(main_tex, ':p')
    vim.cmd('TeXpresso ' .. vim.fn.fnameescape(abs_main))
  else
    vim.cmd('TeXpresso %')
  end

  vim.defer_fn(function()
    vim.cmd("doautocmd ColorScheme")
  end, 50)
end, { desc = 'Start TeXpresso' })

--==================== AUTOCOMMANDS & FUNCTIONS ====================--
local augroup = vim.api.nvim_create_augroup("UserConfig", {})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup,
  callback = function() vim.hl.on_yank() end,
})

-- Remove extra spaces
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup,
  pattern = "*",
  callback = function()
    if vim.bo.filetype ~= "markdown" then
      vim.cmd([[%s/\s\+$//e]])
    end
  end,
})

-- 2-Space Indentation
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = { "lua", "nix", "html", "css" },
  callback = function()
    vim.opt_local.tabstop = 2
    vim.opt_local.shiftwidth = 2
    vim.opt_local.softtabstop = 2
  end,
})

-- Return to last edit position after opening file
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup,
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount and vim.bo.filetype ~= "commit" then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Tmux Window Renaming
if vim.env.TMUX ~= nil then
  vim.api.nvim_create_autocmd({"BufEnter", "FocusGained"}, {
    group = augroup,
    callback = function()
      local name = vim.fn.expand("%:t")
      if name == "" then name = "[Empty]" end
      vim.fn.system(string.format("tmux rename-window '%s'", name))
    end
  })
  vim.api.nvim_create_autocmd("VimLeave", {
    group = augroup,
    callback = function()
      vim.fn.system("tmux set-window-option automatic-rename on")
    end
  })
end

-- LaTeX text styles
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  pattern = "tex",
  callback = function()
    local opts = { buffer = true, silent = true }
    vim.keymap.set("x", "<C-b>", "c\\textbf{<C-r>\"}<Esc>", opts)
    vim.keymap.set("x", "<C-i>", "c\\textit{<C-r>\"}<Esc>", opts)
    vim.keymap.set("x", "<C-m>", "c\\verb|<C-r>\"|<Esc>", opts)
  end,
})

-- Sync Zathura scroll to cursor position
vim.api.nvim_create_autocmd("CursorHold", {
  group = augroup,
  pattern = "*.tex",
  callback = function()
    local check_compiling = table.concat({
      "exists('b:vimtex') &&",
      "has_key(b:vimtex, 'compiler') &&",
      "has_key(b:vimtex.compiler, 'is_running')",
      "? b:vimtex.compiler.is_running() : 0",
    }, " ")
    local is_compiling = vim.fn.eval(check_compiling)
    if is_compiling == 1 then
      pcall(vim.fn["vimtex#view#view"])
    end
  end,
})

-- No treesitter on .tex
vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  callback = function(ev)
    if vim.bo[ev.buf].filetype ~= "tex" then
      pcall(vim.treesitter.start, ev.buf) -- Attach Treesitter parser
    end
  end,
})

--============================ VimTeX =============================--
vim.g.vimtex_view_method = 'zathura'
vim.g.vimtex_compiler_method = 'latexmk'
vim.g.tex_flavor = 'latex'
vim.o.conceallevel = 1
vim.g.tex_conceal = 'abdmg'
vim.g.vimtex_quickfix_open_on_warning = 0


local nvim_dir = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
dofile(nvim_dir .. "/plugins.lua")
dofile(nvim_dir .. "/snippets.lua")
