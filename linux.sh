#!/bin/bash
# New OS Script

FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.zip"
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMono"
DISTROAV_URL="https://github.com/DistroAV/DistroAV/releases/download/6.1.1/distroav-6.1.1-x86_64-linux-gnu.deb"
NDI_SDK_URL="https://downloads.ndi.tv/SDK/NDI_SDK_Linux/Install_NDI_SDK_v6_Linux.tar.gz" 
BITWARDEN_URL="https://bitwarden.com/download/?app=desktop&platform=linux&variant=deb"
TEMP_DIR=$(mktemp -d)

# Install Rust
echo "Installing Rust"
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

# Download and install nvm:
echo "Installing NVM"
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash

# in lieu of restarting the shell
\. "$HOME/.nvm/nvm.sh"

# Download and install Node.js:
echo "Installing NodeJS 25"
nvm install 25

# Verify the Node.js version:
echo "NodeJS Version"
node -v # Should print "v25.2.1".

# Verify npm version:
echo "NPM Version"
npm -v # Should print "11.6.2".

# Install bun
echo "Installing Bun"
curl -fsSL https://bun.com/install | bash
echo "Bun Version"
bun -v

# Install JetBrainsMono Font
echo "Installing JetBrains Mono Font"
curl -L "$FONT_URL" -o "$TEMP_DIR/JetBrainsMono.zip" && \
unzip -q "$TEMP_DIR/JetBrainsMono.zip" -d "$TEMP_DIR" && \
mkdir -p "$FONT_DIR" && \
find "$TEMP_DIR" -type f \( -iname "*.ttf" -o -iname "*.otf" \) -exec mv {} "$FONT_DIR/" \; && \
fc-cache -fv

# Install Starship
echo "Installing Starship"
curl -sS https://starship.rs/install.sh | sh

echo 'eval "$(starship init bash)"' >> "$HOME/.bashrc"
source "$HOME/.bashrc"
starship preset bracketed-segments -o ~/.config/starship.toml


# Install Signal
echo "Installing Signal"
# 1. Install our official public software signing key:
wget -O- https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor > signal-desktop-keyring.gpg;
cat signal-desktop-keyring.gpg | sudo tee /usr/share/keyrings/signal-desktop-keyring.gpg > /dev/null

# 2. Add our repository to your list of repositories:
wget -O signal-desktop.sources https://updates.signal.org/static/desktop/apt/signal-desktop.sources;
cat signal-desktop.sources | sudo tee /etc/apt/sources.list.d/signal-desktop.sources > /dev/null

# 3. Update your package database and install Signal:
sudo apt update && sudo apt install -y signal-desktop

# Install VLC Player
echo "Installing VLC"
sudo apt install -y vlc

# Install Steam
echo "Installing Steam"
sudo apt install -y steam

# Install Guake
echo "Installing Guake"
sudo apt install -y guake

# Install OBS
echo "Installing OBS"
sudo add-apt-repository ppa:obsproject/obs-studio
sudo apt update
sudo apt install -y obs-studio

# Install NDI
echo "Installing NDI"
curl -LJO "$NDI_SDK_URL"
tar -xf Install_NDI_SDK_v6_Linux.tar.gz
cd Install_NDI_SDK_v6_Linux/
yes | sudo sh Install_NDI_SDK_v6_Linux.sh
cd ..
rm -rf Install_NDI_SDK_v6_Linux Install_NDI_SDK_v6_Linux.tar.gz

# Enabling Avahi for NDI
echo "Enabling Avahi"
sudo apt install avahi-daemon
sudo systemctl enable avahi-daemon
sudo systemctl start avahi-daemon

# Installing DistroAV NDI Plugin
echo "Installing DistroAV NDI Plugin"
curl -L "$DISTROAV_URL" -o "$TEMP_DIR/distroAV.deb" && \
sudo dpkg -i "$TEMP_DIR/distroAV.deb"
# Install any missing dependencies
sudo apt install -f -y
rm "$TEMP_DIR/distroAV.deb"

# Installing Bitwarden
echo "Installing Bitwarden"
curl -L "$BITWARDEN_URL" -o "$TEMP_DIR/bitwarden.deb" && \
sudo dpkg -i "$TEMP_DIR/bitwarden.deb"
# Install any missing dependencies
sudo apt install -f -y
rm "$TEMP_DIR/bitwarden.deb"

# Installing Zoxide
echo "Installing Zoxide"
sudo apt install -y zoxide

echo 'eval "$(zoxide init bash)"' >> "$HOME/.bashrc"

# Installing fzf
echo "Installing fzf"
sudo apt install -y fzf

# Installing eza
echo "Installing eza"
sudo apt install -y eza

# Installing NeoFetch
echo "Installing NeoFetch"
sudo apt install -y neofetch

