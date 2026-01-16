#!/usr/bin/env bash
set -euo pipefail

# install_flutter.sh
# Detect Homebrew and install Flutter via Homebrew Cask when possible.
# If Homebrew isn't present, clone Flutter SDK into $HOME/development/flutter (stable channel).
# Usage: chmod +x scripts/install_flutter.sh && ./scripts/install_flutter.sh

export PATH="$HOME/.local/bin:$PATH"

echo "== Flutter installer script =="

# Helper
command_exists() { command -v "$1" >/dev/null 2>&1; }

if command_exists flutter; then
  echo "Flutter already installed at: $(command -v flutter)"
  flutter --version || true
  exit 0
fi

# If Homebrew exists, prefer brew cask
if command_exists brew; then
  echo "Homebrew found. Installing Flutter via Homebrew Cask..."
  brew install --cask flutter
  echo "Done. Verifying flutter..."
  if command_exists flutter; then
    flutter --version
    echo "Run: flutter doctor -v"
    exit 0
  else
    echo "brew installed flutter, but binary not found in PATH. You may need to restart shell or add /usr/local/bin or /opt/homebrew/bin to PATH."
    echo 'For zsh, add something like: export PATH="/opt/homebrew/bin:$PATH" to ~/.zshrc and reopen terminal.'
    exit 0
  fi
fi

# No Homebrew: fallback to manual clone
echo "Homebrew not found; falling back to git clone into \$HOME/development/flutter (stable channel)."
mkdir -p "$HOME/development"
cd "$HOME/development"

if [ -d "$HOME/development/flutter" ]; then
  echo "Existing Flutter directory found at $HOME/development/flutter — pulling updates..."
  git -C "$HOME/development/flutter" fetch --all --tags
  git -C "$HOME/development/flutter" checkout stable
  git -C "$HOME/development/flutter" pull --rebase origin stable || true
else
  echo "Cloning Flutter (stable) — this may take a while (~1GB)"
  git clone https://github.com/flutter/flutter.git -b stable
fi

# Add to PATH for current session
export PATH="$HOME/development/flutter/bin:$PATH"

# Persist to ~/.zshrc if not already present
if ! grep -q 'flutter/bin' "$HOME/.zshrc" 2>/dev/null; then
  echo "export PATH=\"$HOME/development/flutter/bin:\$PATH\"" >> "$HOME/.zshrc"
  echo "Added Flutter to ~/.zshrc (you may need to restart your terminal or run 'source ~/.zshrc')."
fi

# Run precache and doctor
echo "Running flutter precache (downloads engine artifacts)..."
flutter precache || true

echo "Verifying installation with flutter --version and flutter doctor -v"
flutter --version || true

cat <<EOF

Next steps:
  1) Restart your terminal or run: source ~/.zshrc
  2) Run: flutter doctor -v
  3) Enable macOS desktop: flutter config --enable-macos-desktop
  4) From project root: flutter pub get && flutter build macos --release

Run these commands after this script finishes.
EOF

exit 0
