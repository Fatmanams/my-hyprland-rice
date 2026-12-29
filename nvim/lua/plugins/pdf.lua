-- PDF viewer (rohit746/pdf-view.nvim); requires mutool (MuPDF) for rendering.
return {
  {
    "rohit746/pdf-view.nvim",
    tag = "v0.8.0",
    lazy = false, -- BufReadCmd must exist before CLI PDF args load
    opts = {
      continuous = true,
    },
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_pdfview_tex", { clear = true }),
        pattern = "tex",
        callback = function(ev)
          vim.keymap.set("n", "<localleader>p", "<cmd>PdfViewForward<cr>", {
            buffer = ev.buf,
            desc = "PDF Forward Search",
            silent = true,
          })
        end,
      })
    end,
  },
}
