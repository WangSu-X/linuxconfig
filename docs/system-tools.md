# System Tools

Prepare the shell and command-line tools before configuring the agent or editor.

## ZSH

Install ZSH and any prompt or plugin manager required by your setup. Copy `templates/zshrc.example` to `~/.zshrc`, then update the shell plugin list to match plugins installed on the server. Set a UTF-8 locale in the account environment when the server does not provide one. The example includes `proxy_on` and `proxy_off` helpers, plus `cx-use <profile>` for Codex backend profiles. Configure profile names and the optional default in a local shell file.

Make ZSH the login shell with `chsh -s "$(command -v zsh)"` when permitted. Start a new login session to apply the change.

## HerdR

Install HerdR using its current upstream installation instructions. The optional example is in `templates/herdr/config.example.toml`. Place customized settings at `~/.config/herdr/config.toml`. HerdR can generate its current defaults with `herdr --default-config`.

## lazygit

Install lazygit using the package manager or release method supported by the server distribution. The optional user configuration is in `templates/lazygit/config.example.yml`. Place it at `~/.config/lazygit/config.yml` and customize only the settings you need.

## Proxy

Install Mihomo or another compatible proxy client. `templates/mihomo/config.example.yaml` shows the local listener and rule structure. Replace the example proxy node with a server or provider configured for your account. Keep subscription URLs and credentials in an untracked local file.

Add the local HTTP and SOCKS listener ports to `templates/zshrc.example`, then load the file in a new shell. The `proxy_on` and `proxy_off` functions only set or clear shell proxy variables. Start and stop the proxy client separately using your service manager or the command documented by its package.

## Validation

Check the active shell with `printf '%s\n' "$SHELL"`, verify locale output with `locale`, and confirm installed tools with `zsh --version`, `herdr --version`, and `lazygit --version`. Test the configured proxy with a request to a service reachable from your environment.
