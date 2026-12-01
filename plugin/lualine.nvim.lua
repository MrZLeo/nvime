vim.pack.add({ "https://github.com/nvim-lualine/lualine.nvim" })

-- Eviline config for lualine
-- Author: shadmansaleh
-- Credit: glepnir
local lualine = require("lualine")

local fallback_palettes = {
    dark = {
        bg = "#202328",
        fg = "#bbc2cf",
        grey = "#758094",
        yellow = "#ecbe7b",
        cyan = "#5dbbc1",
        green = "#98be65",
        orange = "#ff8800",
        violet = "#a9a1e1",
        magenta = "#c678dd",
        blue = "#51afef",
        red = "#ec5f67",
    },
    light = {
        bg = "#e8ebf0",
        fg = "#4b505b",
        grey = "#8790a0",
        yellow = "#be7e05",
        cyan = "#3a8b84",
        green = "#608e32",
        orange = "#be7e05",
        violet = "#8a5cc5",
        magenta = "#b05ccc",
        blue = "#5079be",
        red = "#d05858",
    },
}

local function get_edge_colors()
    if vim.g.colors_name ~= "edge" then
        return nil
    end

    local ok_cfg, configuration = pcall(vim.fn["edge#get_configuration"])
    if not ok_cfg or type(configuration) ~= "table" then
        return nil
    end

    local ok_pal, palette = pcall(
        vim.fn["edge#get_palette"],
        configuration.style,
        configuration.dim_foreground,
        configuration.colors_override
    )
    if not ok_pal or type(palette) ~= "table" then
        return nil
    end

    local bg = configuration.transparent_background == 2 and palette.none[1] or palette.bg_dim[1]
    return {
        bg = bg,
        fg = palette.fg[1],
        grey = palette.grey[1],
        yellow = palette.yellow[1],
        cyan = palette.cyan[1],
        green = palette.green[1],
        orange = palette.yellow[1],
        violet = palette.purple[1],
        magenta = palette.purple[1],
        blue = palette.blue[1],
        red = palette.red[1],
    }
end

local function get_colors()
    return get_edge_colors() or fallback_palettes[vim.o.background == "light" and "light" or "dark"]
end

local conditions = {
    buffer_not_empty = function()
        return vim.fn.empty(vim.fn.expand("%:t")) ~= 1
    end,
    hide_in_width = function()
        return vim.fn.winwidth(0) > 80
    end,
    check_git_workspace = function()
        local filepath = vim.fn.expand("%:p:h")
        local gitdir = vim.fn.finddir(".git", filepath .. ";")
        return gitdir and #gitdir > 0 and #gitdir < #filepath
    end,
    support_lsp = function()
        local buf_clients = vim.lsp.get_clients({ bufnr = vim.api.nvim_get_current_buf() })
        return #buf_clients > 0
    end,
}

local mode_labels = {
    n = "N",
    no = "N",
    nov = "N",
    noV = "N",
    ["no\22"] = "N",
    niI = "N",
    niR = "N",
    niV = "N",
    nt = "N",
    ntT = "N",
    i = "I",
    ic = "I",
    ix = "I",
    v = "V",
    vs = "V",
    V = "VL",
    Vs = "VL",
    ["\22"] = "VB",
    ["\22s"] = "VB",
    s = "S",
    S = "SL",
    ["\19"] = "SB",
    R = "R",
    Rc = "R",
    Rx = "R",
    Rv = "VR",
    Rvc = "VR",
    Rvx = "VR",
    c = "C",
    cv = "EX",
    ce = "EX",
    r = "P",
    rm = "M",
    ["r?"] = "?",
    ["!"] = "SH",
    t = "T",
}

