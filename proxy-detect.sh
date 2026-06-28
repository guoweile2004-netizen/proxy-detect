#!/bin/bash
# ============================================================
# 代理端口自动检测脚本 v2
# 支持 SakuraCat 配置读取 + 端口探测双重检测
# 用法：source ~/.claude/proxy-detect.sh
# ============================================================

PROXY_COMMON_PORTS=(7890 7891 7892 7893 7897 10808 10809 2080 8080)
SAKURACAT_CONFIG="$APPDATA/SakuraCat/vortex.json"

# 先从 SakuraCat 配置中读取端口（最快，无需探测）
read_sakuracat_port() {
    if [ -f "$SAKURACAT_CONFIG" ]; then
        # 用 grep + sed 提取 proxy_port 值
        local port
        port=$(grep -o '"proxy_port": *[0-9]*' "$SAKURACAT_CONFIG" 2>/dev/null | grep -o '[0-9]*')
        if [ -n "$port" ]; then
            echo "$port"
            return 0
        fi
    fi
    return 1
}

# TCP 端口探测（兜底方案）
detect_proxy_port() {
    for port in "${PROXY_COMMON_PORTS[@]}"; do
        if timeout 1 bash -c "echo > /dev/tcp/127.0.0.1/$port" 2>/dev/null; then
            echo "$port"
            return 0
        fi
    done
    return 1
}

# 检测并设置代理
PROXY_PORT=""

# 优先级1：从 SakuraCat 配置读取
SC_PORT=$(read_sakuracat_port)
if [ -n "$SC_PORT" ]; then
    # 验证该端口确实在监听
    if timeout 1 bash -c "echo > /dev/tcp/127.0.0.1/$SC_PORT" 2>/dev/null; then
        PROXY_PORT="$SC_PORT"
        echo "[proxy-detect] SakuraCat 配置端口: $PROXY_PORT ✓"
    fi
fi

# 优先级2：TCP 端口探测
if [ -z "$PROXY_PORT" ]; then
    PROXY_PORT=$(detect_proxy_port)
    [ -n "$PROXY_PORT" ] && echo "[proxy-detect] 端口探测发现: $PROXY_PORT"
fi

# 应用代理设置
if [ -n "$PROXY_PORT" ]; then
    export HTTP_PROXY="http://127.0.0.1:$PROXY_PORT"
    export HTTPS_PROXY="http://127.0.0.1:$PROXY_PORT"
    export http_proxy="http://127.0.0.1:$PROXY_PORT"
    export https_proxy="http://127.0.0.1:$PROXY_PORT"
    export NO_PROXY="localhost,127.0.0.1,*.local"

    # 同步更新 git 代理配置
    CURRENT_GIT_PROXY=$(git config --global --get https.proxy 2>/dev/null || echo "")
    NEW_PROXY="http://127.0.0.1:$PROXY_PORT"
    if [ "$CURRENT_GIT_PROXY" != "$NEW_PROXY" ]; then
        git config --global https.proxy "$NEW_PROXY"
        git config --global http.proxy "$NEW_PROXY"
        echo "[proxy-detect] Git 代理已更新: $CURRENT_GIT_PROXY -> $NEW_PROXY"
    fi

    echo "[proxy-detect] 代理已设置: http://127.0.0.1:$PROXY_PORT"
else
    # 没有代理时清除设置，直连
    unset HTTP_PROXY HTTPS_PROXY http_proxy https_proxy
    git config --global --unset https.proxy 2>/dev/null
    git config --global --unset http.proxy 2>/dev/null
    echo "[proxy-detect] 未检测到代理，使用直连模式"
fi
