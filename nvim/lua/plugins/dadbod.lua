return {
  "kristijanhusak/vim-dadbod-ui",
  dependencies = {
    { "tpope/vim-dadbod", lazy = true },
    { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
  },
  cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
  keys = { { "<leader>D", "<cmd>DBUIToggle<cr>", desc = "Toggle DB UI" } },
  init = function()
    vim.g.db_ui_use_nerd_fonts = 1
    vim.g.db_ui_execute_on_save = 0
    local url = os.getenv("MYSQL_URL")
    vim.g.dbs = url and { { name = "mysql_docker", url = url } } or {}
  end,
}
