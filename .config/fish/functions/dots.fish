# Git de los dotfiles (repositorio bare en ~/.dotfiles, archivos en su sitio en ~)
# Uso: dots status · dots add <archivo> · dots commit -m "..." · dots push
function dots --wraps git --description 'git de los dotfiles'
    git --git-dir=$HOME/.dotfiles --work-tree=$HOME $argv
end
