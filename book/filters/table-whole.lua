-- SPDX-License-Identifier: MIT
-- PDF form only: every table stays whole on one page. A table is set as one box (a tabular, not a
-- longtable), so it cannot break; when it does not fit into the rest of a page it moves to the next page.
-- A table taller than a whole page stops the rendering with an error that says so: such a table must be
-- divided in the source.
-- The checksums, file names and paths inside a table are made breakable here (the filter long-hex.lua does not see the
-- cells, because the table is written to LaTeX by this filter).

local function hex(el)
  -- a checksum, a file name or a path in a narrow cell may break at any character, so that it does not run
  -- into the next column
  if el.text:match("^[%w%.%+%-_/:=]+$") and #el.text >= 12 then
    return pandoc.RawInline("latex", "\\texttt{\\seqsplit{" .. el.text:gsub("_", "\\_") .. "}}")
  end
end

local function plain(s)  -- literal search and replacement
  return (s:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

function Table(el)
  if not FORMAT:match("latex") then return nil end
  el = el:walk({ Code = hex })
  local t = pandoc.write(pandoc.Pandoc({ el }), "latex")
  -- a caption and the repeated head of a longtable have no place in a table that does not break
  t = t:gsub("\\caption%b{}\\tabularnewline\n", "")
  if t:find("\\endfirsthead", 1, true) then
    t = t:gsub("\\endfirsthead\n.-\\endhead\n", "")
  else
    t = t:gsub("\\endhead\n", "")
  end
  local foot = "\\bottomrule\\noalign{}\n\\endlastfoot\n"
  if not t:find(foot, 1, true) then
    error("table-whole.lua: unexpected LaTeX for a table:\n" .. t)
  end
  t = t:gsub(plain(foot), "")
  t = t:gsub("\\end{longtable}", "\\bottomrule\\noalign{}\n\\end{tabular}")
  t = t:gsub("\\begin{longtable}%[%]", "\\begin{tabular}")
  if t:find("longtable", 1, true) then
    error("table-whole.lua: a longtable remained:\n" .. t)
  end
  local raw = "\\par\\medskip\\setbox\\confostable=\\vbox{\\noindent " .. t .. "}%\n" ..
    "\\ifdim\\dimexpr\\ht\\confostable+\\dp\\confostable\\relax>\\textheight " ..
    "\\errmessage{ConfOS: a table is taller than one page; divide it in the source}\\fi\n" ..
    "\\noindent\\box\\confostable\\par\\medskip\n"
  return pandoc.RawBlock("latex", raw)
end
