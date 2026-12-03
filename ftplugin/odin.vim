if exists('b:did_odin_format_on_save')
  finish
endif
let b:did_odin_format_on_save = 1

function! s:FormatOnSave() abort
  if !executable('odinfmt')
    return
  endif

  let l:original = getline(1, '$')
  let l:formatted = systemlist('odinfmt -stdin', join(l:original, "\n") . "\n")
  if v:shell_error != 0 || l:formatted ==# l:original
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
