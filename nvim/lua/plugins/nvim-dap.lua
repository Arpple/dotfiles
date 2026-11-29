-- extends LazyVim's dap.core extra
local function get_args(config)
  local args = type(config.args) == "function" and (config.args() or {}) or config.args or {}
  local args_str = type(args) == "table" and table.concat(args, " ") or args
  config = vim.deepcopy(config)
  config.args = function()
    return require("dap.utils").splitstr(vim.fn.expand(vim.fn.input("Run with args: ", args_str)))
  end
  return config
end

return {
  "mfussenegger/nvim-dap",
  keys = {
    { "<leader>dd", function() require("dap").continue({ before = get_args }) end, desc = "Debug Run" },
    { "<leader>dq", function() require("dap").terminate() end, desc = "Quit" },
  },
}
