#!/usr/bin/env bash
set -euo pipefail

main() {
  cd "$HOME"
  export PATH="$HOME/.local/bin:$PATH"
  if ! command -v mise >/dev/null 2>&1; then
    curl -fsSL https://mise.run | MISE_INSTALL_PATH="$HOME/.local/bin/mise" sh
  fi

  # Bootstrap deploys ~/.bashrc with mise activation for future interactive shells.
  exec mise bootstrap --adopt https://github.com/nothumancode/dotfiles -y --force-dotfiles --prompt-secrets
}

# When the script arrives over a pipe, prompts still need the user's terminal.
main </dev/tty
