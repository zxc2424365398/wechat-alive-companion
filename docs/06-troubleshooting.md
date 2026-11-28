# 06 — 排障

## 微信进程没了

```bash
# 确认 sing-box 和 Xvfb 还在
pgrep -a sing-box
pgrep -a Xvfb

# 只重起微信（必须经 proxychains 走本地代理启动，微信自身没有代理设置）
DISPLAY=:99 nohup proxychains4 /usr/bin/wechat > /tmp/wechat.log 2>&1 &
```

## sing-box 掉了

```bash
# 先校验配置，再重起
sing-box check -c /root/sing-box.json
nohup sing-box run -c /root/sing-box.json > /tmp/sing-box.log 2>&1 &
```

重起后按上一条重起微信。如果配置是临时生成的（比如凭证轮换后要重建），先用最新凭证重新生成配置再启动。

## Xvfb 没了

```bash
nohup Xvfb :99 -screen 0 1280x800x24 > /tmp/xvfb.log 2>&1 &
```

然后按顺序重起 sing-box 和微信。

## 微信掉登录（停在扫码页）

桌面版微信没有账号密码登录，只能扫码：

1. 截屏拿到二维码（二维码约一分钟刷新一次，截图要新鲜）
2. 手机扫码，点确认登录
3. 看到主聊天界面才算登上；登录后可能弹版本说明窗，关掉它

## 发消息出现红色感叹号

先别反复重试。按顺序查：

1. sing-box 还在不在，出口代理凭证是不是过期了（凭证轮换是最常见原因）
2. 微信是不是还在线（截屏看界面）
3. 用最新凭证重建 sing-box 配置，重启 sing-box 和微信

## 消息发错了人

聊天列表按最新消息重排，点错是最常见的失误。预防：每次点开会话后看标题栏确认是那个人，再打字；打完字截图核对输入框内容再按回车。已经发错的，撤回不了就别慌，记下来告诉机主。

## 两个任务撞车了

输入框里出现混在一起的字：不要按回车，`Ctrl+A` + `BackSpace` 清掉，等另一个任务发完、输入框空了再发。

## 服务器重启

`/tmp` 下的东西会全清空（微信、sing-box、Xvfb、临时配置都没了），按这个顺序重建：

1. 装微信（安装包还在就不用重新下载）：`sudo dpkg -i WeChatLinux_x86_64.deb`
2. 起 Xvfb：`nohup Xvfb :99 -screen 0 1280x800x24 &`
3. 起 sing-box（配置如已过期先重建）
4. 起微信，重新扫码登录

建议：把 Xvfb + sing-box + 微信做成开机自启，省得每次重启都手动重建。

## 微信聊天记录读不到

正常现象。Linux 版微信的聊天库是加密的（SQLCipher/WCDB），直接读内容、未读数都做不到，只能盯数据库文件修改时间做粗信号，分不清收发、误触发多，不建议搭常驻盯梢。轮询截屏是目前最稳的办法，延迟无所谓，回得像人才重要。
