vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(event)
        local plugin = event.data
        if plugin.kind == "delete" then
            return
        end

        if plugin.spec.name == "LuaSnip" then
            local result = vim.system({ "make", "install_jsregexp" }, { cwd = plugin.path, text = true }):wait()
            if result.code ~= 0 then
                vim.notify("LuaSnip jsregexp build failed: " .. (result.stderr or ""), vim.log.levels.WARN)
            end
        elseif plugin.spec.name == "nvim-treesitter" and plugin.kind == "update" then
            if not plugin.active then
                vim.cmd.packadd("nvim-treesitter")
            end
            vim.cmd.TSUpdate()
        end
    end,
})

vim.pack.add({
    "https://github.com/windwp/nvim-autopairs.git",
    "https://github.com/NvChad/nvim-colorizer.lua.git",
    { src = "https://github.com/catppuccin/nvim.git", name = "catppuccin" },
    "https://github.com/hrsh7th/nvim-cmp.git",
    "https://github.com/hrsh7th/cmp-path.git",
    "https://github.com/saadparwaiz1/cmp_luasnip.git",
    "https://github.com/hrsh7th/cmp-nvim-lsp.git",
    "https://github.com/hrsh7th/cmp-buffer.git",
    "https://github.com/L3MON4D3/LuaSnip.git",
    "https://github.com/neovim/nvim-lspconfig.git",
    "https://github.com/rhysd/vim-clang-format.git",
    { src = "https://github.com/nvim-treesitter/nvim-treesitter.git", version = "main" },
})

vim.api.nvim_create_autocmd("BufWritePost", {
    group = vim.api.nvim_create_augroup("UserPluginUpdates", { clear = true }),
    pattern = vim.fn.stdpath("config") .. "/lua/user/plugins.lua",
    desc = "Review plugin updates after saving the plugin list",
    callback = function()
        vim.pack.update()
    end,
})
