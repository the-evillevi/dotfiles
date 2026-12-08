;; extends

; Markdown inside triple-quoted strings used as statements: module, class and
; function docstrings, plus bare """...""" / '''...''' blocks.
;
; `injection.dedent` is not a built-in key: it is handled by
; lua/config/treesitter-dedent.lua, which strips the docstring's common
; indentation so Markdown does not read every indented line as a code block.
(expression_statement
  (string
    (string_start) @_start
    (string_content) @injection.content)
  (#lua-match? @_start "^[rRuU]?[\"'][\"'][\"']$")
  (#set! injection.language "markdown")
  (#set! injection.dedent))
