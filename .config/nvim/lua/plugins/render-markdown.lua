--@module 'lazy'
--@type LazySpec
--
-- Renders Markdown in Markdown files and in Python docstrings, where it is
-- injected by after/queries/python/injections.scm.
-- Rendering shows in normal mode; the cursor line and insert mode show raw text.
return {
  'MeanderingProgrammer/render-markdown.nvim',
  ft = { 'markdown', 'python' },
  dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
  ---@module 'render-markdown'
  ---@type render.md.UserConfig
  opts = {
    file_types = { 'markdown', 'python' },
    heading = {
      -- default icons are Nerd Font glyphs
      icons = not vim.g.have_nerd_font and { '◉ ', '◎ ', '○ ', '✸ ', '✿ ', '· ' } or nil,
    },
    code = {
      language_icon = vim.g.have_nerd_font,
    },
    -- Inside source code keep the rendering light: no gutter signs, and heading
    -- backgrounds only as wide as the heading text.
    overrides = {
      filetype = {
        python = {
          sign = { enabled = false },
          heading = { width = 'block', right_pad = 1 },
          code = { width = 'block', right_pad = 1 },
          dash = { width = 80 },
        },
      },
    },
  },
}
-- vim: ts=2 sts=2 sw=2 et
