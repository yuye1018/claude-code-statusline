# Claude Code Statusline

自定义 Claude Code 状态行脚本，提供丰富的信息显示。

## 功能特性

- 🤖 显示当前使用的模型
- 📁 显示工作区/项目路径
- 🌿 显示 Git 分支
- 📊 显示 Token 使用情况（输入/输出）
- 📈 显示上下文窗口使用进度条
- ⌨️ 显示 Vim 模式（NORMAL/INSERT）
- 🌲 显示 Worktree 名称
- ⏱️ 显示 API 速率限制
- 👤 显示当前代理名称

## 依赖项

- `jq` - JSON 解析工具
- Bash shell
- Git（可选，用于显示分支信息）

## 安装

1. 克隆仓库：
```bash
git clone https://github.com/yuye1018/claude-code-statusline.git
```

2. 确保 `jq` 已安装：
```bash
# macOS
brew install jq

# Linux (Debian/Ubuntu)
sudo apt-get install jq

# Linux (Fedora/RHEL)
sudo dnf install jq
```

3. 将脚本复制到 Claude Code scripts 目录：
```bash
mkdir -p ~/.claude/scripts
cp claude-code-statusline/statusline.sh ~/.claude/scripts/
chmod +x ~/.claude/scripts/statusline.sh
```

4. 在 Claude Code 配置文件（`~/.claude/settings.json`）中添加：
```json
{
  "statusLine": {
    "type": "command",
    "command": "bash \"$HOME/.claude/scripts/statusline.sh\"",
    "padding": 1
  }
}
```

## 显示效果

```
Claude Opus 4.7 · project-name · main · tok 12.0k↑ 3.0k↓ · ctx 45% ██████████░░ 55% · N
```

## 许可证

MIT License