local function build_config()
    local colors = get_colors()
    local mode_colors = {
        N = colors.red,
        I = colors.green,
        V = colors.yellow,
        VL = colors.blue,
        VB = colors.blue,
        C = colors.magenta,
        S = colors.orange,
        SL = colors.orange,
        SB = colors.orange,
        R = colors.violet,
        VR = colors.violet,
        EX = colors.red,
        P = colors.cyan,
        M = colors.cyan,
        ["?"] = colors.cyan,
        SH = colors.red,
        T = colors.red,
    }

    -- Config
    local config = {
        options = {
            -- Disable sections and component separators
            component_separators = "",
            section_separators = "",
            theme = {
                -- We are going to use lualine_c and lualine_x as left and
                -- right section. Both are highlighted by c theme. So we
                -- are just setting default looks of statusline
                normal = { c = { fg = colors.fg, bg = colors.bg } },
                inactive = { c = { fg = colors.grey, bg = colors.bg } },
            },
        },
        sections = {
            -- these are to remove the defaults
            lualine_a = {},
            lualine_b = {},
            lualine_y = {},
            lualine_z = {},
            -- These will be filled later
            lualine_c = {},
            lualine_x = {},
        },
        inactive_sections = {
            -- these are to remove the defaults
            lualine_a = {},
            lualine_b = {},
            lualine_y = {},
            lualine_z = {},
            lualine_c = {},
            lualine_x = {},
        },
    }

    -- Inserts a component in lualine_c at left section
    local function ins_left(component)
        table.insert(config.sections.lualine_c, component)
    end

    -- Inserts a component in lualine_x at right section
    local function ins_right(component)
        table.insert(config.sections.lualine_x, component)
    end

    ins_left({
        function()
            return "▊"
        end,
        color = { fg = colors.blue }, -- Sets highlighting of component
        padding = { left = 0, right = 1 }, -- We don't need space before this
    })

    ins_left({
        -- mode component
        function()
            local mode = vim.api.nvim_get_mode().mode
            return mode_labels[mode] or mode:upper()
        end,
        color = function()
            -- auto change color according to neovim's mode
            local label = mode_labels[vim.api.nvim_get_mode().mode]
            return { fg = mode_colors[label] or colors.fg, gui = "bold" }
        end,
        padding = { right = 1 },
    })

    ins_left({
        -- filesize component
        "filesize",
        cond = conditions.buffer_not_empty,
    })

    ins_left({
        "filename",
        cond = conditions.buffer_not_empty,
        color = { fg = colors.magenta, gui = "bold" },
    })

    ins_left({
        "filetype",
        cond = conditions.buffer_not_empty,
        color = { fg = colors.cyan },
    })

    ins_left({
        "diagnostics",
        sources = { "nvim_diagnostic", "coc" },
        symbols = { error = " ", warn = " ", info = " ", hint = "✦ " },
        diagnostics_color = {
            error = { fg = colors.red },
            warn = { fg = colors.yellow },
            info = { fg = colors.blue },
            hint = { fg = colors.green },
        },
    })

    -- Insert mid section. You can make any number of sections in neovim :)
    -- for lualine it's any number greater then 2
    ins_left({
        function()
            return "%="
        end,
    })

    ins_left({
        -- Lsp server name .
        function()
            local msg = "No Active Lsp"
            local buf_ft = vim.bo.filetype
            local clients = vim.lsp.get_clients()
            if next(clients) == nil then
                return msg
            end
            for _, client in ipairs(clients) do
                local filetypes = client.config.filetypes
                if filetypes and vim.fn.index(filetypes, buf_ft) ~= -1 then
                    return client.name
                end
            end
            return msg
        end,
        cond = conditions.support_lsp,
        icon = " LSP:",
        color = { fg = colors.fg, gui = "bold" },
    })

    -- Add components to right sections
    ins_right({
        "progress",
        color = { fg = colors.fg, gui = "bold" },
    })

    ins_right({
        "o:encoding", -- option component same as &encoding in viml
        fmt = string.upper, -- I'm not sure why it's upper case either ;)
        cond = conditions.hide_in_width,
        color = { fg = colors.green, gui = "bold" },
    })

    ins_right({
        "branch",
        icon = "",
        cond = conditions.check_git_workspace,
        color = { fg = colors.violet, gui = "bold" },
    })

    ins_right({
        "diff",
        -- Is it me or the symbol for modified us really weird
        symbols = { added = " ", modified = "󱗜 ", removed = " " },
        diff_color = {
            added = { fg = colors.green },
            modified = { fg = colors.orange },
            removed = { fg = colors.red },
        },
        cond = conditions.hide_in_width,
    })

    ins_right({
        function()
            return "▊"
        end,
        color = { fg = colors.blue },
        padding = { left = 1 },
    })

    return config
end

local function setup_lualine()
    lualine.setup(build_config())
end

-- Now don't forget to initialize lualine
setup_lualine()

local group = vim.api.nvim_create_augroup("nvime_lualine_theme", { clear = true })
vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = setup_lualine,
})
vim.api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = "background",
    callback = setup_lualine,
})
