-- [[ Dedented Tree-sitter injections ]]
--
-- Adds support for a custom `(#set! injection.dedent)` key in injection
-- queries. With it, every line of the injected region after the first one has
-- the region's common indentation removed before it is handed to the injected
-- parser, the way `inspect.cleandoc` treats a Python docstring.
--
-- Why: a function docstring is indented, and Markdown treats any line indented
-- by 4+ spaces as an indented code block, so headings and lists inside it would
-- never be parsed as such. A query can only hand over one range per node, so
-- the per-line split happens here instead.
--
-- This wraps a private Neovim function (LanguageTree:_get_injection, same in
-- 0.11 and 0.12).
-- If a future Neovim renames it, this module does nothing and the injection
-- still works, only without the dedent.

local M = {}

---@param source integer|string
---@param first integer 0-based row
---@param last integer 0-based row
---@return string[]
local function get_lines(source, first, last)
  if type(source) == 'number' then return vim.api.nvim_buf_get_lines(source, first, last + 1, false) end
  local all = vim.split(source, '\n', { plain = true })
  return { unpack(all, first + 1, last + 1) }
end

--- Split each range into one range per line, skipping the common indentation
--- of every line after the region's first one.
---@param source integer|string
---@param ranges Range6[]
---@return Range6[]
function M.dedent_ranges(source, ranges)
  local first, last = ranges[1][1], ranges[#ranges][4]
  if first == last then return ranges end

  local lines = get_lines(source, first, last)
  local function line(row) return lines[row - first + 1] or '' end
  local last_col = ranges[#ranges][5]

  -- Smallest indentation among non-blank lines after the first one. On the
  -- last row only the text inside the region counts (not the closing quotes).
  local indent
  for row = first + 1, last do
    local text = row == last and line(row):sub(1, last_col) or line(row)
    local ws = #text:match '^%s*'
    if ws < #text then indent = math.min(indent or ws, ws) end
  end
  if not indent or indent == 0 then return ranges end

  -- Byte offset at the start of each row.
  local row_byte = { [first] = ranges[1][3] - ranges[1][2] }
  for row = first + 1, last do
    row_byte[row] = row_byte[row - 1] + #line(row - 1) + 1
  end

  local result = {} ---@type Range6[]
  for _, range in ipairs(ranges) do
    local srow, scol, _, erow, ecol, _ = unpack(range)
    for row = srow, erow do
      local col = row == srow and scol or 0
      if row > first then
        -- Skip indentation, but never past the line's own leading whitespace.
        local ws = #line(row):match '^%s*'
        col = math.max(col, math.min(indent, ws))
      end
      local end_row, end_col = row + 1, 0
      if row == erow then
        end_row, end_col = erow, ecol
        col = math.min(col, ecol)
      end
      if end_row ~= row or end_col > col then
        result[#result + 1] = { row, col, row_byte[row] + col, end_row, end_col, row_byte[end_row] + end_col }
      end
    end
  end
  return #result > 0 and result or ranges
end

function M.setup()
  local ok, LanguageTree = pcall(require, 'vim.treesitter.languagetree')
  local get_injection = ok and LanguageTree._get_injection
  if type(get_injection) ~= 'function' or M._installed then return end
  M._installed = true

  ---@diagnostic disable-next-line: duplicate-set-field
  function LanguageTree:_get_injection(match, metadata)
    local lang, combined, ranges = get_injection(self, match, metadata)
    if metadata['injection.dedent'] ~= nil and #ranges > 0 then ranges = M.dedent_ranges(self._source, ranges) end
    return lang, combined, ranges
  end
end

return M
-- vim: ts=2 sts=2 sw=2 et
