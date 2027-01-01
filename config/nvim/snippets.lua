-- LuaSnip
local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local fmta = require("luasnip.extras.fmt").fmta
local fmt = require("luasnip.extras.fmt").fmt
local rep = require("luasnip.extras").rep
local line_begin = require("luasnip.extras.expand_conditions").line_begin
-- Enable Autosnippets
ls.setup({
  enable_autosnippets = true,
  updateevents = "TextChanged,TextChangedI",
})
-- Expand or jump through snippet placeholders using Tab/Shift-Tab
vim.keymap.set({"i", "s"}, "<Tab>", function()
  if ls.expand_or_jumpable() then
    ls.expand_or_jump()
  else
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Tab>", true, false, true), "n", true)
  end
end, {silent = true, desc = "LuaSnip expand/jump"})

vim.keymap.set({"i", "s"}, "<S-Tab>", function()
  if ls.jumpable(-1) then
    ls.jump(-1)
  end
end, {silent = true, desc = "LuaSnip jump back"})

-- Stop LuaSnip sessions when leaving insert mode
vim.api.nvim_create_autocmd("InsertLeave", {
  callback = function()
    local buf = vim.api.nvim_get_current_buf()
    if not ls.session.jump_active then
      while ls.session.current_nodes[buf] do
        ls.unlink_current()
      end
    end
  end,
})

-- Other snippets
ls.add_snippets("java", {
  s("sou", fmta("System.out.println(<>);", { i(1) })),
})

ls.add_snippets("cpp", {
  s("cin", fmt("cin >> {};", { i(1) })),
  s("cou", fmt("cout << {} << '\\n';", { i(1) })),

  s("plan", {
    t({
      "#include <bits/stdc++.h>",
      "using namespace std;",
      "",
      "void solve() {",
      "    "
    }),
    i(1, ""),
    t({
      "",
      "}",
      "",
      "int main() {",
      "    ios_base::sync_with_stdio(false);",
      "    cin.tie(nullptr);",
      "",
      "    int t; cin >> t;",
      "    while (t--) {",
      "        solve();",
      "    }",
      "}"
    }),
    i(0),
  }),
})

-- Context Helper: Only trigger certain snippets in math mode
local function in_mathzone()
  return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

local function math_i(trig, nodes)
  return s(
    { trig = trig, snippetType = "autosnippet", wordTrig = false },
    nodes,
    { condition = in_mathzone }
  )
end

-- LaTeX SNIPPETS
ls.add_snippets("tex", {
  -- mk: Inline Math
  s({ trig = "mk", snippetType = "autosnippet" },
    fmta([[\(<>\)<>]], { i(1), i(0) })
  ),
  -- dm: Display Math
  s({ trig = "dm", snippetType = "autosnippet" },
    fmta([[
\[
  <>
\]<>]], { i(1), i(0) })
  ),

  math_i("//", fmta("\\frac{<>}{<>}<>", { i(1), i(2), i(0) })),
  math_i("sc", t("^2 ")),
  math_i("cb", t("^3 ")),
  math_i("^^", fmta("^{<>}<>", { i(1), i(0) })),
  math_i("__", fmta("_{<>}<>", { i(1), i(0) })),
  math_i("bb", fmta("\\mathbb{<>}<>", { i(1), i(0) })),
  math_i("mc", fmta("\\mathcal{<>}<>", { i(1), i(0) })),
  math_i("ooo", t("\\infty ")),
  math_i("...", t("\\dots ")),
  math_i("·", t("\\cdot ")),
  math_i("limn", t("\\lim_{n\\to\\infty} ")),
  math_i("limx", t("\\lim_{x\\to\\infty} ")),
  math_i("qq", t("\\qquad ")),
  math_i("!=", t("\\neq ")),
  math_i(">=", t("\\geqslant ")),
  math_i("<=", t("\\leqslant ")),
  math_i("@a", t("\\alpha ")),
  math_i("@b", t("\\beta ")),
  math_i("@g", t("\\gamma ")),
  math_i("@d", t("\\delta ")),
  math_i("@e", t("\\varepsilon ")),
  math_i("@l", t("\\lambda ")),
  math_i("@p", t("\\varphi ")),
  -- Auto-subscript: a1 -> a_1
  s({ trig = "([a-zA-Z])(%d)", trigEngine = "pattern", snippetType = "autosnippet", wordTrig = false },
    f(function(_, snip)
      return snip.captures[1] .. "_" .. snip.captures[2]
    end),
    { condition = in_mathzone }
  ),
  -- Auto-subscript: a_12 -> a_{12}
  s({ trig = "([a-zA-Z])_(%d%d)", trigEngine = "pattern", snippetType = "autosnippet", wordTrig = false },
    f(function(_, snip)
      return snip.captures[1] .. "_{" .. snip.captures[2] .. "}"
    end),
    { condition = in_mathzone }
  ),
  -- Vector postfix: Auto-expands \w+,. or \w+., into \vec{\w+}
  s({ trig = "(%\\?[a-zA-Z]+)%,%.", trigEngine = "pattern", snippetType = "autosnippet", wordTrig = false },
    f(function(_, snip) return "\\vec{" .. snip.captures[1] .. "}" end),
    { condition = in_mathzone }
  ),
  s({ trig = "(%\\?[a-zA-Z]+)%.%,", trigEngine = "pattern", snippetType = "autosnippet", wordTrig = false },
    f(function(_, snip) return "\\vec{" .. snip.captures[1] .. "}" end),
    { condition = in_mathzone }
  ),
-- beg: Environment (Triggers only at the beginning of a line, mirrors name)
  s({ trig = "beg", snippetType = "autosnippet" },
    fmta([[
      \begin{<>}
          <>
      \end{<>}
    ]], { i(1), i(0), rep(1) }),
    { condition = line_begin }
  ),
-- gat: Environment (Triggers only at the beginning of a line)
  s({ trig = "bga", snippetType = "autosnippet" },
    fmta([[
      \begin{gather*}
          <>
      \end{gather*}
    ]], { i(0) }),
    { condition = line_begin }
  ),
})
