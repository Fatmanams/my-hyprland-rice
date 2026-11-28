-- octo.lua: use fzf-lua as octo's picker (the extra defaults to telescope, which isn't installed).
return {
  "pwntester/octo.nvim",
  opts = {
    picker = "fzf-lua",
    suppress_missing_scope = { projects_v2 = true }, -- silences the read:project warning
  },
}
