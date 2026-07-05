# nvimconfig

[English](README.md) · **简体中文**

一套现代化、跨平台的 Neovim 配置,基于 [lazy.nvim](https://github.com/folke/lazy.nvim) 与 Neovim **原生 LSP**。开箱即用地支持 **C/C++、Go、Python、Lua、Shell**,集成 Treesitter、Telescope、补全、Git 以及 AI 助手(GitHub Copilot / Codex)。

> **Linux / WSL 与 Windows** 双端开箱即用。

## ✨ 特性

- **插件管理** — lazy.nvim 懒加载,并提交锁定的 `lazy-lock.json`
- **LSP** — Neovim 原生 `vim.lsp` + nvim-lspconfig;预置 `clangd`、`gopls`、`lua_ls`、`pyright`、`bashls`
- **补全** — nvim-cmp + cmp-nvim-lsp + LuaSnip + friendly-snippets + lspkind + nvim-autopairs,支持**最近使用优先排序**与**函数重载签名显示**
- **语法** — nvim-treesitter(高亮 / 缩进 / 折叠)
- **模糊查找** — Telescope + fzf-native + project.nvim
- **界面** — kanagawa 主题(内置 catppuccin、tokyonight)、lualine、bufferline、nvim-tree、aerial 大纲、indent-blankline、toggleterm
- **Git** — gitsigns + diffview
- **AI** — GitHub Copilot(copilot.vim)与 Codex(codex.nvim)
- **编辑增强** — Comment.nvim、自动保存、便捷移动

## 📦 依赖

- **Neovim ≥ 0.11**(原生 LSP;开发于 0.12)
- **git**、一款 **Nerd Font**、**ripgrep**(Telescope 全文搜索)
- **C 编译器**(编译 Treesitter parser 与 `telescope-fzf-native`)
  - Linux / WSL:`gcc` / `g++` / `make`
  - Windows:`gcc` / `g++` + `mingw32-make`(需在 `PATH` 中,自动识别)
- **Node.js** — GitHub Copilot 需要
- **语言服务器**(按需安装,启动时自动识别):`clangd`、`gopls`、`lua-language-server`、`basedpyright` / `pyright`、`bash-language-server`

## 🚀 安装

```bash
# 备份现有配置
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null

# 克隆
git clone https://github.com/hyprh/nvimconfig ~/.config/nvim

# 启动,lazy.nvim 会自动安装
nvim
```

Windows 下配置目录为 `%LOCALAPPDATA%\nvim`。

首次启动:

1. lazy.nvim 自动安装插件并编译 Treesitter parser。
2. 安装你需要的语言服务器(见上)。
3. 可选:运行 `:Copilot setup` 登录 GitHub Copilot。

## 🗂️ 目录结构

```
init.vim                     入口(leader、选项,加载 lua 配置)
lua/config/
├── init.lua                 加载 options / autocmds / keymaps / plugins
├── options.lua              编辑器选项
├── keymaps.lua              通用键位
├── autocmds.lua             自动命令(自动保存等)
├── plugins.lua              lazy.nvim 引导
├── lsp.lua                  LSP 服务器 + nvim-cmp 补全
├── ui.lua                   主题 / 状态栏 / 文件树 / 终端 / 大纲
├── git.lua                  Git 集成
├── treesitter.lua           treesitter 设置
└── plugin_specs/            分模块的插件 spec(editor / ui / lsp / git / telescope)
使用说明.md                   完整键位手册(中文)
```

## ⌨️ 键位

Leader = `Space`。下面是最常用的一组,**完整键位手册见 [使用说明.md](使用说明.md)**。

| 键位 | 功能 |
|-----|------|
| `<leader>ff` / `<leader>fg` | 找文件 / 全文搜索 |
| `<leader>nt` | 文件树 |
| `<C-t>` | 终端 |
| `gd` / `gr` / `gi` / `K` | LSP 跳转定义 / 引用 / 实现 / 查看文档 |
| `<leader>rn` / `<leader>cf` / `<leader>qf` | 重命名 / 格式化 / 快速修复 |
| `[g` / `]g` / `<leader>xx` | 跳诊断 / 诊断面板 |
| `<leader>gv` | 符号大纲 |
| `<leader>ch` | C/C++ 源文件 / 头文件切换 |
| `<Tab>` | 接受 Copilot 建议 / 补全 / snippet 跳转 |

> 完整键位手册:[使用说明.md](使用说明.md)

## 🖥️ 跨平台说明

配置面向 Linux / WSL 与 Windows。Windows 上用 `mingw32-make` 编译 `telescope-fzf-native`,并将 `CC` / `CXX` 设为 `gcc` / `g++` 供 Treesitter 使用——请确保 MinGW 工具链在 `PATH` 中。

## 🙏 致谢

站在 Neovim 生态的肩膀上 —— lazy.nvim、nvim-cmp、nvim-treesitter、Telescope 等(详见 `lazy-lock.json`)。

## 许可

暂未指定许可协议,后续会补充 `LICENSE`(推荐 MIT)。
