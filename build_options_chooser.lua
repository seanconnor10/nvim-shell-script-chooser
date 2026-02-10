local const floatterm = require("nvchad.term")

-- Lego Brick: 
local const banner = {
    "         ▒ Build ▒ Options ▒          ",
    ""
}

local const runCommandsBuffer = vim.api.nvim_create_buf(false, true)

local const runCommandWindowOptions = {
    relative = "editor",
    width = 40,
    height = 20,
    row = 12,
    col = 8,
    border = "rounded",
    style = "minimal",
}

vim.api.nvim_buf_set_name  (runCommandsBuffer, "Run Shell Scripts :)")
vim.api.nvim_buf_set_option(runCommandsBuffer, "modifiable", true)
vim.api.nvim_buf_set_option(runCommandsBuffer, "buftype", "nofile")
vim.api.nvim_buf_set_option(runCommandsBuffer, "bufhidden", "hide")
vim.api.nvim_buf_set_option(runCommandsBuffer, "swapfile", false)

-- Disable insert and append keymaps
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "i", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "a", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "I", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "A", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-i>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-a>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-I>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-A>", "", { noremap = true, silent = true })
-- Disable undo / redo
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "u", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "r", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "u", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "R", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-u>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-R>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-u>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<A-R>", "", { noremap = true, silent = true })
-- Disable others
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "s", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "S", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "v", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "V", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<Up>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<Down>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<Left>", "", { noremap = true, silent = true })
vim.api.nvim_buf_set_keymap(runCommandsBuffer, "n", "<Right>", "", { noremap = true, silent = true })


-- Vars 'global' to the plugin
local runCommandsWindow = nil
local workingDir = ""
local workingDirShellFilenames = {}
local runCommandsText = {}
local keyboardSelectionIndex = 1
local const firstOptionLineOffset = #banner

local function resetHighlights()
    -- Clear highlights
    vim.api.nvim_buf_clear_namespace(runCommandsBuffer, -1, 0, -1)

    -- Highlight selected option
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "MoreMsg", firstOptionLineOffset + keyboardSelectionIndex - 1, 0, -1)

    -- Banner highlights ---------
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "Directory", 0, 6, 12) -- left lego
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "DevIconMustache", 0, 12, 16) -- first wall
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "St_ReplaceModeSep", 0, 15, 22) -- 'build'
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "DevIconMustache", 0, 22, 24) -- wall
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "St_ReplaceModeSep", 0, 25, 34) -- 'options'
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "DevIconMustache", 0, 34, 36) -- wall
    vim.api.nvim_buf_add_highlight(runCommandsBuffer, 0, "ErrorMsg", 0, 39, 44) -- right lego
    -- Enter command :highlight in NeoVim to see all highlight options
end     

local function keyboardNavigateDown()
    local const n = #workingDirShellFilenames
    keyboardSelectionIndex = keyboardSelectionIndex + 1
    if keyboardSelectionIndex > n then
        keyboardSelectionIndex = n
    end
    resetHighlights()
end

local function keyboardNavigateUp()
    keyboardSelectionIndex = keyboardSelectionIndex - 1
    if keyboardSelectionIndex < 1 then
        keyboardSelectionIndex = 1
    end
    resetHighlights()
end

-- Enable Keyboard Navigation
vim.keymap.set("n", "<Down>",   keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<Up>",     keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "j",        keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "k",        keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "J",        keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "K",        keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-J>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-K>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-j>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-k>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-J>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-K>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-j>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-k>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "s",        keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "w",        keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "S",        keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "W",        keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-s>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-w>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-S>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<A-W>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-s>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-w>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-S>",    keyboardNavigateDown,   {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "<C-W>",    keyboardNavigateUp,     {buffer = runCommandsBuffer, noremap = true})

local function updateWorkingDirCommands()
    local newWorkingDir = vim.fn.getcwd()

    -- If no change detected avoid re-calculating
    if workingDir ~= newWorkingDir then
        workingDir = newWorkingDir
    else 
        return
    end

    workingDirShellFilenames = vim.split(vim.fn.glob("*.{sh,bat}"), "\n", { trimempty = true })

    runCommandsText = {}
    for _, line in ipairs(banner) do
        table.insert(runCommandsText, line)
    end
    for index, shellFilename in ipairs(workingDirShellFilenames) do
        table.insert(runCommandsText, "  " .. index .. ") " .. shellFilename)
    end
end

local function toggleWindow()
    if runCommandsWindow ~= nil and vim.api.nvim_win_is_valid(runCommandsWindow) then
        vim.api.nvim_win_close(runCommandsWindow, false)
        runCommandsWindow = nil
    else
        runCommandsWindow = vim.api.nvim_open_win(runCommandsBuffer, true, runCommandWindowOptions)
    end
end

local function runCommandOfIndex(index)
    -- Get script filename
    local const shellFilename = workingDirShellFilenames[index]

    if shellFilename == nil then
        print("No Shell Script for index " .. index)
        return
    end

    -- Close our plugin window before moving on
    toggleWindow()

    -- Toggle NvChad's terminal plugin's float term
    require("nvchad.term").toggle { pos = "floatLarge", id = "floatTerm" }

    -- Since we toggled the float term, it is now the current buffer
    -- so we can get the current buffer channel and write our command
    local chan = vim.api.nvim_buf_get_option(0, 'channel')
    if chan then
        -- floatterm.clear()
        vim.api.nvim_chan_send(chan, "bash " .. shellFilename .. '\n')
    else 
        print("No Terminal Buffer Channel Found")
    end
end

local function setupNumeralInputs()
    for index, value in ipairs(workingDirShellFilenames) do
        vim.keymap.set('n', "" .. index, function()
            runCommandOfIndex(index)
        end, { buffer = true })
    end
end

local function runKeyboardSelected()
    runCommandOfIndex(keyboardSelectionIndex)
end

-- Mapping for Enter
vim.keymap.set("n", "<CR>", runKeyboardSelected, {buffer = runCommandsBuffer, noremap = true})
-- Other mappings to close
vim.keymap.set("n", "<ESC>", toggleWindow, {buffer = runCommandsBuffer, noremap = true})
vim.keymap.set("n", "Q", toggleWindow, {buffer = runCommandsBuffer, noremap = true,})
vim.keymap.set("n", "q", toggleWindow, {buffer = runCommandsBuffer, noremap = true,})

local function onToggle() 
    toggleWindow()

    if runCommandsWindow == nil then
        return
    end

    updateWorkingDirCommands()

    setupNumeralInputs()

    vim.api.nvim_buf_set_lines(runCommandsBuffer, 0, -1, true, runCommandsText)

    resetHighlights()
end

-- Global mappings to toggle
vim.keymap.set("n", "<A-b>", onToggle, {desc = "Open Build Commands Window"})
vim.keymap.set("n", "<A-B>", onToggle, {desc = "Open Build Commands Window"})
vim.keymap.set("n", "<A-r>", onToggle, {desc = "Open Build Commands Window"})
vim.keymap.set("n", "<A-R>", onToggle, {desc = "Open Build Commands Window"})