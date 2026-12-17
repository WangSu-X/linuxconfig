# Codex Agent

根据目标平台的官方安装方式安装 Codex CLI。在目标机器上运行 `codex login` 登录，再用 `codex login status` 检查登录状态。

配置示例位于 `templates/codex/config.example.toml`。将其复制到 `~/.codex/config.toml`，并填写账户可用的模型和服务商配置。若使用兼容 OpenAI API 的服务，请根据服务文档添加 provider 配置，包括 API 基础地址和接口协议。不要将 API Key 写入本仓库或共享配置文件。

如果需要使用多个账户或服务商，请为每个 profile 使用独立的 Codex 主目录。[ZSH 示例](../templates/zshrc.example)提供 `cx-use <profile>`、`cx-use default` 和 `cx_status`，用于切换及查看 profile。运行 `cx-use <profile>` 后再运行 `codex login`，即可登录到对应 profile。若希望每次启动时自动选择一个 profile，可在本地 shell 配置文件中设置 `CODEX_DEFAULT_PROFILE=<profile>`。各 profile 的目录为 `$HOME/.codex/profiles/<profile>`，分别保存自己的 Codex 配置和认证信息。认证文件权限应设为 `600`。

profile 名称可包含字母、数字、点、下划线和连字符。在各 profile 的 `config.toml` 中设置相应的服务商和模型，然后在该 profile 生效时运行 `codex login` 完成认证。

## 验证

对每个 profile 运行 `codex --version` 和 `codex login status`。使用前确认当前 profile 指向预期的服务商。
