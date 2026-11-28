# 01 — 服务器准备

## 机器要求

- 一台 Ubuntu 22.04 / 24.04 云服务器，1 核 2GB 内存就能跑（实测微信约 300MB 内存、Xvfb 约 70MB）
- 能 SSH 登录，有 root 或 sudo 权限
- 微信登录只认扫码，没有账号密码登录这一说，部署时人在手机边上，能随时扫码

## 装依赖

```bash
sudo apt-get update
sudo apt-get install -y xvfb xdotool imagemagick libpulse0 curl unzip
```

- `xvfb`：虚拟显示器，微信跑在上面
- `xdotool`：模拟鼠标键盘，发消息全靠它
- `imagemagick`：提供 `import` 命令，用来截屏看微信界面
- `libpulse0`：缺了它微信启动会因为找不到 `libpulse.so.0` 直接崩掉

## 装 Linux 版微信

去微信官网下载 Linux 版安装包（`WeChatLinux_x86_64.deb`，约 230MB）：

```bash
sudo dpkg -i WeChatLinux_x86_64.deb
sudo apt-get install -f -y
```

装完确认二进制在：

```bash
which wechat
```

## 装 sing-box

sing-box 用来把微信流量接进你的出网代理（节点自备，VLESS / Trojan 等都行，配置见 `docs/02-network-proxy.md`）。

```bash
# 去 https://github.com/SagerNet/sing-box/releases 下对应版本的 linux-amd64 包
# 1.14.x 实测可用，注意 sing-box 1.14 的 DNS 配置格式和老版本不一样
tar -xzf sing-box-*-linux-amd64.tar.gz
sudo cp sing-box-*/sing-box /usr/local/bin/sing-box
sing-box version
```

## 目录约定

```text
/root/sing-box.json            # sing-box 配置（填好真实值，只留服务器上，不进仓库）
/root/.proxychains/proxychains.conf
~/wechat-assistant/            # 人格与记忆文件放这里
```

## 先跑起来（手动验证一次）

```bash
# 1. 起虚拟显示器
nohup Xvfb :99 -screen 0 1280x800x24 > /tmp/xvfb.log 2>&1 &

# 2. 起 sing-box（配置先按 docs/02 配好）
nohup sing-box run -c /root/sing-box.json > /tmp/sing-box.log 2>&1 &

# 3. 经代理起微信
DISPLAY=:99 nohup proxychains4 /usr/bin/wechat > /tmp/wechat.log 2>&1 &

# 4. 截屏看是不是扫码页
DISPLAY=:99 import -window root /tmp/wx-check.png
```

把 `/tmp/wx-check.png` 传回来看：是二维码就拿手机扫，点确认登录；看到主聊天界面才算登上。登录后可能弹一个版本说明窗，挡住界面，关掉它再操作。

也可以直接用 `scripts/start-wechat.sh`，它把上面 1–3 步串起来了。
