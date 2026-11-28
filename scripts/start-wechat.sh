#!/bin/bash
# 启动 Xvfb + sing-box + 微信（按顺序）
# 首次使用前先按 docs/01 和 docs/02 把配置配好
# 用法：bash start-wechat.sh

set -e

# 1. 虚拟显示器
if ! pgrep -x Xvfb > /dev/null; then
  nohup Xvfb :99 -screen 0 1280x800x24 > /tmp/xvfb.log 2>&1 &
  echo "Xvfb started"
fi

# 2. sing-box（配置在 /root/sing-box.json）
if ! pgrep -x sing-box > /dev/null; then
  sing-box check -c /root/sing-box.json
  nohup sing-box run -c /root/sing-box.json > /tmp/sing-box.log 2>&1 &
  echo "sing-box started"
fi

# 3. 微信（必须经 proxychains 走本地代理启动）
if ! pgrep -x wechat > /dev/null; then
  DISPLAY=:99 nohup proxychains4 /usr/bin/wechat > /tmp/wechat.log 2>&1 &
  echo "wechat started"
fi

sleep 3
bash "$(dirname "$0")/check-health.sh"

echo "截屏确认是不是扫码页："
echo "  DISPLAY=:99 import -window root /tmp/wx-check.png"
