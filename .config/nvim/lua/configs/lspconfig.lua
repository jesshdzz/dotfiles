require("nvchad.configs.lspconfig").defaults()

-- Servidores de lenguaje (se instalan con pacman, no con Mason):
--   sudo pacman -S vscode-html-languageserver vscode-css-languageserver lua-language-server bash-language-server
local servers = { "html", "cssls", "lua_ls", "bashls" }

-- Nombres alternativos del ejecutable según cómo lo empaquete la distro
local alt = {
  html  = { "vscode-html-language-server", "vscode-html-languageserver" },
  cssls = { "vscode-css-language-server", "vscode-css-languageserver" },
}

-- Solo se activan los servidores instalados: así nunca sale el error
-- "Spawning process ... failed" al abrir un archivo.
local enabled = {}
for _, name in ipairs(servers) do
  local cfg = vim.lsp.config[name] or {}
  local cmd = type(cfg.cmd) == "table" and cfg.cmd or nil
  if cmd then
    for _, exe in ipairs(alt[name] or { cmd[1] }) do
      if vim.fn.executable(exe) == 1 then
        if exe ~= cmd[1] then
          vim.lsp.config(name, { cmd = vim.list_extend({ exe }, vim.list_slice(cmd, 2)) })
        end
        table.insert(enabled, name)
        break
      end
    end
  end
end
vim.lsp.enable(enabled)

-- read :h vim.lsp.config for changing options of lsp servers
