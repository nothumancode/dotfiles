# Home, with mise

One configuration for workstations and servers: the coding agents, the development tools,
the shell and the editor, the same everywhere. It is the [mise](https://mise.jdx.dev)
version of the Home Manager configuration in `~/.config/home-manager`: no Nix, no builds,
one binary.

Conventions for working on this repository are in [AGENTS.md](AGENTS.md).

## A machine

Any x86_64 Debian or Ubuntu machine (WSL, native Linux, VMs), one account, bash.

1. Install mise, then let it clone this repository as its global configuration and apply it.
   The run asks for sudo once, for the apt packages:

   ```sh
   sudo apt-get install -y curl git
   curl https://mise.run | sh
   ~/.local/bin/mise bootstrap --adopt <owner>/<this repository>
   ```

2. It clones into `~/.config/mise`, installs the host packages, links the dotfiles (an
   existing `~/.bashrc` is kept as `~/.bashrc.pre-mise`), installs every tool at the version
   in `mise.lock`, installs Neovim's plugins and parsers, and starts the `cns` and `brain`
   user services. Open a new shell afterwards.

3. Log in once. Without a Doppler token nothing logs in automatically:

   ```sh
   gh auth login                         # github.com
   gh auth login --hostname <ghe-host>   # GitHub Enterprise, then:
   gh auth setup-git --hostname <ghe-host>
   doppler login                         # claude, codex and pi read their tokens from Doppler
   codex login
   pi                                    # /login
   ```

   With a Doppler token the run does the Doppler and `gh` logins itself:
   `DOPPLER_TOKEN=dp.xx.... mise bootstrap` saves the token as the machine's Doppler login
   and logs `gh` in from it. The token is optional: without it the run finishes and prints
   a hint, and `DOPPLER_TOKEN=dp.xx.... mise run doppler:bootstrap` does it later.

   The work identity for enterprise repositories is an `includeIf` in your own
   `~/.gitconfig`; it is not part of this configuration.

4. On a server, keep the services running without a login session:
   `sudo loginctl enable-linger $USER`.

`mise run home:check` shows what is still missing: drifted files, stopped services, logins.

## Day to day

| Command | What it does |
| --- | --- |
| `mise bootstrap` | Applies this configuration. Safe to repeat; changes only what differs. |
| `mise bootstrap --update` | Pulls this repository first (fast-forward only), then applies it. |
| `mise bootstrap --dry-run` | Shows what a run would change. |
| `mise run home:check` | Status of packages, dotfiles and services, the lockfile, then the checks: logins, compiler, Neovim, services. |
| `mise run home:update` | Updates every tool to its newest allowed version, rewrites `mise.lock`, restarts the services that changed and lists known vulnerabilities. Commit the result. |
| `mise run home:test` | Applies the configuration from scratch in a clean Debian container (needs Docker). |
| `mise run nvim:sync` / `nvim:update` | Installs Neovim's plugins and parsers at the locked revisions / moves them to the newest. |
| `mise run home:add <tool>` | Adds a global tool, to `conf.d/packages/mise.toml` and `mise.lock`. Plain `mise use -g` fails: installs are locked (`locked = true`). |
| `, <tool> [args]` | Runs a tool once without adding it anywhere: `, hyperfine 'sleep 1'`, `, npm:cowsay hi`, `, ripgrep -- rg --version`. |

Tool versions are pinned in `mise.lock` with checksums, so every machine installs the same
builds; `mise bootstrap --update` brings a machine to the committed state. Releases younger
than three days are not selected (`minimum_release_age`), except the coding agents, `cns`
and `wit`.

## Layout

Each area is a folder under `conf.d/` holding a `mise.toml` and the files it deploys.

| Path | Area |
| --- | --- |
| `config.toml` | Settings, the `home:*` tasks, the checks and the bootstrap hooks. |
| `miserc.local.toml` | Not committed: selects a machine's optional modules, such as `env = ["nix"]`. |
| `conf.d/packages/` | Host packages (apt), runtimes, CLI tools, formatters and linters. |
| `conf.d/shell/` | bash with ble.sh, tmux, fzf, zoxide, the aliases, the session variables (`session.env`) and the `,` command. |
| `conf.d/git/` | git, delta, difftastic, lazygit, gh. |
| `conf.d/neovim/` | Neovim, its language servers and `nvim/` (linked to `~/.config/nvim`). |
| `conf.d/agents/` | Claude Code, Codex, Pi, brain: tools, settings, the Doppler wrappers, the brain service. |
| `conf.d/cns/` | The cns peer daemon, as a user service. |
| `conf.d/nix/` | Optional: the Nix command-line tools for a machine that keeps Nix. |
| `mise.lock`, `locks/` | Pinned versions, checksums and dependency graphs of every tool. |
| `tasks/` | File tasks (`home:test`, `home:restart-services`). |

Project toolchains are not global: compilers and package managers (Go with gopls, Rust,
pnpm, pinned Pythons) belong in each project's own `mise.toml`.

## Neovim

Plugins are installed by Neovim's built-in manager (`vim.pack`) at the revisions in
`conf.d/neovim/nvim/nvim-pack-lock.json`; tree-sitter parsers are compiled once on the
machine. Press **Space** and pause for the key guide. `:Theme light`, `:Theme dark` or
Space u t choose the Geist palette and the choice survives restart; `:Theme auto` follows
the terminal again. `:checkhealth home` lists every server, formatter and tool the editor
starts.

| Keys | Action |
| --- | --- |
| Space f f / f g / f w / f b / f o | Find a file, search text, grep the word, switch buffer, recent files |
| Space e / Space E / Space ? | Explore from this file or the working directory, find a keybinding |
| g d / g r r / g r i / g y / K | Definition, references, implementation, type, documentation |
| Space c a / c r / c f / c o | Code action, rename, format, organize imports |
| Space x x / x b / [d / ]d | Workspace or buffer diagnostics, previous or next diagnostic |
| Space g g / g l / g b / g h / g d | Lazygit, commits, history at cursor, changed hunks, diff overlay |
| Space a p / a c / a l / a t | Pi, Codex, Claude Code or a shell at the project root (reopens a running one) |
| Space a b / a w | Search agent history with Brain, explore a GitHub repo with WIT |
| Space u f / u F / u h / u d / u c | Format on save (buffer / all), inlay hints, diagnostic lines, sticky scope |
| af/if, ac/ic, ao/io | Function, class and block text objects; `gS` splits or joins arguments |

Ctrl-Q leaves terminal input (Esc stays with the agent). Python uses ty for types and
navigation and Ruff for lint and fixes; icons are ASCII, so no Nerd Font is needed.

## Secrets

This repository holds no secrets. Each tool stores its own credentials on each machine (see
[A machine](#a-machine)). `claude`, `codex` and `pi` start through `doppler run`, which
injects only the tokens that agent reads, for that process only; nothing is exported to the
shell.

The agents' settings files are merged, not replaced: each `mise bootstrap` sets the keys in
`conf.d/agents/` and keeps what the agent added. A model chosen inside an agent lasts until
the next bootstrap; change the source to keep it.

## What changed from Home Manager

| Home Manager | Here |
| --- | --- |
| `home-manager switch -b backup` (`rebuild`) | `mise bootstrap` |
| `nix flake update`, then switch | `mise run home:update` |
| `flake.lock` | `mise.lock`, `locks/`, `nvim-pack-lock.json` |
| `home.packages`, `programs.*` | `[tools]` per area; a few host packages from apt |
| `home.file`, `xdg.configFile` | `[dotfiles]`: links, and key-by-key merges for files the agents rewrite |
| Wrapper derivations for `codex` and `pi` | `[wrappers]` |
| `systemd.user.services` | `[bootstrap.services]`, started after the tools and restarted when their tool changes |
| direnv, nix-direnv, devenv | Each project's `mise.toml`; mise activates it on `cd` |
| comma and nix-index | `, <tool>`; a missing command is not looked up |
| Neovim plugins and parsers from nixpkgs | `vim.pack` and nvim-treesitter, with a lockfile |
| Nix command-line tools (nh, nil, nixfmt, cachix…) | Only with the optional `nix` module |

Not carried over:

- nixpkgs attribute completion in Neovim (it read the flake's pinned nixpkgs);
- Nix's own settings: the daily `nh clean`, the extra binary caches and `trust-caches`, the
  nixpkgs registry pin, the unfree allowlist;
- the Cachix CI and the weekly `flake.lock` pull request: `mise run home:update` is run by hand.
