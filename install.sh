#!/bin/bash
sudo apt update && sudo apt upgrade -y

# github cli
sudo apt install curl
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo gpg --dearmor -o /usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
sudo apt update
sudo apt install gh
gh auth login

# set preferences
mkdir -p ~/Projetos
gh repo clone dotfiles ~/Projetos/dotfiles
cd ~/Projetos/dotfiles || exit 1

# install fonts
mkdir -p ~/.local/share/fonts
latest_version=$(curl -sSL https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest | grep tag_name | cut -d '"' -f 4)
wget https://github.com/ryanoasis/nerd-fonts/releases/download/"$latest_version"/FiraCode.zip
unzip FiraCode.zip -d ~/.local/share/fonts
fc-cache -fv
rm FiraCode.zip

# missing apps
# google chrome
wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo dpkg -i google-chrome-stable_current_amd64.deb
rm google-chrome-stable_current_amd64.deb

# dbeaver
sudo snap install dbeaver-ce --classic

# others + terminal stuffs
sudo apt install build-essential git zoxide fd-find curl wl-clipboard zsh jq ripgrep
sudo ln -sf "$(which fdfind)" /usr/bin/fd

# zsh como shell padrão
chsh -s "$(which zsh)"

# homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv zsh)"

# brew dependencies
brew install bat eza lazydocker neovim minikube kubectl kubectx fzf luarocks lynx starship

# mgc cli (magalu cloud): tap não oficial, precisa de trust explícito
brew tap magalucloud/mgccli
brew trust --tap magalucloud/mgccli
brew install mgccli

# ghostty (snap: o do apt fica desatualizado)
sudo snap install ghostty --classic
mkdir -p ~/.local/share/applications ~/.config/ghostty
# lançador "Terminal" abre o Ghostty: cópia do .desktop do snap renomeada (a do
# usuário tem precedência) e Ptyxis escondido
sed 's|^Name=Ghostty$|Name=Terminal|; /^Terminal=false$/a X-TerminalArgExec=-e' \
    /var/lib/snapd/desktop/applications/ghostty_ghostty.desktop > ~/.local/share/applications/ghostty_ghostty.desktop
printf '[Desktop Entry]\nType=Application\nName=Ptyxis\nNoDisplay=true\n' > ~/.local/share/applications/org.gnome.Ptyxis.desktop
# config: editar ~/.config/ghostty/config.ghostty edita o repositório
ln -sf "$PWD/ghostty.config" ~/.config/ghostty/config.ghostty
# Ghostty como terminal padrão: Ctrl+Alt+T/menu (xdg-terminal-exec) e x-terminal-emulator
echo ghostty_ghostty.desktop > ~/.config/xdg-terminals.list
sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator /snap/bin/ghostty 50
sudo update-alternatives --set x-terminal-emulator /snap/bin/ghostty

# docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker "$USER"
su - "$USER"

# symlinks: editar ~/.zshrc (zshconf) edita o repositório
ln -sf "$PWD/.zshenv" ~/.zshenv
ln -sf "$PWD/.zshrc" ~/.zshrc
ln -sf "$PWD/.gitconfig" ~/.gitconfig
mkdir -p ~/.config && ln -sf "$PWD/starship.toml" ~/.config/starship.toml

# as funções ug*/upy vivem no .zshrc, por isso rodam num zsh interativo
# nodejs
zsh -ic ugjs

# python
# dependencies
sudo apt-get install --no-install-recommends make build-essential libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm libncurses5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev libffi-dev liblzma-dev
zsh -ic ugpy
curl -LsSf https://astral.sh/uv/install.sh | sh
zsh -ic upy  # shell novo, já enxerga o uv e o python recém-instalados

# go
zsh -ic uggo

# claude
curl -fsSL https://claude.ai/install.sh | bash
# copilot
curl -fsSL https://gh.io/copilot-install | bash

# Plugins:
claude plugin install skill-creator@claude-plugins-official
claude plugin install frontend-design@claude-plugins-official
# https://github.com/vladikk/modularity
claude plugin marketplace add vladikk/modularity
claude plugin install modularity@vladikk-modularity
# https://github.com/cassiobotaro/skills
claude plugin marketplace add cassiobotaro/skills
for plugin in adr structurizr mermaid-sequence design-doc unslop code-comments explain technical-writing; do
    claude plugin install "$plugin@cassiobotaro-skills"
done
