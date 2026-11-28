# 微信聊天助手部署指南

在云服务器上跑一个 Linux 版微信，用定时任务 + 人格记忆文件，让一个 AI 助手在微信里像真人一样陪人聊天、回消息。

这套东西 2026 年 11 月在 Ubuntu 服务器上实测跑通过：微信常驻在线、每 3 分钟查一次新消息并回复、每 30 分钟主动发消息、每小时陪家人聊几句。

## 这套东西由什么组成

| 部分 | 说明 |
| --- | --- |
| Linux 版微信 | 官方 Linux 客户端，跑在 Xvfb 虚拟显示器上，用扫码登录 |
| sing-box + proxychains | 微信流量走本地 SOCKS 代理出网（见 `docs/02-network-proxy.md`） |
| xdotool 发消息 | 用键盘模拟在微信窗口里打字、回车发送（见 `docs/03-send-method.md`） |
| 人格与记忆文件 | `persona.md` / `memory.md` / `state.md` / `context.md`，冷启动时按顺序读入（见 `docs/04-persona-and-memory.md`） |
| 三个定时任务 | 回消息、主动发消息、陪家人聊天（见 `docs/05-scheduled-tasks.md`） |

## 部署顺序

1. `docs/01-server-setup.md` — 准备服务器，装微信、Xvfb、xdotool、sing-box
2. `docs/02-network-proxy.md` — 配好出网代理，确认微信能登录
3. `docs/03-send-method.md` — 验证发消息的流程
4. `docs/04-persona-and-memory.md` — 写你自己的人格和记忆文件
5. `docs/05-scheduled-tasks.md` — 把三个定时任务接进你的调度器
6. `docs/06-troubleshooting.md` — 掉线、撞车、凭证过期时查这里

## 安全红线（必读）

- **只用小号跑这套东西，不要用主号。** UI 自动化 + 常驻登录有封号风险，拿小号试。
- **这个仓库里没有任何真实信息。** 所有配置都是 `.example` 模板，里面的服务器地址、UUID、密钥、微信号、手机号全是占位符，填你自己的。
- **永远不要把填好真实值的配置文件提交到 Git。** `.gitignore` 已经把常见配置文件名拦住了，提交前自己再检查一遍。
- **不要把聊天记录、记忆文件填好内容的版本发出来。** `config/` 里的只是空模板，你自己的那份留在本地。
- 微信聊天记录存在本地数据库里，是加密的（SQLCipher/WCDB），读不到明文，只能靠截屏看界面。这是这套方案只能轮询、不能实时推送的原因。

## 目录结构

```text
.
├── README.md
├── LICENSE
├── .gitignore
├── config/
│   ├── sing-box.json.example      # sing-box 配置模板
│   ├── proxychains.conf.example   # proxychains 配置模板
│   ├── persona.md.example         # 固定人格模板
│   ├── memory.md.example          # 长期记忆模板
│   ├── state.md.example           # 近期状态模板
│   └── context.md.example         # 当前状态模板
├── docs/
│   ├── 01-server-setup.md
│   ├── 02-network-proxy.md
│   ├── 03-send-method.md
│   ├── 04-persona-and-memory.md
│   ├── 05-scheduled-tasks.md
│   └── 06-troubleshooting.md
└── scripts/
    ├── check-health.sh            # 检查微信 / sing-box / Xvfb 是否在跑
    └── start-wechat.sh            # 启动 Xvfb + sing-box + 微信
```

## 免责

这套方案用的是微信官方 Linux 客户端 + 系统级 UI 自动化，没有碰微信协议，也没有破解、改包、抓包。但自动化操作本身不在微信官方支持范围内，账号有被限制登录的风险，自行评估。不要用它发广告、群发、骚扰别人。

**禁止用于违法用途：** 严禁将本方案用于诈骗（包括但不限于杀猪盘、情感诈骗、投资诈骗）、冒充他人身份、欺骗他人钱财、发送钓鱼或欺诈信息，以及任何其他违法犯罪活动。本项目仅供个人学习与私人陪伴使用。任何人使用本方案从事违法行为，责任由使用者本人全部承担，与作者无关。
