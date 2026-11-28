#!/bin/bash
# 检查微信 / sing-box / Xvfb 是否在跑
# 用法：bash check-health.sh，三个都 OK 才返回 0

ok=1

for proc in wechat sing-box Xvfb; do
  if pgrep -x "$proc" > /dev/null; then
    echo "OK   $proc ($(pgrep -x "$proc" | head -1))"
  else
    echo "DOWN $proc"
    ok=0
  fi
done

if [ "$ok" -eq 1 ]; then
  echo "all running"
  exit 0
else
  echo "something is down, see docs/06-troubleshooting.md"
  exit 1
fi
