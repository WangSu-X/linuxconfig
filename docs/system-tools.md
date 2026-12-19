# 系统工具

在配置 Agent 和编辑器之前，先准备好 shell 和命令行工具。

## ZSH

先安装 Zsh 和 Git。首次配置时，从本仓库根目录运行以下命令。已有 Oh My Zsh、主题或插件时，跳过对应的 `git clone`。`cp -i` 会在覆盖已有配置前提示。

```sh
zsh_dir="${ZSH:-$HOME/.oh-my-zsh}"
zsh_custom_dir="${ZSH_CUSTOM:-$zsh_dir/custom}"
git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$zsh_dir"
mkdir -p "$zsh_custom_dir/themes" "$zsh_custom_dir/plugins"
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$zsh_custom_dir/themes/powerlevel10k"
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git "$zsh_custom_dir/plugins/zsh-autosuggestions"
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$zsh_custom_dir/plugins/zsh-syntax-highlighting"
cp -i templates/zshrc.example ~/.zshrc
cp -i templates/p10k.zsh ~/.p10k.zsh
```

模板使用当前 Powerlevel10k 的双行 Classic 提示符和即时提示符。请在终端客户端选择支持 Powerline 分隔符和图标的字体，例如 MesloLGS NF。如果服务器没有提供模板使用的 `zh_CN.UTF-8`，请将模板中的 locale 改为 `locale -a` 列出的 UTF-8 locale。

`git`、`z` 和 `extract` 随 Oh My Zsh 提供。`zsh-autosuggestions` 根据历史记录提供建议，在 tmux 中使用同步模式以避免旧版本的重绘问题。`zsh-syntax-highlighting` 在其他插件和本机配置之后加载。

示例包含 `proxy_on`、`proxy_off` 代理函数，以及用于切换 Codex 后端 profile 的 `cx-use <profile>`。请在本机 shell 配置文件中设置 profile 名称和可选的默认 profile。

如果有权限，可运行 `chsh -s "$(command -v zsh)"` 将 ZSH 设为登录 shell。重新登录后新设置才会生效。

## HerdR

按照 HerdR 上游提供的最新安装说明安装。可选配置示例位于 `templates/herdr/config.example.toml`。将自定义配置放到 `~/.config/herdr/config.toml`。运行 `herdr --default-config` 可以生成当前版本的默认配置。

## lazygit

使用目标 Linux 发行版支持的软件包管理器或发布包安装 lazygit。可选用户配置示例位于 `templates/lazygit/config.example.yml`。将其放到 `~/.config/lazygit/config.yml`，并按需调整。

## 代理

安装 Mihomo 或其他兼容代理客户端。`templates/mihomo/config.example.yaml` 展示了本地监听和规则配置结构。请将示例节点替换为账户对应的服务商或代理服务器配置。订阅链接和凭据应保存在 Git 未跟踪的本地文件中。

将本地 HTTP 和 SOCKS 监听端口填入 `templates/zshrc.example`，然后在新 shell 中加载配置。`proxy_on` 和 `proxy_off` 函数只负责设置或清除 shell 代理环境变量。代理客户端需要通过系统服务管理器或软件包文档中的命令单独启动和停止。

## 验证

运行 `printf '%s\n' "$SHELL"` 检查当前 shell，运行 `locale` 检查 locale，并通过 `zsh --version`、`herdr --version` 和 `lazygit --version` 确认工具已安装。使用当前网络环境可访问的服务测试代理配置。
