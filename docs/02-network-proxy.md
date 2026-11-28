# 02 — 出网代理

微信本身没有代理设置，所以用 sing-box 在本地起一个 SOCKS 入口，再用 proxychains 把微信进程的流量接进去。

链路是这样：

```text
微信进程 → proxychains → SOCKS 127.0.0.1:7891 → sing-box → 你的出网节点 → 微信服务器
```

## sing-box 配置

模板在 `config/sing-box.json.example`，复制一份改名叫 `sing-box.json`，把占位符换成你自己的节点信息：

```bash
cp config/sing-box.json.example /root/sing-box.json
```

关键点：

- 入站：`mixed`，监听 `127.0.0.1:7891`，只给本机微信用，不要对外暴露
- 出站：按你的节点类型填（模板里是 VLESS + Reality 的写法，Trojan / VMess 照 sing-box 文档换出站段）
- DNS：sing-box 1.14 的 DNS 服务器要用新格式，`route` 里要配 `default_domain_resolver`，否则微信域名可能解析失败
- 写完先校验：`sing-box check -c /root/sing-box.json`，通过再启动

## proxychains 配置

模板在 `config/proxychains.conf.example`，复制到 `/root/.proxychains/proxychains.conf`：

```bash
mkdir -p /root/.proxychains
cp config/proxychains.conf.example /root/.proxychains/proxychains.conf
```

核心就两行：`strict_chain` + `socks5 127.0.0.1 7891`。

## 验证出口

```bash
# 经代理出去，看出口 IP 是不是你的节点
proxychains4 -q curl -s https://api.ipify.org

# 不经代理，看服务器本身的 IP（对照用）
curl -s https://api.ipify.org
```

两个结果不一样，说明代理链路通了。再用微信发一条消息验证（见 `docs/03-send-method.md`）。

## 凭证轮换

很多代理服务的凭证会定期轮换。表现是：微信突然掉线、发消息出现红色感叹号、新连接全部失败。这时候不要怀疑微信本身，先用最新的凭证重新生成 sing-box 配置，重启 sing-box 和微信；如果已经掉登录了，重新扫码。

建议：不要把凭证值写进任何会进仓库的文件，配置模板里只留占位符。
