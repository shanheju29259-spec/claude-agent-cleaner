# Agent-Cleaner

[![Bash](https://img.shields.io/badge/Bash-4EAA25?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Claude Code Skill](https://img.shields.io/badge/Claude%20Code-Skill-D97706)](https://docs.anthropic.com/en/docs/claude-code/skills)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS%20%7C%20Windows%20(Git%20Bash)-lightgrey)](https://www.gnu.org/software/bash/)

专为 AI Agent 开发环境设计的安全清理器。一键清除爬虫、脚本、构建工具产生的垃圾缓存，绝不动你的源码和配置。

---

## 痛点

当你让 AI Agent（Claude Code、Cursor、Copilot 等）跑爬虫、写脚本、做实验时，工作目录会迅速堆满：

- `__pycache__/` 散落在每个子目录
- `.log` 日志文件无人清理
- `.zip` 临时下载的爬虫数据
- `.pytest_cache`、`.mypy_cache` 等工具缓存
- `.DS_Store`、`Thumbs.db` 等系统垃圾

手动清理既烦又危险——万一删错 `.git/` 或源码就完了。

## 核心特性

| 特性 | 说明 |
|------|------|
| **Agent 优先设计** | 专为 Claude Code Skill 系统打造，说一声"清理"即可触发 |
| **零误删保障** | 所有 `find` 命令硬编码排除 `.git/`；`.zip` 清理跳过 `skills/` 目录 |
| **Dry-Run 预览** | `--dry-run` 先看清单再决定，绝不盲删 |
| **递归深度扫描** | 支持任意深度嵌套的 `__pycache__`、`.pyc` 等 |
| **空目录自动收尾** | 清理后残留的空目录一并移除 |
| **全平台兼容** | Linux / macOS / Windows Git Bash 均可运行 |

### 清理范围

```
Python      __pycache__/  *.pyc  *.egg-info/
工具缓存    .pytest_cache/  .mypy_cache/  .ruff_cache/  .hypothesis/  __pypackages__/
日志        *.zip (跳过 skills/)  *.log  *.tmp
Node/JS     .cache/
系统垃圾    .DS_Store  Thumbs.db  desktop.ini
```

## 安装

### 作为 Claude Code Skill 安装（推荐）

一行命令克隆并挂载到你的本地技能目录：

```bash
git clone https://github.com/shanheju29259-spec/claude-agent-cleaner.git ~/.claude/skills/agent-cleaner
```

安装完成后，重启 Claude Code，在对话中输入 `清理` 或 `/agent-cleaner` 即可使用。

### 独立脚本使用

不依赖 Claude Code，直接当命令行工具用：

```bash
# 克隆仓库
git clone https://github.com/shanheju29259-spec/claude-agent-cleaner.git
cd claude-agent-cleaner

# 预览模式（看看会删什么）
bash agent-cleaner.sh /path/to/your/project --dry-run

# 正式清理
bash agent-cleaner.sh /path/to/your/project

# 清理当前目录
bash agent-cleaner.sh .
```

## 工作原理

```
扫描目标目录
    │
    ├─ 排除 .git/ (所有 find 命令硬编码)
    ├─ 排除 skills/ 下的 .zip
    │
    ├─ 1. 删除 __pycache__/ (递归)
    ├─ 2. 删除 *.pyc
    ├─ 3. 删除 *.log
    ├─ 4. 删除 *.zip (跳过 skills/)
    ├─ 5. 删除 *.tmp
    ├─ 6. 删除 Python 工具缓存
    ├─ 7. 删除 Node .cache/
    ├─ 8. 删除系统垃圾文件
    └─ 9. 清理残留空目录
    │
    └─ 输出: removed=N errors=M
```

## 安全机制

| 层级 | 机制 | 说明 |
|------|------|------|
| 路径排除 | `-not -path "*/.git/*"` | 所有 find 命令均带此过滤，绝对不碰版本控制 |
| 目录保护 | `*/skills/*` 排除 | `.zip` 清理跳过 skills 目录（保护插件包） |
| 预览模式 | `--dry-run` | 列出待删除清单，不执行任何删除操作 |
| 输入校验 | 目标必须是目录 | 非目录路径直接报错退出 |
| 错误处理 | `set -uo pipefail` | 任何未定义变量或管道失败立即终止 |
| 完整日志 | 逐条 `[clean]` 输出 | 每个删除项都有记录，结尾统计 removed/errors |

## 贡献

欢迎提 Issue 和 PR！

1. Fork 本仓库
2. 创建特性分支：`git checkout -b feature/your-feature`
3. 提交改动：`git commit -m "Add your feature"`
4. 推送分支：`git push origin feature/your-feature`
5. 提交 Pull Request

CI 会自动运行 ShellCheck 校验脚本安全性，请确保提交前本地测试通过。

## License

[MIT](LICENSE) © shanheju29259-spec
