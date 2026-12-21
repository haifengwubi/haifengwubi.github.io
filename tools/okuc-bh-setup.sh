#!/bin/bash
# 在 okuc.net 上加“海峰笔画”的主页和下载栏目：
#   主页 https://okuc.net/haifengbihua/ ：取自主页仓库 main 分支的 haifengbihua/ 目录，与海峰五笔主页同一份同步；
#   下载 https://okuc.net/haifengbihua/download/ ：每 10 分钟查一次 GitHub 上 haifengwubi/haifengbihua 的最新正式版，
#        核对校验值无误才上线，各版本永久保留。
# 用法（root）：bash okuc-bh-setup.sh        可以重复运行；海峰五笔原有的栏目不受影响。
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "请用 root 运行" >&2; exit 1; }
for x in /usr/local/bin/okuc-dl-sync /etc/caddy/okuc.net.d; do
  [ -e "$x" ] || { echo "没找到 $x，请先装好海峰五笔的 okuc.net 配置" >&2; exit 1; }
done
id okucdl >/dev/null 2>&1 || { echo "没有 okucdl 用户，请先装好海峰五笔的 okuc.net 配置" >&2; exit 1; }

REPO=haifengwubi/haifengbihua
ROOT=/srv/okuc-bh
SITE=/srv/okuc-site
HOME_URL=https://okuc.net/haifengbihua/
[ -f "$SITE/current/haifengbihua/index.html" ] || {
  echo "同步来的主页里还没有 haifengbihua/index.html：请先把它并进主页仓库的 main，等 10 分钟同步过来再运行" >&2; exit 1; }

# 同步脚本：照海峰五笔的那一份，换名称、链接，连仓库和目录的缺省值也换掉（手动运行时不会动到海峰五笔的下载目录）
sed -e "s|https://okuc.net/haifengwubi/|$HOME_URL|g" \
    -e 's|海峰五笔|海峰笔画|g' \
    -e "s|REPO=\${REPO:-haifengwubi/haifengwubi}|REPO=\${REPO:-$REPO}|" \
    -e "s|ROOT=\${ROOT:-/srv/okuc-dl}|ROOT=\${ROOT:-$ROOT}|" \
    /usr/local/bin/okuc-dl-sync > /usr/local/bin/.okuc-bh-sync.new
if grep -q '海峰五笔\|okuc.net/haifengwubi\|REPO:-haifengwubi/haifengwubi\|ROOT:-/srv/okuc-dl' /usr/local/bin/.okuc-bh-sync.new \
   || ! grep -qF "REPO=\${REPO:-$REPO}" /usr/local/bin/.okuc-bh-sync.new \
   || ! grep -qF "ROOT=\${ROOT:-$ROOT}" /usr/local/bin/.okuc-bh-sync.new \
   || ! bash -n /usr/local/bin/.okuc-bh-sync.new; then
  rm -f /usr/local/bin/.okuc-bh-sync.new; echo "生成同步脚本时出错，没有改动任何东西" >&2; exit 1
fi
chmod 755 /usr/local/bin/.okuc-bh-sync.new
mv -f /usr/local/bin/.okuc-bh-sync.new /usr/local/bin/okuc-bh-sync

mkdir -p "$ROOT/www" "$ROOT/tmp"
chown -R okucdl: "$ROOT"

# 线上那一份先留底：新写的校验不过，就原样恢复，下载栏目不受影响
CONF=/etc/caddy/okuc.net.d/haifengbihua.caddy
BAK=
if [ -f "$CONF" ]; then BAK=$(mktemp /tmp/haifengbihua.caddy.XXXXXX); cp -p "$CONF" "$BAK"; fi
cat > "$CONF" <<CADDY
# 海峰笔画（由 okuc-bh-setup.sh 生成，重新运行时会覆盖）
# /haifengbihua/ 是主页，取自主页仓库的 haifengbihua/ 目录；/haifengbihua/download/ 是下载，取自 GitHub 上的正式版。
redir /haifengbihua /haifengbihua/ 308
redir /haifengbihua/download /haifengbihua/download/ 308
# 主页仓库整份同步在海峰五笔名下，海峰笔画的页面不从 /haifengwubi/ 下打开
redir /haifengwubi/haifengbihua /haifengbihua/ 301
redir /haifengwubi/haifengbihua/* /haifengbihua/ 301

handle_path /haifengbihua/download/* {
	root * $ROOT/www
	@meta path / /index.html /latest.json
	handle @meta {
		header Cache-Control "no-cache"
		header /latest.json Access-Control-Allow-Origin *
		file_server
	}
	handle {
		header Cache-Control "public, max-age=300"
		file_server
	}
}

handle_path /haifengbihua/* {
	root * $SITE/current/haifengbihua
	@missing not file {path} {path}/index.html
	handle @missing {
		header Cache-Control "no-cache"
		rewrite * /404.html
		file_server {
			status 404
		}
	}
	handle {
		header Cache-Control "public, max-age=300"
		file_server {
			hide .*
		}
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

if ! out=$(caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile 2>&1); then
  printf '%s\n' "$out" | tail -n 20 >&2
  if [ -n "$BAK" ]; then
    mv -f "$BAK" "$CONF"; echo "Caddy 配置校验没通过（报错见上）：已恢复原来那一份，没有重载，线上照旧" >&2
  else
    rm -f "$CONF"; echo "Caddy 配置校验没通过（报错见上）：已撤下新写的这一份，没有重载" >&2
  fi
  exit 1
fi
[ -n "$BAK" ] && rm -f "$BAK"
systemctl reload caddy
systemctl enable --now okuc-bh-sync.timer >/dev/null
systemctl start okuc-bh-sync.service || true
journalctl -u okuc-bh-sync --since=-5min --no-pager -o cat | tail -n 3
ls -l "$ROOT/www"
# 自己取一次，看成没成：两项都应是 200
sleep 2
for u in https://okuc.net/haifengbihua/ https://okuc.net/haifengbihua/download/latest.json; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$u" || true)
  echo "${code:-000}  $u"
done
v=$(curl -s --max-time 20 https://okuc.net/haifengbihua/download/latest.json | tr -d '\n' | sed -n 's/.*"version"[^"]*"\([^"]*\)".*/\1/p')
echo "下载点上的版本：${v:-（没取到）}"
echo "海峰笔画主页：https://okuc.net/haifengbihua/"
echo "海峰笔画下载：https://okuc.net/haifengbihua/download/"
