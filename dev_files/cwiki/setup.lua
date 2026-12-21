-- Setup file for development environment

if CwikiDevEnv then
  return
end

function unload_cwiki_environment()
  CwikiGlobalState = nil
end

function reload_cwiki_environment()
  unload_cwiki_environment()
  require("cwiki").setup{
    registered_wikis = {
      {
        name = "Example Wiki",
        path = "~/lua/cwiki/example",
      },
    },
  }
end

function init_dev_environment()
  local d = {}

  d.runtimepath = vim.o.runtimepath
  vim.opt.runtimepath:prepend{ "~/lua/cwiki", }

  d.path = vim.o.path
  vim.opt.path:append{ "lua/cwiki/", "tests/", }

  vim.api.nvim_create_user_command("ReloadModule", function (opts)
    package.loaded[opts.args] = nil
  end, { nargs = 1, desc = "Reload the received module" })

  vim.api.nvim_create_user_command("ReloadPlugin", function () vim.cmd.runtime("plugin/cwiki.lua") end, { desc = "Reload cwik plugin", })
  vim.api.nvim_create_user_command("ReloadEnv", reload_cwiki_environment, { desc = "Reload deve environment", })
  vim.api.nvim_create_user_command("DestroyEnv", global_warming, { desc = "Destroy the development environment", })

  -- vim.api.nvim_create_user_command("Repl", function ()
  --   vim.cmd.execute("keepalt new term://./repl")
  -- end, { desc = "Open the lua repl" })

  -- vim.api.nvim_create_user_command("RunTest", ...)

  vim.cmd.ReloadPlugin()
  vim.cmd.ReloadEnv()

  -- vim.cmd.highlight("CwikiTestPassed", ...)
  -- vim.cmd.highlight("CwikiTestFailed", ...)

  d.destroy = global_warming

  CwikiDevEnv = {}
  CwikiDevEnv.restore = d
end

function global_warming()
  local d = CwikiDevEnv.restore
  CwikiDevEnv = nil

  vim.o.runtimepath = d.runtimepath
  vim.o.path = d.path

  unload_cwiki_environment()

  vim.api.nvim_del_user_command("ReloadModule")
  vim.api.nvim_del_user_command("ReloadPlugin")
  vim.api.nvim_del_user_command("ReloadEnv")
  vim.api.nvim_del_user_command("DestroyEnv")
end

init_dev_environment()

