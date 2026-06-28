#!/bin/bash
# ============================================================
# proxy-detect 安装脚本
# 将脚本安装到 ~/.claude/ 目录
# ============================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/.claude"

echo "========================================"
echo "  proxy-detect 安装"
echo "========================================"
echo ""

# 确保安装目录存在
mkdir -p "$INSTALL_DIR"

# 复制脚本
echo "安装脚本到 $INSTALL_DIR ..."
cp "$SCRIPT_DIR/proxy-detect.sh" "$INSTALL_DIR/proxy-detect.sh"
cp "$SCRIPT_DIR/proxy-cleanup.sh" "$INSTALL_DIR/proxy-cleanup.sh"
cp "$SCRIPT_DIR/proxy-detect-hook.sh" "$INSTALL_DIR/proxy-detect-hook.sh"

# 设置可执行权限
chmod +x "$INSTALL_DIR/proxy-detect.sh"
chmod +x "$INSTALL_DIR/proxy-cleanup.sh"
chmod +x "$INSTALL_DIR/proxy-detect-hook.sh"

echo ""

# 检查是否已有 SessionStart hook
NEEDS_HOOK=true
SETTINGS_FILE=""
for f in "$INSTALL_DIR/settings.local.json" "$INSTALL_DIR/settings.json"; do
    if [ -f "$f" ]; then
        if grep -q "proxy-detect-hook" "$f" 2>/dev/null; then
            NEEDS_HOOK=false
            SETTINGS_FILE="$f"
            echo "✅ Hook 已存在于 $SETTINGS_FILE"
            break
        fi
    fi
done

if [ "$NEEDS_HOOK" = true ]; then
    echo ""
    echo "⚠️  需要手动添加 SessionStart Hook，将以下配置合并到 settings.local.json："
    echo ""
    echo '  "hooks": {'
    echo '    "SessionStart": [{'
    echo '      "matcher": "startup",'
    echo '      "hooks": [{'
    echo '        "type": "command",'
    echo '        "command": "bash \"$HOME/.claude/proxy-detect-hook.sh\"",'
    echo '        "timeout": 5000'
    echo '      }]'
    echo '    }]'
    echo '  }'
fi

echo ""
echo "========================================"
echo "  ✅ 安装完成！"
echo "========================================"
echo ""
echo "手动测试:"
echo "  source ~/.claude/proxy-detect.sh    # 检测代理"
echo "  source ~/.claude/proxy-cleanup.sh   # 清理残留"
