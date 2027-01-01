-- Setup file for development environment

if CwikiDevEnv then
  return
end

-- global test flags
CWIKI_TEST_SCAN_MARKS_FILE_COVERAGE = true

KNOWN_LUA_MODULES = {
  "cwiki",
  "cwiki.common",
  "cwiki.config",
  "cwiki.marks",
  "cwiki.stream",
  "cwiki.util",
  "cwiki.yaml",
}

function unload_cwiki_environment()
  CwikiGlobalState = nil
  for _,m in ipairs(KNOWN_LUA_MODULES) do
    package.loaded[m] = nil
  end
end

function reload_cwiki_environment()
  unload_cwiki_environment()
  vim.cmd.runtime("plugin/cwiki.lua")
  require("cwiki").setup{
    registered_wikis = {
      {
        name = "Example Wiki",
        path = "~/lua/cwiki/example",
      },
      {
        name = "Example Wiki 2",
        path = "~/lua/cwiki/example_2",
      },
    },
  }
end

if vim.env.CWIKI_DEV_ONLY then
  vim.opt.path:append{ "lua/cwiki/", "tests/", }
  return
end

vim.opt.runtimepath:prepend{ "~/lua/cwiki", }
vim.opt.path:append{ "lua/cwiki/", "tests/", }
vim.api.nvim_create_user_command("ReloadEnv", reload_cwiki_environment, { desc = "Reload dev environment", })
reload_cwiki_environment()

vim.keymap.set("n", "<Leader>ww", "<Plug>(CwikiSelectWiki)", { desc = "Select a wiki to open from the list of registered wikis" })

if vim.fn.exists(":PearTreeEnable") then
  vim.cmd([[
  augroup cwiki_dev_ft_cwiki
    autocmd!
    autocmd FileType cwiki let b:pear_tree_map_special_keys = 0
  augroup END]])
end

