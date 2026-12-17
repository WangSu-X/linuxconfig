# Codex Agent

Install the Codex CLI using the official installation method for the target platform. Sign in on that machine with `codex login`, then check the session with `codex login status`.

The sample configuration is in `templates/codex/config.example.toml`. Copy it to `~/.codex/config.toml` and set the model and provider values that are available to your account. For an OpenAI-compatible service, add a provider section using that service's documented base URL and wire protocol. Do not put API keys in this repository or in a shared configuration file.

If you maintain separate accounts or providers, keep a separate Codex home directory for each profile. For example, use `CODEX_HOME="$HOME/.codex/profiles/<profile>" codex login` to authenticate a profile and use the same `CODEX_HOME` value when launching Codex. Create profile directories with mode `700` and protect authentication files with mode `600`.

## Validation

Run `codex --version` and `codex login status` for every profile. Confirm that the selected profile points at the intended provider before using it.