# Installing Helix
sudo apt install -y helix
sudo ln -s /bin/helix /usr/bin/hx

echo "Creating Helix config directory"
mkdir -p "$HOME/.config/helix"

# Add GitConfig
echo "
[user]
	email = alexamh@zoho.com
	name = Alex Howard
	signingkey = ssh-ed25519 AAAAxxx
[gpg]
	format = ssh
[commit]
	gpgsign = true
[credential "https://github.com"]
	helper = !/usr/bin/gh auth git-credential
[credential "https://gist.github.com"]
	helper = !/usr/bin/gh auth git-credential
" > "$HOME/.gitconfig"

# Add helix config
echo "
theme = 'catppuccin-mocha'

[editor]
mouse = false
line-number = "relative"
bufferline = "multiple"
color-modes = true
scrolloff = 15

[editor.cursor-shape]
insert = "bar"

[editor.inline-diagnostics]
cursor-line = "warning"

[keys.normal]
esc = ["collapse_selection", "keep_primary_selection"]
" > ~/.config/helix/config.toml

echo "
  [[language]]
name = "rust"
scope = "source.rust"
injection-regex = "rs|rust"
file-types = ["rs"]
roots = ["Cargo.toml", "Cargo.lock"]
shebangs = ["rust-script", "cargo"]
auto-format = true
block-comment-tokens =  [{ start = "/*", end = "*/" },
  { start = "/**", end = "*/" },
  { start = "/*!", end = "*/" },
]
language-servers = [ "rust-analyzer" ]
indent = { tab-width = 4, unit = "    " }
persistent-diagnostic-sources = ["rustc", "clippy"]

[language.auto-pairs]
'(' = ')'
'{' = '}'
'[' = ']'
'"' = '"'
'`' = '`'

[language.debugger]
name = "lldb-dap"
transport = "stdio"
command = "lldb-dap"

[[language.debugger.templates]]
name = "binary"
request = "launch"
completion = [ { name = "binary", completion = "filename" } ]
args = { program = "{0}" }

[[language.debugger.templates]]
name = "binary (terminal)"
request = "launch"
completion = [ { name = "binary", completion = "filename" } ]
args = { program = "{0}", runInTerminal = true }

[[language.debugger.templates]]
name = "attach"
request = "attach"
completion = [ "pid" ]
args = { pid = "{0}" }

[[language.debugger.templates]]
name = "gdbserver attach"
request = "attach"
completion = [ { name = "lldb connect url", default = "connect://localhost:3333" }, { name = "file", completion = "filename" }, "pid" ]
args = { attachCommands = [ "platform select remote-gdb-server", "platform connect {0}", "file {1}", "attach {2}" ] }

[[grammar]]
name = "rust"
source = { git = "https://github.com/tree-sitter/tree-sitter-rust", rev = "1f63b33efee17e833e0ea29266dd3d713e27e321" }

[[language]]
name = "typescript"
scope = "source.ts"
injection-regex = "(ts|typescript)"
language-id = "typescript"
file-types = ["ts", "mts", "cts"]
shebangs = ["deno", "bun", "ts-node"]
roots = [ "package.json", "tsconfig.json" ]
comment-token = "//"
language-servers = [ { name = "typescript-language-server", except-features = [ 'format' ] }, { name = "biome" } ]
indent = { tab-width = 2, unit = "  " }

# [[language.debugger]]
# name = "chrome" # Or rename if you like, e.g., "vite-chrome-downloaded"
# transport = "stdio"
# type = ""
# command = "bun"
# # --- UPDATE THIS LINE ---
# # Point args to dapDebugServer.js inside the src directory
# args = ["/home/alexhoward/dev/js-debug/src/dapDebugServer.js"] # <-- Use the actual path from your system!

# [[language.debugger.templates]]
# name = "launch"
# request = "launch"
# url = "http://localhost:5173" # Or your actual Vite port
# webRoot = "${workspaceFolder}"
# sourceMaps = true
# # userDataDir = false

[[grammar]]
name = "typescript"
source = { git = "https://github.com/tree-sitter/tree-sitter-typescript", rev = "b1bf4825d9eaa0f3bdeb1e52f099533328acfbdf", subpath = "typescript" }

[[language]]
name = "python"
scope = "source.python"
injection-regex = "python"
file-types = ["py"]
roots = ["pyproject.toml", ".git"]
language-servers = [ "pylsp" ]

[language-server.biome]
command = "biome"
args = ["lsp-proxy"]
display-messages = true

" > "$HOME/.config/helix/languages.toml"

bun i -g typescript-language-server
sudo apt install python3-pip
pip install python-lsp-server
rustup component add rust-analyzer


# Install Zed
curl -f https://zed.dev/install.sh | sh

rm -rf "$TEMP_DIR"
