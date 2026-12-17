# Codex Agent

Install the Codex CLI using the official installation method for the target platform. Sign in on that machine with `codex login`, then check the session with `codex login status`.

The sample configuration is in `templates/codex/config.example.toml`. Copy it to `~/.codex/config.toml` and set the model and provider values that are available to your account. For an OpenAI-compatible service, add a provider section using that service's documented base URL and wire protocol. Do not put API keys in this repository or in a shared configuration file.

If you maintain separate accounts or providers, keep a separate Codex home directory for each profile. The [ZSH example](../templates/zshrc.example) provides `cx-use <profile>`, `cx-use default`, and `cx_status` for switching and inspecting profiles. For example, run `cx-use <profile>` and then `codex login` to authenticate that profile. Use `CODEX_DEFAULT_PROFILE=<profile>` in a local shell configuration when you want one profile selected automatically. Each profile uses `$HOME/.codex/profiles/<profile>` and gets its own Codex configuration and authentication. Protect authentication files with mode `600`.

Profile names may contain letters, numbers, dots, underscores, and hyphens. Set each profile's provider and model in its `config.toml`, then authenticate it with `codex login` while that profile is active.

## Validation

Run `codex --version` and `codex login status` for every profile. Confirm that the selected profile points at the intended provider before using it.
