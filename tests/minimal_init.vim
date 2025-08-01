" Minimal init file for testing
set runtimepath+=.
set runtimepath+=tests/
lua << LUA
-- Add current directory to package path
package.path = package.path .. ";./lua/?.lua;./lua/?/init.lua"

-- Basic setup for testing
vim.opt.termguicolors = true
vim.opt.hidden = true

-- Load plenary if available
local ok, plenary = pcall(require, 'plenary')
if ok then
  print("Plenary.nvim available for testing")
end
LUA
