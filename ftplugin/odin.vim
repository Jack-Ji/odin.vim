if exists('b:did_odin_fmt')
  finish
endif
let b:did_odin_fmt = 1

function! s:EchoError(lines) abort
  echohl ErrorMsg
  for l:line in a:lines
    echomsg 'OdinFmt: ' . l:line
  endfor
  echohl None
endfunction

function! s:FormatBuffer() abort
  if !&modifiable
    call s:EchoError(['buffer is not modifiable'])
    return
  endif

  if !executable('odinfmt')
    call s:EchoError(['odinfmt is not executable'])
    return
  endif

  let l:original = getline(1, '$')
  let l:error_file = tempname()
  let l:saved_shellredir = &shellredir
  try
    " Prevent systemlist() from merging stderr into the formatted output.
    let &shellredir = '>%s'
    let l:command = printf('odinfmt -stdin 2>%s', shellescape(l:error_file))
    let l:formatted = systemlist(l:command, join(l:original, "\n") . "\n")
    let l:shell_error = v:shell_error
    let l:errors = filereadable(l:error_file) ? filter(readfile(l:error_file), '!empty(v:val)') : []
  finally
    let &shellredir = l:saved_shellredir
    call delete(l:error_file)
  endtry

  if l:shell_error != 0 || !empty(l:errors)
    if !empty(l:errors)
      call s:EchoError(l:errors)
    else
      call s:EchoError(['odinfmt failed with exit code ' . l:shell_error])
    endif
    return
  endif

  if empty(l:formatted) || l:formatted ==# l:original
    return
  endif

  let l:view = winsaveview()
  call setline(1, l:formatted)

  let l:last_line = len(l:formatted)
  if l:last_line < line('$')
    execute 'silent keepjumps ' . (l:last_line + 1) . ',$delete _'
  endif

  call winrestview(l:view)
endfunction

command! -buffer -bar -nargs=0 OdinFmt call <SID>FormatBuffer()

let s:undo = 'silent! delcommand OdinFmt | unlet! b:did_odin_fmt'
if exists('b:undo_ftplugin')
  let b:undo_ftplugin .= ' | ' . s:undo
else
  let b:undo_ftplugin = s:undo
endif
