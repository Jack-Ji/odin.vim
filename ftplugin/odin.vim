if exists('b:did_odin_format_on_save')
  finish
endif
let b:did_odin_format_on_save = 1

function! s:FormatOnSave() abort
  if !executable('odinfmt')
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
    let l:errors = filereadable(l:error_file) ? readfile(l:error_file) : []
  finally
    let &shellredir = l:saved_shellredir
    call delete(l:error_file)
  endtry

  if l:shell_error != 0 || !empty(l:errors) || empty(l:formatted) || l:formatted ==# l:original
    return
  endif

  let l:view = winsaveview()
  call setline(1, empty(l:formatted) ? [''] : l:formatted)

  let l:last_line = max([len(l:formatted), 1])
  if l:last_line < line('$')
    execute 'silent keepjumps ' . (l:last_line + 1) . ',$delete _'
  endif

  call winrestview(l:view)
endfunction

augroup odin_format_on_save
  autocmd! BufWritePre <buffer>
  autocmd BufWritePre <buffer> call <SID>FormatOnSave()
augroup END

let b:undo_ftplugin = 'autocmd! odin_format_on_save BufWritePre <buffer>'
