source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end
export PATH="$HOME/.local/bin:$PATH"

# Editor de terminal predeterminado
set -gx EDITOR nvim
set -gx VISUAL nvim

# Prompt Starship (colores del tema actual: ~/.config/starship.toml)
if type -q starship
    starship init fish | source
end
mise activate fish | source

# pnpm
set -gx PNPM_HOME '/home/jess/.local/share/pnpm'
if test "$PATH[1]" != "$PNPM_HOME/bin"
  set -gx PATH "$PNPM_HOME/bin" $PATH
end
# pnpm end
