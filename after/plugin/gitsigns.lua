local plugin = require("jaglyser.plugin")
local gitsigns = plugin.require("gitsigns", "gitsigns")
if not gitsigns then
    return
end

local function on_attach(bufnr)
    local function map(mode, l, r, desc)
        vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
    end

    -- Navigation (fall back to the builtin ]c/[c in diff mode)
    map("n", "]c", function()
        if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
        else
            gitsigns.nav_hunk("next")
        end
    end, "Next hunk")
    map("n", "[c", function()
        if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
        else
            gitsigns.nav_hunk("prev")
        end
    end, "Previous hunk")

    -- Actions
    map("n", "<leader>hs", gitsigns.stage_hunk, "Stage hunk")
    map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
    map("v", "<leader>hs", function()
        gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Stage selected lines")
    map("v", "<leader>hr", function()
        gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end, "Reset selected lines")
    map("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer")
    map("n", "<leader>hR", gitsigns.reset_buffer, "Reset buffer")
    map("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk")
    map("n", "<leader>hi", gitsigns.preview_hunk_inline, "Preview hunk inline")
    map("n", "<leader>hb", function()
        gitsigns.blame_line({ full = true })
    end, "Blame line")
    map("n", "<leader>hd", gitsigns.diffthis, "Diff against index")

    -- Toggles
    map("n", "<leader>tb", gitsigns.toggle_current_line_blame, "Toggle line blame")
    map("n", "<leader>tw", gitsigns.toggle_word_diff, "Toggle word diff")

    -- Text object
    map({ "o", "x" }, "ih", gitsigns.select_hunk, "Select hunk")
end

-- Match the CodeDiff backgrounds (see after/plugin/codediff.lua)
local function gitsigns_nightowl()
    local insert = "#12301f"
    local delete = "#3a1f25"

    -- Line backgrounds: preview_hunk, preview_hunk_inline, linehl
    vim.api.nvim_set_hl(0, "GitSignsAddPreview", { bg = insert })
    vim.api.nvim_set_hl(0, "GitSignsDeletePreview", { bg = delete })
    vim.api.nvim_set_hl(0, "GitSignsDeleteVirtLn", { bg = delete })
    vim.api.nvim_set_hl(0, "GitSignsAddLn", { bg = insert })

    -- Word diff regions
    vim.api.nvim_set_hl(0, "GitSignsAddInline", { bg = insert })
    vim.api.nvim_set_hl(0, "GitSignsDeleteInline", { bg = delete })
end

gitsigns_nightowl()

vim.api.nvim_create_autocmd("ColorScheme", {
    pattern = "night-owl",
    callback = gitsigns_nightowl,
})

plugin.safe_setup("gitsigns", function()
    gitsigns.setup({
        on_attach = on_attach,
    })
end)
