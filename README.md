# Linux 开发环境配置

本仓库是一份 Linux 开发环境配置手册，并提供可移植的配置示例。请在目标服务器上填写机器专属路径、代理地址、模型服务商和账户信息。凭据和私有配置文件不要提交到 Git。

## 配置流程

1. 配置[系统工具](docs/system-tools.md)，安装 ZSH、HerdR、lazygit 和代理客户端，并填写本机设置。
2. 配置 [Codex Agent](docs/agent.md)，安装 CLI，在目标机器上登录并选择所需的后端 profile。
3. 配置[编码环境](docs/coding.md)，安装 Neovim 依赖，并启用 `nvim/` 下的 LazyVim 配置。

各指南会链接到 `templates/` 中的示例文件。示例中的占位内容需要在使用前替换为本机配置。

## 仓库结构

- `nvim/` 存放 LazyVim 配置及插件定义。
- `templates/` 存放 ZSH、Mihomo、Codex、HerdR 和 lazygit 的配置示例。
- `docs/` 存放各阶段的配置和维护说明。
- `.vimrc`、`.ideavimrc` 和 `.obsidian.vimrc` 保留 Vim 兼容编辑器的配置。

## 隐私与凭据

不要提交认证文件、订阅链接、API Key、代理凭据、服务器地址、私有路径、会话历史或本机状态。请将机密信息保存在目标机器的凭据存储或 Git 忽略的本地文件中。
