require("nvchad.configs.lspconfig").defaults()

-- Servidores de lenguaje (se instalan con pacman, no con Mason):
--   sudo pacman -S vscode-html-languageserver vscode-css-languageserver typescript-language-server lua-language-server bash-language-server
-- Ejecutables posibles de cada uno; el primero es el que ya usa lspconfig.
local servers = {
  html   = { "vscode-html-language-server", "vscode-html-languageserver" },
  cssls  = { "vscode-css-language-server", "vscode-css-languageserver" },
  ts_ls  = { "typescript-language-server" },
  lua_ls = { "lua-language-server" },
  bashls = { "bash-language-server" },
}

-- Solo se activan los servidores instalados: así nunca sale el error
-- "Spawning process ... failed" al abrir un archivo.
local enabled = {}
for name, exes in pairs(servers) do
  for i, exe in ipairs(exes) do
    if vim.fn.executable(exe) == 1 then
      if i > 1 then
        vim.lsp.config(name, { cmd = { exe, "--stdio" } })
      end
      table.insert(enabled, name)
      break
    end
  end
end
vim.lsp.enable(enabled)

-- read :h vim.lsp.config for changing options of lsp servers
