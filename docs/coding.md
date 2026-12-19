# 编码环境

## Neovim 与 LazyVim

`nvim/` 目录存放 LazyVim 配置。请先安装 Neovim、Git、C 编译工具链、Node.js 和 clangd。开发 CUDA 项目时还需要安装 CUDA Toolkit。备份已有的 `~/.config/nvim`，然后将本仓库配置链接到该目录：

```sh
mv ~/.config/nvim ~/.config/nvim.backup
ln -s /path/to/linuxconfig/nvim ~/.config/nvim
npm ci --prefix ~/.config/nvim/md-screen
nvim
```

首次启动时，Lazy.nvim 会安装配置中声明的插件。更新插件时请检查 `nvim/lazy-lock.json`，并提交有意进行的锁定版本变更。

### 已配置的插件

- LazyVim 提供基础编辑器、LSP 集成、补全、格式化和代码导航。
- `nvim-lspconfig` 配置 clangd，并增加 CUDA 内置函数定义跳转。
- `render-markdown.nvim` 在缓冲区内渲染 Markdown，可用 `<leader>um` 切换。
- `markdown-preview.nvim` 可用 `<leader>cp` 启动浏览器预览。
- `MarkdownScreen` 可用 `<leader>mp` 在终端分栏实时预览 Markdown，支持 Mermaid、KaTeX 和用 `![说明](相对路径)` 引用的本地图片。图片路径以 Markdown 文件所在目录为准。
- Snacks 图片功能可在终端中预览常见图片格式。
- `flash.nvim` 使用 `f` 跳转，并自定义字符查找行为。
- `blink.cmp` 提供补全，并使用 Lua 模糊匹配器。
- Snacks 终端配置了终端窗口布局，可用 `<F12>` 切换。
- Treesitter 解析器和 Markdown 拼写配置覆盖常见源码与文档格式。

终端预览使用 Node.js 18 或以上版本、npm 和支持 Kitty 图形协议的终端。`npm ci` 安装锁定的渲染依赖和适用于 Linux x86-64 的无界面 Chromium。网络图片和 HTML `<img>` 可用浏览器预览查看。

### 快捷键与编辑器默认设置

- `H` 和 `L` 分别跳到行首和行尾。
- `<C-j>` 和 `<C-k>` 每次移动三行。
- `jj` 退出插入模式。
- `<A-H>` 和 `<A-L>` 切换标签页。
- `<F12>` 切换 Snacks 终端。
- `<leader>um` 切换 Markdown 渲染。
- `<leader>mp` 切换终端 Markdown 预览。
- `<leader>cp` 切换浏览器 Markdown 预览。

编辑器使用实际 Tab 字符作为缩进，每级显示宽度为四列。通过 SSH 连接时，剪贴板集成使用 OSC 52。

## Vim 兼容编辑器

仓库根目录保留了 `.vimrc`、`.ideavimrc` 和 `.obsidian.vimrc`，供相应环境使用。复制到其他机器前，请检查这些配置依赖的插件和 IDE 操作。

## 验证

首次安装插件后运行 `nvim --headless '+checkhealth' +qa`。打开 C++ 或 CUDA 项目，确认 clangd 能找到编译器和 CUDA Toolkit。再打开 Markdown 文档，检查渲染、预览和图片显示。
