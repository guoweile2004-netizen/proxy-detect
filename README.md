# 🔍 proxy-detect

> 自动检测代理端口 + 一键清理残留，专治"切回直连后 API 报错"

Automatic proxy port detection + one-click residual cleanup. Tired of "API error" after switching back to direct connection? This is for you.

---

## 能干什么 / What it does

| 功能 | 说明 |
|------|------|
| **自动检测代理** | 从配置文件读取 + TCP 端口探测，自动识别代理端口 |
| **自动设置环境变量** | 检测到代理后设置 `HTTP_PROXY` / `HTTPS_PROXY` |
| **残留一键清理** | 关掉代理后，一键清除所有残留的环境变量、Git/NPM 代理配置 |
| **SessionStart Hook** | 配合 Claude Code，每次启动自动检测/清理 |

## 快速开始 / Quick Start

### 安装

```bash
git clone https://github.com/guoweile2004-netizen/proxy-detect.git
cd proxy-detect
bash install.sh
```

### 使用

```bash
# 检测并应用代理（每次打开终端自动执行即可）
source ~/.claude/proxy-detect.sh

# 一键清理所有代理残留
source ~/.claude/proxy-cleanup.sh
```

### 配合 Claude Code

安装后，Claude Code 每次启动会自动检测并清理：

```json
// ~/.claude/settings.local.json
{
  "hooks": {
    "SessionStart": [{
      "matcher": "startup",
      "hooks": [{
        "type": "command",
        "command": "bash \"$HOME/.claude/proxy-detect-hook.sh\"",
        "timeout": 5000
      }]
    }]
  }
}
```

## 支持的代理软件 / Supported Proxy Software

| 软件 | 检测方式 |
|------|----------|
| SakuraCat | 读取 `vortex.json` 配置文件 |
| Clash / V2Ray / 其他 | TCP 端口探测 (`7890-7897`, `10808-10809`, `2080`, `8080`) |

## 脚本说明 / Scripts

| 文件 | 作用 |
|------|------|
| `proxy-detect.sh` | 核心检测逻辑，source 后自动设置/清除代理 |
| `proxy-cleanup.sh` | 强力清理工具，清除所有代理残留 |
| `proxy-detect-hook.sh` | Claude Code SessionStart Hook，启动时自动运行 |
| `install.sh` | 一键安装到 `~/.claude/` |

## 清理范围 / Cleanup Scope

- ✅ `HTTP_PROXY` / `HTTPS_PROXY` / `http_proxy` / `https_proxy` / `ALL_PROXY`
- ✅ Git `http.proxy` / `https.proxy`
- ✅ npm `proxy` / `https-proxy`
- ✅ Windows 系统级代理变量检测提醒

## 许可证 / License

MIT © 2026
