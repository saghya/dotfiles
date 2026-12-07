local treesitter = require("nvim-treesitter")
vim.treesitter.language.register("bash", { "bash", "sh" })

local function start_highlighting(buf)
    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
    if lang and vim.treesitter.language.add(lang) then
        vim.treesitter.start(buf, lang)
        vim.bo[buf].syntax = "ON"
    end
end

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
    callback = function(event)
        start_highlighting(event.buf)
    end,
})

local parsers = { "c", "cpp", "python", "bash" }
local installed = treesitter.get_installed()
local missing = vim.tbl_filter(function(lang)
    return not vim.tbl_contains(installed, lang)
end, parsers)

if #missing > 0 then
    treesitter.install(missing):await(function(err)
        vim.schedule(function()
            if err then
                vim.notify("Tree-sitter parser installation failed: " .. tostring(err), vim.log.levels.ERROR)
                return
            end
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if vim.api.nvim_buf_is_loaded(buf) then
                    local lang = vim.treesitter.language.get_lang(vim.bo[buf].filetype)
                    if vim.tbl_contains(missing, lang) then
                        start_highlighting(buf)
                    end
                end
            end
        end)
    end)
end
