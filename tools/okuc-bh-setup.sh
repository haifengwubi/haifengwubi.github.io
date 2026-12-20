#!/bin/bash
# 在 okuc.net 上加“海峰笔画”下载栏目：https://okuc.net/haifengbihua/download/
# 每 10 分钟查一次 GitHub 上 haifengwubi/haifengbihua 的最新正式版，核对校验值无误才上线，各版本永久保留。
# 用法（root）：bash okuc-bh-setup.sh        可以重复运行；海峰五笔原有的栏目不受影响。
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "请用 root 运行" >&2; exit 1; }
for x in /usr/local/bin/okuc-dl-sync /etc/caddy/okuc.net.d; do
  [ -e "$x" ] || { echo "没找到 $x，请先装好海峰五笔的 okuc.net 配置" >&2; exit 1; }
done
id okucdl >/dev/null 2>&1 || { echo "没有 okucdl 用户，请先装好海峰五笔的 okuc.net 配置" >&2; exit 1; }

REPO=haifengwubi/haifengbihua
ROOT=/srv/okuc-bh
HOME_URL=https://github.com/$REPO

# 同步脚本：照海峰五笔的那一份，只换名称和链接
sed -e 's|回到海峰五笔主页|海峰笔画仓库|g' \
    -e 's|海峰五笔主页|海峰笔画仓库|g' \
    -e "s|https://okuc.net/haifengwubi/|$HOME_URL|g" \
    -e 's|海峰五笔|海峰笔画|g' \
    /usr/local/bin/okuc-dl-sync > /usr/local/bin/.okuc-bh-sync.new
if grep -q '海峰五笔\|okuc.net/haifengwubi' /usr/local/bin/.okuc-bh-sync.new || ! bash -n /usr/local/bin/.okuc-bh-sync.new; then
  rm -f /usr/local/bin/.okuc-bh-sync.new; echo "生成同步脚本时出错，没有改动任何东西" >&2; exit 1
fi
chmod 755 /usr/local/bin/.okuc-bh-sync.new
mv -f /usr/local/bin/.okuc-bh-sync.new /usr/local/bin/okuc-bh-sync

mkdir -p "$ROOT/www" "$ROOT/tmp"
chown -R okucdl: "$ROOT"

cat > /etc/caddy/okuc.net.d/haifengbihua.caddy <<CADDY
# 海峰笔画（由 okuc-bh-setup.sh 生成，重新运行时会覆盖）
# /haifengbihua/download/ 是下载，取自 GitHub 上的正式版；/haifengbihua/ 转到 GitHub 仓库。
redir /haifengbihua $HOME_URL 302
redir /haifengbihua/ $HOME_URL 302
redir /haifengbihua/download /haifengbihua/download/ 308

handle_path /haifengbihua/download/* {
	root * $ROOT/www
	@meta path / /index.html /latest.json
	handle @meta {
		header Cache-Control "no-cache"
		file_server
	}
	handle {
		header Cache-Control "public, max-age=300"
		file_server
	}
}
CADDY

cat > /etc/systemd/system/okuc-bh-sync.service <<UNIT
[Unit]
Description=海峰笔画：从 GitHub 同步最新版下载
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=okucdl
Nice=10
Environment=REPO=$REPO ROOT=$ROOT
ExecStart=/usr/local/bin/okuc-bh-sync
UNIT
cat > /etc/systemd/system/okuc-bh-sync.timer <<'UNIT'
[Unit]
Description=海峰笔画：每 10 分钟同步一次下载

[Timer]
OnBootSec=3min
OnUnitActiveSec=10min
RandomizedDelaySec=60

[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload

caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1 \
  || { rm -f /etc/caddy/okuc.net.d/haifengbihua.caddy; echo "Caddy 配置校验没通过，已撤下海峰笔画栏目" >&2; exit 1; }
systemctl reload caddy
systemctl enable --now okuc-bh-sync.timer >/dev/null
systemctl start okuc-bh-sync.service || true
journalctl -u okuc-bh-sync --since=-5min --no-pager -o cat | tail -n 3
ls -l "$ROOT/www"
echo "海峰笔画下载：https://okuc.net/haifengbihua/download/"
