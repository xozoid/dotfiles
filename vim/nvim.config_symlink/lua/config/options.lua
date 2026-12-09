vim.g.snacks_animate = false

-- Allow .nvim.lua to be sourced for project specific settings
vim.opt.exrc = true
vim.opt.clipboard = "unnamedplus"

if vim.fn.has("wsl") == 1 then
  -- WSLg sets DISPLAY/WAYLAND_DISPLAY, so pin win32yank over Linux clipboard tools
  local win32yank = vim.fn.exepath("win32yank.exe")
  if win32yank ~= "" then
    vim.g.clipboard = {
      name = "win32yank-wsl",
      copy = {
        ["+"] = { win32yank, "-i", "--crlf" },
        ["*"] = { win32yank, "-i", "--crlf" },
      },
      paste = {
        ["+"] = { win32yank, "-o", "--lf" },
        ["*"] = { win32yank, "-o", "--lf" },
      },
      cache_enabled = 0,
    }
  end
end
