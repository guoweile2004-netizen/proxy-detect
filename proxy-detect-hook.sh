#!/bin/bash
# ============================================================
# SessionStart Hook 版代理检测 + 残留清理
# 在 Claude Code 每次启动时自动运行
# ============================================================

source "$HOME/.claude/proxy-detect.sh"

# 如果没有检测到代理，额外执行残留清理确保万无一失
if [ -z "$PROXY_PORT" ]; then
    source "$HOME/.claude/proxy-cleanup.sh"
fi

# 如果有 CLAUDE_ENV_FILE，写入代理环境变量供 bash 工具使用
if [ -n "$CLAUDE_ENV_FILE" ] && [ -f "$CLAUDE_ENV_FILE" ] || [ ! -f "$CLAUDE_ENV_FILE" ]; then
    if [ -n "$HTTP_PROXY" ]; then
        echo "export HTTP_PROXY=$HTTP_PROXY" >> "$CLAUDE_ENV_FILE" 2>/dev/null
        echo "export HTTPS_PROXY=$HTTPS_PROXY" >> "$CLAUDE_ENV_FILE" 2>/dev/null
    fi
fi
