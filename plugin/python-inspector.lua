-- Auto-load the plugin when Neovim starts
if vim.g.loaded_python_inspector then
    return
end
vim.g.loaded_python_inspector = 1

-- Only load for Python files or when explicitly called
vim.api.nvim_create_autocmd("FileType", {
    pattern = "python",
    callback = function()
        require("python-inspector")
    end,
})
