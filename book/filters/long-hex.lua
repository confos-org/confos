-- SPDX-License-Identifier: MIT
-- PDF form only: a checksum written as inline code (a run of 32 or more hexadecimal digits) may break at any
-- place, so that it does not run past the margin of a page or of a table cell.
function Code(el)
  if FORMAT:match("latex") and el.text:match("^[0-9a-f]+$") and #el.text >= 32 then
    return pandoc.RawInline("latex", "\\texttt{\\seqsplit{" .. el.text .. "}}")
  end
end
