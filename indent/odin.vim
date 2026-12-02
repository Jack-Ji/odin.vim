if exists("b:did_indent")
  finish
endif
let b:did_indent = 1

setlocal nosmartindent
setlocal nolisp
setlocal autoindent

setlocal indentexpr=GetOdinIndent(v:lnum)
setlocal indentkeys=!^F,o,O,0=case,0},0),0]

if exists("*GetOdinIndent")
  finish
endif

function! s:SyntaxName(lnum, col)
  return synIDattr(synID(a:lnum, a:col, 1), 'name')
endfunction

function! s:FirstTextColumn(lnum)
  let col = match(getline(a:lnum), '\S') + 1
  return col > 0 ? col : 1
endfunction

function! s:IsCommentOnly(lnum)
  return s:SyntaxName(a:lnum, s:FirstTextColumn(a:lnum)) =~# 'Comment$'
endfunction

function! s:IsIgnoredSyntax()
  return s:SyntaxName(line('.'), col('.')) =~# '\%(Comment\|String\|Character\)$'
endfunction

" Multiline string contents and delimiters are semantically indented. Preserve
" what the user wrote instead of treating brackets inside them as code.
function! s:InsideMultilineString(lnum)
  let name = s:SyntaxName(a:lnum, s:FirstTextColumn(a:lnum))
  if name !~# '^odin\%(RawString\|String\)$'
    return 0
  endif

  let prev = a:lnum - 1
  if prev == 0
    return 0
  endif

  let prevcol = max([strlen(getline(prev)), 1])
  return s:SyntaxName(prev, prevcol) ==# name
endfunction

function! s:MatchingOpenIndent(lnum)
  let line = getline(a:lnum)
  let closecol = match(line, '^\s*\zs[)}\]]') + 1
  if closecol == 0
    return -1
  endif

  let close = strpart(line, closecol - 1, 1)
  let patterns = {
        \ ')': ['(', ')'],
        \ ']': ['\[', '\]'],
        \ '}': ['{', '}'],
        \ }
  let save_cursor = getcurpos()
  call cursor(a:lnum, closecol)
  let skip = expand('<SID>') . 'IsIgnoredSyntax()'
  let openpos = searchpairpos(patterns[close][0], '', patterns[close][1], 'bnW', skip)
  call setpos('.', save_cursor)

  return openpos[0] > 0 ? indent(openpos[0]) : -1
endfunction

function! GetOdinIndent(lnum)
  if s:InsideMultilineString(a:lnum)
    return -1
  endif

  let matching_indent = s:MatchingOpenIndent(a:lnum)
  if matching_indent >= 0
    return matching_indent
  endif

  let prev = prevnonblank(a:lnum-1)
  while prev > 0 && s:IsCommentOnly(prev)
    let prev = prevnonblank(prev-1)
  endwhile

  if prev == 0
    return 0
  endif

  " Ignore trailing comments when looking for an opening delimiter. Odin's
  " case labels include both `case:` (default) and `case expression:`.
  let prevline = substitute(getline(prev), '\s*\%(//\|#!\|/\*\).*$', '', '')
  let line = getline(a:lnum)
  let previous_opens = prevline =~# '[({\[]\s*$'
  let previous_case = prevline =~# '^\s*case\%(\s.*\)\=:'

  let ind = indent(prev)
  if previous_opens || previous_case
    let ind += shiftwidth()
  endif

  " A new case aligns with the previous case, not its body. The first case
  " already received its indentation from the switch's opening brace.
  if line =~# '^\s*case\%(\s.*\)\=:' && !previous_opens
    let ind -= shiftwidth()
  endif

  " Fallback for an unmatched closing delimiter.
  if line =~# '^\s*[)}\]]'
    let ind -= shiftwidth()
  endif

  return max([ind, 0])
endfunction
