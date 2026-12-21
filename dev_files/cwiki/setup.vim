" Setup file for testing, possibly containg system specific configuration
" so is not distributed

if exists("g:cwiki_setup_done")
  finish
endif

function! s:reload_cwiki_environment()
  lua <<
  if CwikiGlobalState then
    CwikiGlobalState = nil
  end
  require "cwiki".setup{
    registered_wikis = {
      {
        name = "Example Wiki",
        path = "~/lua/cwiki/example/",
      },
    },
  }
.
endfunction

function! s:unload_cwiki_environment()
  lua <<
  CwikiGlobalState = nil
.
endfunction

function! s:init_env()
  let d = {}

  let d.runtimepath = &runtimepath
  let &runtimepath = '~/lua/cwiki,' .. &runtimepath

  let d.path = &path
  let &path = &path .. ',lua/cwiki/,tests/'

  command! -nargs=1 ReloadModule lua package.loaded[<q-args>] = nil
  command! DeinitEnv call g:cwiki_setup_restore.deinit()
  command! Repl execute "keepalt new term://./repl"
  command! -nargs=? -complete=custom,<SID>run_tests_complete RunTests call <SID>run_tests(<q-args>)
  command! ReloadPlugin runtime plugin/cwiki.lua
  command! ReloadEnv call <SID>reload_cwiki_environment()

  ReloadPlugin
  ReloadEn

  highlight CwikiTestPassed ctermfg=green guifg=green
  highlight CwikiTestFailed ctermfg=red guifg=red

  let d.deinit = function("s:deinit_env")

  let g:cwiki_setup_restore = d
  let g:cwiki_setup_done = 1
endfunction

let g:run_test_bufnr = 0
let g:run_test_winid = 0

function! s:run_tests(opts) abort
  if g:run_test_bufnr == 0
    keepalt new +set\ bt=nofile Cwiki Tests
    setlocal nonumber norelativenumber
    syntax match CwikiTestPassed /[1-9]\d*\sPASSED/
    syntax match CwikiTestFailed /[1-9]\d*\sFAILED/
    let g:run_test_bufnr = bufnr()
    let g:run_test_winid = win_getid()
  elseif win_gotoid(g:run_test_winid)
    setlocal modifiable
    silent %delete _
  else
    split
    execute "edit" "#"..g:run_test_bufnr
    let g:run_test_winid = win_getid()
    setlocal modifiable
    silent %delete _
  endif

  silent execute "read" "!lua" "tests/run_tests.lua" a:opts
  normal go"_dd
  %retab
  setlocal nomodifiable nomodified
  wincmd p
endfunction

function! s:run_tests_complete(_,__,___) abort
  return "-h\n--help\n--no-debug\n--no-dummy\n--trace"
endfunction

function! s:deinit_env() dict
  let &runtimepath = self.runtimepath
  let &path = self.path

  delcommand ReloadModule
  delcommand DeinitEnv
  delcommand Repl

  highlight clear CwikiTestPassed
  highlight clear CwikiTestFailed

  unlet g:cwiki_setup_restore
  unlet g:cwiki_setup_done
  unlet g:run_test_bufnr
  unlet g:run_test_winid
endfunction

call s:init_env()
