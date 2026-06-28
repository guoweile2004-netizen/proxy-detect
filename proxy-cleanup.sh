#!/bin/bash
# ============================================================
# 代理一键清理脚本
# 用法: source ~/.claude/proxy-cleanup.sh
# 或者: bash ~/.claude/proxy-cleanup.sh
# ============================================================

echo "========================================"
echo "  代理残留清理工具"
echo "========================================"

CLEANED=0

# 1. 清除当前 shell 的所有代理环境变量
echo ""
echo "[1/4] 清除环境变量..."
for var in HTTP_PROXY HTTPS_PROXY http_proxy https_proxy ALL_PROXY all_proxy NO_PROXY no_proxy; do
    if [ -n "${!var}" ]; then
        echo "  移除: $var=${!var}"
        unset $var
        CLEANED=$((CLEANED + 1))
    fi
done
# 也清除大写带 X 的变体
for var in HTTP_PROXY HTTPS_PROXY HTTP_PROXY HTTP_PROXY; do
    unset $var 2>/dev/null
done

# 2. 清除 git 代理配置
echo ""
echo "[2/4] 清除 Git 代理配置..."
GIT_HTTP=$(git config --global --get http.proxy 2>/dev/null)
GIT_HTTPS=$(git config --global --get https.proxy 2>/dev/null)

if [ -n "$GIT_HTTP" ] || [ -n "$GIT_HTTPS" ]; then
    [ -n "$GIT_HTTP" ] && echo "  移除: git http.proxy=$GIT_HTTP"
    [ -n "$GIT_HTTPS" ] && echo "  移除: git https.proxy=$GIT_HTTPS"
    git config --global --unset http.proxy 2>/dev/null
    git config --global --unset https.proxy 2>/dev/null
    CLEANED=$((CLEANED + 1))
else
    echo "  Git 无代理配置 ✓"
fi

# 3. 检查并警告 Windows 系统级环境变量（bash 无法直接修改 Windows 环境变量）
echo ""
echo "[3/4] 检查 Windows 系统级代理变量..."
WIN_VARS=$(cmd.exe /c "set" 2>/dev/null | grep -iE "HTTP_PROXY|HTTPS_PROXY|ALL_PROXY" || true)
if [ -n "$WIN_VARS" ]; then
    echo "  ⚠️  发现 Windows 系统级代理变量残留:"
    echo "$WIN_VARS" | while IFS= read -r line; do
        echo "     $line"
    done
    echo ""
    echo "  请手动删除: 系统属性 → 高级 → 环境变量"
    echo "  或者运行: setx HTTP_PROXY \"\" && setx HTTPS_PROXY \"\""
    CLEANED=$((CLEANED + 1))
else
    echo "  Windows 系统级无代理变量 ✓"
fi

# 4. 清除可能的 npm / yarn 代理（如果有）
echo ""
echo "[4/4] 清除其他工具代理..."
NPM_PROXY=$(npm config get proxy 2>/dev/null || true)
NPM_HTTPS_PROXY=$(npm config get https-proxy 2>/dev/null || true)
if [ "$NPM_PROXY" != "null" ] && [ "$NPM_PROXY" != "undefined" ] && [ -n "$NPM_PROXY" ]; then
    echo "  移除: npm proxy=$NPM_PROXY"
    npm config delete proxy 2>/dev/null
    CLEANED=$((CLEANED + 1))
fi
if [ "$NPM_HTTPS_PROXY" != "null" ] && [ "$NPM_HTTPS_PROXY" != "undefined" ] && [ -n "$NPM_HTTPS_PROXY" ]; then
    echo "  移除: npm https-proxy=$NPM_HTTPS_PROXY"
    npm config delete https-proxy 2>/dev/null
    CLEANED=$((CLEANED + 1))
fi
if [ "$NPM_PROXY" = "null" ] || [ "$NPM_PROXY" = "undefined" ] || [ -z "$NPM_PROXY" ]; then
    echo "  npm 无代理配置 ✓"
fi

# 总结
echo ""
echo "========================================"
if [ $CLEANED -gt 0 ]; then
    echo "  ✅ 已清理 $CLEANED 项代理残留"
else
    echo "  ✅ 未发现代理残留，一切正常"
fi
echo "========================================"

# 输出版本号标记，供 Claude 上下文识别
echo "[proxy-cleanup] 代理清理完成，当前为直连模式"
