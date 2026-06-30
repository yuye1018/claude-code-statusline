# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

这是一个为 Claude Code 定制的状态行脚本，显示丰富的信息栏，包括：
- 当前使用的模型
- 工作区/项目位置
- Git 分支（如果在 git 仓库中）
- Token 使用情况（输入/输出）
- 上下文窗口使用情况及可视化进度条
- Vim 模式（如果适用）
- Worktree 名称（如果适用）
- 速率限制（5小时和7天）
- 当前活跃的代理名称

## 架构

项目由单个 shell 脚本（`statusline.sh`）组成，工作流程：

1. 从标准输入读取 JSON 数据（由 Claude Code 提供）
2. 使用 `jq` 解析并提取相关字段
3. 格式化并着色输出，用于终端显示

### 核心组件

- **c()** - ANSI 转义码颜色格式化函数
- **fmt()** - 数字格式化（大数字使用 k/M 后缀）
- **Unicode 符号** - 可视化元素（进度条填充、箭头、分隔符）

## 依赖项

- `jq` - JSON 解析器（脚本用 `command -v jq` 从 PATH 自动查找，需可用）
- 标准 Unix 工具（awk、sed、printf、git）
- Bash shell

## 使用方法

此脚本设计为在 Claude Code 配置中用作状态行钩子。从标准输入读取 JSON 并将格式化的状态行字符串输出到标准输出。

## 手动测试

```bash
echo '{"model":{"display_name":"Claude Opus 4.7"},"context_window":{"used_percentage":45,"remaining_percentage":55,"total_input_tokens":12000,"total_output_tokens":3000},"workspace":{"current_dir":"/path/to/project","project_dir":"/path/to/project"},"vim":{"mode":"NORMAL"}}' | ./statusline.sh
```
