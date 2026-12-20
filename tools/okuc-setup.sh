#!/bin/bash
# okuc.net 服务器与海峰五笔栏目安装脚本（Ubuntu / Debian）
#
# 用法（以 root 运行）：
#   安装或更新：bash okuc-setup.sh
#   卸载海峰五笔栏目：bash okuc-setup.sh --remove
# 可选参数（环境变量）：DOMAIN=okuc.net  PORT=443  CAP_GB=200
#
# okuc.net 是通用域名。海峰五笔从 10.0 起只占 /haifengwubi/ 及其下的路径；/Software/ 留给 9.5.1 及以前的旧资料，
# 按原路径放在 /srv/okuc-root/Software/ 下；根目录等留给以后的个人博客等用途。
#
# 做的事：
#   1. 装 Caddy（官方软件源）。网站只用 TCP 80 和 443：80 用来申请 HTTPS 证书、把 http 转到 https，
#      443 提供网页。不开 HTTP/3，不占 UDP 端口。Docker 和代理的设置一概不动。
#      网站放在 Cloudflare 代理之后，本机 IP 不出现在域名记录里。www.okuc.net 转到 okuc.net。
#   2. Caddy 配置分层存放，以后加别的网站或栏目互不干扰：
#        /etc/caddy/Caddyfile                     总入口：全局设置，引入 sites/ 下各域名的配置
#        /etc/caddy/sites/okuc.net.caddy          okuc.net：证书、日志、压缩，引入 okuc.net.d/ 下各栏目
#        /etc/caddy/okuc.net.d/haifengwubi.caddy  海峰五笔栏目，连同旧资料的地址 /Software/
#        /etc/caddy/okuc.net.d/root.caddy         根目录：暂时把 okuc.net/ 转到 /haifengwubi/，其余取 /srv/okuc-root 下的静态文件
#      重新运行本脚本只重写海峰五笔栏目；其余几个文件已存在就不动，可以自行修改。
#   3. 海峰五笔主页 https://okuc.net/haifengwubi/ ：每 10 分钟查一次 GitHub 上主页仓库的 main 分支，
#      有更新就取下整份文件，齐全才换上。macOS 安装脚本在 https://okuc.net/haifengwubi/mac.sh 。
#   4. 海峰五笔下载 https://okuc.net/haifengwubi/download/ ：每 10 分钟查一次 GitHub 上的最新正式版，
#      有新版就下载全部文件，逐个核对大小和 SHA-256，无误才上线；各版本永久保留，每版一个目录，附文件清单。
#      最新版：/haifengwubi/download/文件名；指定版本：/haifengwubi/download/v版本号/文件名。
#   5. 旧资料按原路径放在 /srv/okuc-root/Software/ 下，照原地址下载；直接打开 /Software/ 或文件不存在时，转到海峰五笔主页。
#   6. 每小时统计本月 okuc.net 发出的流量，超过上限（默认 200 GB）就把海峰五笔的下载转到 GitHub，下月 1 日自动恢复。
set -euo pipefail

DOMAIN=${DOMAIN:-okuc.net}
PORT=${PORT:-443}
[ -n "${CAP_GB:-}" ] && CAP_GB_SET=1
CAP_GB=${CAP_GB:-200}
REPO=haifengwubi/haifengwubi
ROOT=/srv/okuc-dl
SITE=/srv/okuc-site
CONF=/etc/okuc-dl

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { printf '\n\033[31m%s\033[0m\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "请用 root 运行：sudo bash $0"

# ---------------------------------------------------------------- 卸载
if [ "${1:-}" = "--remove" ]; then
  say "卸载海峰五笔栏目（Caddy 和 okuc.net 的其余部分保留）"
  systemctl disable --now okuc-site-sync.timer okuc-dl-sync.timer okuc-dl-cap.timer 2>/dev/null || true
  rm -f /etc/systemd/system/okuc-{site-sync,dl-sync,dl-cap}.{service,timer}
  systemctl daemon-reload
  rm -f /usr/local/bin/okuc-site-sync /usr/local/bin/okuc-dl-sync /usr/local/bin/okuc-dl-cap
  rm -f /etc/caddy/okuc.net.d/haifengwubi.caddy /etc/caddy/okuc.net.d/software.caddy /etc/caddy/okuc-dl-serve.caddy /etc/caddy/okuc-dl-capped.caddy /etc/caddy/okuc-dl-mode.caddy
  if systemctl is-active --quiet caddy 2>/dev/null; then systemctl reload caddy || true; fi
  rm -rf "$CONF" "$ROOT" "$SITE"
  userdel okucdl 2>/dev/null || true
  say "已卸载。"
  exit 0
fi

# ---------------------------------------------------------------- 检查
. /etc/os-release
[ "${ID:-}" = ubuntu ] || [ "${ID:-}" = debian ] || die "本脚本只支持 Ubuntu 和 Debian，这台机器是 ${PRETTY_NAME:-未知系统}。"

say "检查端口"
port_busy() { grep -q . <<<"$(ss -Htln "sport = :$1")"; }
first_run=1
[ -f "$CONF/installed" ] && first_run=0
for p in 80 "$PORT"; do
  if port_busy "$p"; then
    if [ "$first_run" -eq 0 ] && grep -q caddy <<<"$(ss -Htlnp "sport = :$p")"; then
      continue        # 重复运行时，端口是我们自己的 Caddy 占着
    fi
    ss -Htlnp "sport = :$p" >&2 || true
    die "$p 端口已被占用（见上面的进程），没有做任何改动。"
  fi
done
echo "80 和 $PORT 端口空着。"

if [ "$first_run" -eq 1 ] && dpkg -s caddy >/dev/null 2>&1; then
  die "这台机器上已经装了 Caddy。为免打乱现有网站，脚本停在这里，没有做任何改动。"
fi

# ---------------------------------------------------------------- 安装 Caddy 与工具
say "安装 Caddy 和所需工具"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq curl jq ca-certificates gnupg >/dev/null
if ! dpkg -s caddy >/dev/null 2>&1; then
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' \
    | gpg --dearmor --yes -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
  curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' \
    > /etc/apt/sources.list.d/caddy-stable.list
  chmod o+r /usr/share/keyrings/caddy-stable-archive-keyring.gpg /etc/apt/sources.list.d/caddy-stable.list
  apt-get update -qq
  mkdir -p "$CONF"
  apt-get install -y -qq caddy >/dev/null
  touch "$CONF/caddy-installed-by-us"
fi
mkdir -p "$CONF"
# 第一次安装，或运行时另给了 CAP_GB，才写入流量上限
if [ ! -f "$CONF/cap-gb" ] || [ -n "${CAP_GB_SET:-}" ]; then echo "$CAP_GB" > "$CONF/cap-gb"; fi

# ---------------------------------------------------------------- 用户与目录
id okucdl >/dev/null 2>&1 || useradd --system --home-dir "$ROOT" --shell /usr/sbin/nologin okucdl
mkdir -p "$ROOT/www" "$ROOT/tmp" "$SITE/tmp"
chown -R okucdl:okucdl "$ROOT" "$SITE"
chmod 755 "$ROOT" "$ROOT/www" "$SITE"
chmod 700 "$ROOT/tmp" "$SITE/tmp"

# ---------------------------------------------------------------- 主页同步脚本
cat > /usr/local/bin/okuc-site-sync <<'SITESYNC'
#!/bin/bash
# 从 GitHub 同步主页：有新提交才下载，文件齐全才换上，保留上一份
set -euo pipefail
SITE_REPO=${SITE_REPO:-haifengwubi/haifengwubi.github.io}
SITE_REF=${SITE_REF:-main}
SHA_URL=${SHA_URL:-https://api.github.com/repos/$SITE_REPO/commits/$SITE_REF}
TAR_URL=${TAR_URL:-https://codeload.github.com/$SITE_REPO/tar.gz}
SITE=${SITE:-/srv/okuc-site}
KEEP=${KEEP:-2}
umask 022
exec 9>>"$SITE/tmp/.lock"
flock -n 9 || { echo "上一次主页同步还没结束" >&2; exit 0; }

sha=$(curl -fsS --retry 3 --max-time 60 -H 'Accept: application/vnd.github.sha' "$SHA_URL") \
  || { echo "暂时读不到 GitHub 上的主页，下次再试" >&2; exit 0; }
[[ $sha =~ ^[0-9a-f]{40}$ ]] || { echo "读到的主页版本号不对，下次再试" >&2; exit 0; }
[ "$(readlink "$SITE/current" 2>/dev/null)" = "$sha" ] && exit 0

if [ ! -f "$SITE/$sha/index.html" ]; then
  tmp=$(mktemp -d "$SITE/tmp/${sha:0:12}.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  if ! curl -fsSL --retry 3 --max-time 300 "$TAR_URL/$sha" | tar -xzf - -C "$tmp" --strip-components=1 --no-same-owner; then
    echo "主页文件没有下载完整，下次再试" >&2
    exit 0
  fi
  find "$tmp" -type l -delete          # 不留符号链接，免得指到网站以外的文件
  [ -f "$tmp/index.html" ] || { echo "取到的主页文件里没有 index.html，没有换上" >&2; exit 1; }
  chmod -R u=rwX,go=rX "$tmp"
  rm -rf "${SITE:?}/$sha"
  mv -T "$tmp" "$SITE/$sha"
  trap - EXIT
fi
touch "$SITE/$sha"
ln -sfn "$sha" "$SITE/.current.new"
mv -Tf "$SITE/.current.new" "$SITE/current"
echo "主页已换成 ${sha:0:7}"

# 只留最近几份
find "$SITE" -mindepth 1 -maxdepth 1 -type d -regextype posix-extended -regex '.*/[0-9a-f]{40}' -printf '%T@ %f\n' \
  | sort -rn | tail -n +"$((KEEP + 1))" | while read -r _ old; do
      [ "$old" = "$sha" ] || rm -rf "${SITE:?}/$old"
    done
SITESYNC
chmod 755 /usr/local/bin/okuc-site-sync

# ---------------------------------------------------------------- 下载同步脚本
cat > /usr/local/bin/okuc-dl-sync <<'SYNC'
#!/bin/bash
# 从 GitHub 同步海峰五笔最新正式版到下载目录；核对无误才上线，各版本永久保留
set -euo pipefail
REPO=${REPO:-haifengwubi/haifengwubi}
API=${API:-https://api.github.com/repos/$REPO/releases/latest}
ROOT=${ROOT:-/srv/okuc-dl}
WWW=$ROOT/www
KEEP=${KEEP:-0}        # 只留最近几版；0 表示全部保留
umask 022
exec 9>>"$ROOT/tmp/.lock"
flock -n 9 || { echo "上一次下载同步还没结束" >&2; exit 0; }

resp=$(curl -sS --retry 3 --max-time 60 -H 'Accept: application/vnd.github+json' -w '\n%{http_code}' "$API") \
  || { echo "暂时连不上 GitHub，下次再试" >&2; exit 0; }
code=${resp##*$'\n'}
json=${resp%$'\n'*}
case $code in
  200) ;;
  404) echo "GitHub 上还没有正式发布的版本" >&2; exit 0 ;;
  *)   echo "GitHub 返回 $code，下次再试" >&2; exit 0 ;;
esac
tag=$(jq -r '.tag_name // empty' <<<"$json")
[[ $tag =~ ^v[0-9][0-9A-Za-z.+-]*$ ]] || { echo "还没有正式发布的版本" >&2; exit 0; }
date=$(jq -r '.published_at // empty' <<<"$json")
date=${date:0:10}

if [ ! -f "$WWW/$tag/.complete" ]; then
  tmp=$(mktemp -d "$ROOT/tmp/$tag.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  n=0
  while IFS=$'\t' read -r name url size; do
    [[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._+-]*$ ]] || { echo "文件名不合规：$name" >&2; exit 1; }
    curl -fsSL --retry 3 --max-time 1800 -o "$tmp/$name" "$url"
    [ "$(stat -c%s "$tmp/$name")" -eq "$size" ] || { echo "$name 大小不符" >&2; exit 1; }
    n=$((n+1))
  done < <(jq -r '.assets[] | [.name, .browser_download_url, (.size|tostring)] | @tsv' <<<"$json")
  [ "$n" -gt 0 ] && [ -f "$tmp/SHA256SUMS.txt" ] || { echo "$tag 的文件不全，下次再试" >&2; exit 0; }
  (cd "$tmp" && sha256sum --quiet --strict -c SHA256SUMS.txt) || { echo "$tag 的校验值不符，未上线" >&2; exit 1; }
  for f in "$tmp"/*; do
    b=${f##*/}
    [ "$b" = SHA256SUMS.txt ] && continue
    grep -q "^[0-9a-f]\{64\}  $b\$" "$tmp/SHA256SUMS.txt" || { echo "$b 不在校验清单里，未上线" >&2; exit 1; }
  done
  chmod 755 "$tmp"; chmod 644 "$tmp"/*
  touch "$tmp/.complete"
  mv -T "$tmp" "$WWW/$tag"
  trap - EXIT
  echo "已上线 $tag（$n 个文件）"
fi

# 顶层文件名指向最新版
for f in "$WWW/$tag"/*; do
  b=${f##*/}
  [ "$b" = index.html ] && continue
  ln -sfn "$tag/$b" "$WWW/.$b.new"
  mv -Tf "$WWW/.$b.new" "$WWW/$b"
done
for l in "$WWW"/*; do
  [ -L "$l" ] || continue
  [ -e "$WWW/$tag/${l##*/}" ] || rm -f "$l"
done
# 主页据此显示版本号和发布日期
if [ ! -f "$WWW/$tag/.date" ]; then echo "$date" > "$WWW/$tag/.date"; fi
printf '{"version":"%s","date":"%s"}\n' "${tag#v}" "$(cat "$WWW/$tag/.date")" > "$WWW/.latest.json.new"
mv -f "$WWW/.latest.json.new" "$WWW/latest.json"
# 只留最近几版（KEEP=0 时全部保留）
if [ "$KEEP" -gt 0 ]; then
  find "$WWW" -mindepth 1 -maxdepth 1 -type d -name 'v*' -printf '%f\n' | sort -V | head -n -"$KEEP" \
    | while read -r old; do rm -rf "${WWW:?}/$old"; done
fi
versions=$(find "$WWW" -mindepth 1 -maxdepth 1 -type d -name 'v*' -printf '%f\n' | sort -rV)

style='<style>body{font:16px/1.6 system-ui,sans-serif;max-width:46rem;margin:3rem auto;padding:0 1rem}td{padding:.2rem 1rem .2rem 0}code{font-size:.8rem;word-break:break-all;color:#555}</style>'
# 一个版本的文件表：每个文件一行，下面一行是它的 SHA-256
filetable() {
  printf '<table>'
  while read -r sum name; do
    size=$(stat -c%s "$1/$name")
    printf '<tr><td><a href="%s">%s</a></td><td>%s KB</td></tr><tr><td colspan="2"><code>SHA-256 %s</code></td></tr>' \
      "$name" "$name" "$(( (size+1023)/1024 ))" "$sum"
  done < "$1/SHA256SUMS.txt"
  printf '</table>'
}

# 各版本目录里的文件清单
for v in $versions; do
  dir=$WWW/$v
  [ -f "$dir/SHA256SUMS.txt" ] || continue
  {
    printf '<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
    printf '<title>海峰五笔 %s</title>%s' "${v#v}" "$style"
    printf '<h1>海峰五笔 %s</h1><p>发布于 %s。<a href="../">全部版本</a>　<a href="https://okuc.net/haifengwubi/">海峰五笔主页</a></p>' \
      "${v#v}" "$(cat "$dir/.date" 2>/dev/null)"
    filetable "$dir"
    printf '<p>也可到 <a href="https://github.com/%s/releases/tag/%s">GitHub 发布页</a> 下载同样的文件。</p></html>\n' "$REPO" "$v"
  } > "$dir/.index.html.new"
  mv -f "$dir/.index.html.new" "$dir/index.html"
done

# 下载目录首页：最新正式版的文件，以及全部版本
{
  printf '<!doctype html><html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
  printf '<title>海峰五笔下载</title>%s' "$style"
  printf '<h1>海峰五笔下载</h1><p>最新正式版 %s，发布于 %s。<a href="https://okuc.net/haifengwubi/">回到海峰五笔主页</a></p>' \
    "${tag#v}" "$(cat "$WWW/$tag/.date")"
  filetable "$WWW/$tag"
  printf '<h2>全部版本</h2><ul>'
  for v in $versions; do
    printf '<li><a href="%s/">%s</a>，发布于 %s</li>' "$v" "${v#v}" "$(cat "$WWW/$v/.date" 2>/dev/null)"
  done
  printf '</ul><p>下载不顺时，可到 <a href="https://github.com/%s/releases">GitHub 发布页</a> 下载同样的文件。</p></html>\n' "$REPO"
} > "$WWW/.index.html.new"
mv -f "$WWW/.index.html.new" "$WWW/index.html"
SYNC
chmod 755 /usr/local/bin/okuc-dl-sync

# ---------------------------------------------------------------- 流量上限脚本
cat > /usr/local/bin/okuc-dl-cap <<'CAP'
#!/bin/bash
# 统计本月本机发出的流量；超过上限就把下载转到 GitHub，月初自动恢复
set -euo pipefail
CONF=${CONF:-/etc/okuc-dl}
LOGS=${LOGS:-/var/log/caddy}
CADDY=${CADDY:-/etc/caddy}
cap=$(cat "$CONF/cap-gb" 2>/dev/null || echo 200)
start=$(date -d "$(date +%Y-%m-01) 00:00:00" +%s)
bytes=$(
  for f in "$LOGS"/okuc*.access*.log*; do
    [ -e "$f" ] || continue
    case $f in *.gz) zcat -f "$f" ;; *) cat "$f" ;; esac
  done | jq -R --argjson s "$start" 'fromjson? | select((.ts // 0) >= $s) | (.size // 0)' \
       | awk '{t += $1} END {printf "%.0f", t}'
)
bytes=${bytes:-0}
limit=$(( cap * 1024 * 1024 * 1024 ))
want=serve
[ "$bytes" -ge "$limit" ] && want=capped
cur=$(cat "$CONF/mode" 2>/dev/null || echo none)
echo "本月已发出 $(( bytes / 1024 / 1024 )) MB，上限 $cap GB"
if [ "$want" != "$cur" ]; then
  cp -f "$CADDY/okuc-dl-$want.caddy" "$CADDY/okuc-dl-mode.caddy"
  echo "$want" > "$CONF/mode"
  if systemctl is-active --quiet caddy 2>/dev/null; then systemctl reload caddy; fi
  if [ "$want" = capped ]; then echo "已超出上限，下载改走 GitHub"; else echo "下载由本机提供"; fi
fi
CAP
chmod 755 /usr/local/bin/okuc-dl-cap

# ---------------------------------------------------------------- Caddy 配置
cat > /etc/caddy/okuc-dl-serve.caddy <<SERVE
root * $ROOT/www
header Cache-Control "public, max-age=300"
file_server
SERVE
cat > /etc/caddy/okuc-dl-capped.caddy <<CAPPED
route {
	@verdir path_regexp verdir ^/(v[0-9][^/]*)/?\$
	redir @verdir https://github.com/$REPO/releases/tag/{re.verdir.1} 302
	@ver path_regexp ver ^/(v[0-9][^/]*)/([^/]+)\$
	redir @ver https://github.com/$REPO/releases/download/{re.ver.1}/{re.ver.2} 302
	@file path_regexp file ^/([^/]+\\.[A-Za-z0-9]+)\$
	redir @file https://github.com/$REPO/releases/latest/download/{re.file.1} 302
	redir * https://github.com/$REPO/releases/latest 302
}
CAPPED
[ -f "$CONF/mode" ] || echo serve > "$CONF/mode"
cp -f "/etc/caddy/okuc-dl-$(cat "$CONF/mode").caddy" /etc/caddy/okuc-dl-mode.caddy

mkdir -p /etc/caddy/sites /etc/caddy/okuc.net.d /srv/okuc-root
if [ "$PORT" = 443 ]; then site=$DOMAIN; www=www.$DOMAIN; else site=$DOMAIN:$PORT; www=www.$DOMAIN:$PORT; fi

# 总入口：没有、或是本脚本早先生成的整份旧配置时才写；别人的配置先备份
if ! grep -q '总入口（由 okuc-setup.sh' /etc/caddy/Caddyfile 2>/dev/null; then
  if [ -f /etc/caddy/Caddyfile ] && ! grep -q 'okuc-setup.sh\|okuc-dl-setup.sh' /etc/caddy/Caddyfile; then
    cp -f /etc/caddy/Caddyfile /etc/caddy/Caddyfile.okuc-dl.bak
  fi
  cat > /etc/caddy/Caddyfile <<CADDYFILE
# 总入口（由 okuc-setup.sh 首次生成；已存在时不会被覆盖，可自行修改）
# 每个域名一份配置，放在 /etc/caddy/sites/ 下。
{
	http_port 80
	https_port $PORT
	servers {
		protocols h1 h2
	}
}

import /etc/caddy/sites/*.caddy
CADDYFILE
fi

# okuc.net 站点：没有才写
if [ ! -f /etc/caddy/sites/okuc.net.caddy ]; then
  cat > /etc/caddy/sites/okuc.net.caddy <<SITEFILE
# $DOMAIN 站点（由 okuc-setup.sh 首次生成；已存在时不会被覆盖，可自行修改）
# 各栏目的配置放在 /etc/caddy/okuc.net.d/ 下。证书走 80 端口的 HTTP 验证，经 Cloudflare 代理也能签发。
(okuc_cert) {
	tls {
		issuer acme {
			disable_tlsalpn_challenge
		}
	}
}

$site {
	import okuc_cert
	log {
		output file /var/log/caddy/okuc.access.log {
			roll_size 100MiB
			roll_keep 24
		}
		format json
	}
	encode zstd gzip
	import /etc/caddy/okuc.net.d/*.caddy
}

$www {
	import okuc_cert
	redir https://$site{uri} permanent
}

http://$DOMAIN, http://www.$DOMAIN {
	redir https://$site{uri} permanent
}
SITEFILE
fi

# 根目录：没有、或仍是本脚本早先生成而未改动过的那份时才写
if [ ! -f /etc/caddy/okuc.net.d/root.caddy ] || { grep -q '由 okuc-setup.sh 首次生成' /etc/caddy/okuc.net.d/root.caddy \
     && grep -qx 'redir / /Software/ 302' /etc/caddy/okuc.net.d/root.caddy; }; then
  cat > /etc/caddy/okuc.net.d/root.caddy <<'ROOTFILE'
# okuc.net 根目录（由 okuc-setup.sh 首次生成；已存在时不会被覆盖）
# 以后在根目录放个人博客等，改这个文件即可。现在：首页转到海峰五笔，其余取 /srv/okuc-root 下的静态文件。
# 海峰五笔（/haifengwubi/）和旧资料（/Software/）另有配置，不受这里影响。
redir / /haifengwubi/ 302
handle {
	root * /srv/okuc-root
	file_server
}
ROOTFILE
fi

# 海峰五笔栏目：每次都重写；早先版本的栏目文件不再用
rm -f /etc/caddy/okuc.net.d/software.caddy
mkdir -p /srv/okuc-root/Software
cat > /etc/caddy/okuc.net.d/haifengwubi.caddy <<HFWB
# 海峰五笔（由 okuc-setup.sh 生成，重新运行时会覆盖）
# /haifengwubi/ 是主页，取自 GitHub 上的主页仓库；/haifengwubi/download/ 是下载，取自 GitHub 上的正式版。
redir /haifengwubi /haifengwubi/ 308
redir /haifengwubi/download /haifengwubi/download/ 308

handle_path /haifengwubi/download/* {
	root * $ROOT/www
	@meta path / /index.html /latest.json
	handle @meta {
		header Cache-Control "no-cache"
		header /latest.json Access-Control-Allow-Origin *
		file_server
	}
	handle {
		import /etc/caddy/okuc-dl-mode.caddy
	}
}

handle_path /haifengwubi/* {
	root * $SITE/current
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

# 旧资料：9.5.1 及以前的文件按原路径放在 /srv/okuc-root/Software/ 下，照原地址下载。
# 直接打开 /Software/，或要的文件不存在时，转到新主页；子目录里有 index.html 的照常显示。
redir /Software /haifengwubi/ 302
redir /Software/ /haifengwubi/ 302
handle /Software/* {
	root * /srv/okuc-root
	@gone_dir {
		path */
		not file {path}index.html
	}
	@gone_file {
		not path */
		not file {path}
	}
	redir @gone_dir /haifengwubi/ 302
	redir @gone_file /haifengwubi/ 302
	file_server
}
HFWB
caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile >/dev/null 2>&1 \
  || { caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile; die "Caddy 配置校验失败。"; }
# 校验时以 root 身份建出的日志文件，要交还给 Caddy 服务自己的用户
chown -R caddy:caddy /var/log/caddy

# ---------------------------------------------------------------- 定时任务
cat > /etc/systemd/system/okuc-site-sync.service <<'UNIT'
[Unit]
Description=海峰五笔网站：从 GitHub 同步主页
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=okucdl
Nice=10
ExecStart=/usr/local/bin/okuc-site-sync
UNIT
cat > /etc/systemd/system/okuc-site-sync.timer <<'UNIT'
[Unit]
Description=海峰五笔网站：每 10 分钟同步一次主页

[Timer]
OnBootSec=1min
OnUnitActiveSec=10min
RandomizedDelaySec=60

[Install]
WantedBy=timers.target
UNIT
cat > /etc/systemd/system/okuc-dl-sync.service <<'UNIT'
[Unit]
Description=海峰五笔网站：从 GitHub 同步最新版下载
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=okucdl
Nice=10
ExecStart=/usr/local/bin/okuc-dl-sync
UNIT
cat > /etc/systemd/system/okuc-dl-sync.timer <<'UNIT'
[Unit]
Description=海峰五笔网站：每 10 分钟同步一次下载

[Timer]
OnBootSec=2min
OnUnitActiveSec=10min
RandomizedDelaySec=60

[Install]
WantedBy=timers.target
UNIT
cat > /etc/systemd/system/okuc-dl-cap.service <<'UNIT'
[Unit]
Description=海峰五笔网站：统计本月流量

[Service]
Type=oneshot
ExecStart=/usr/local/bin/okuc-dl-cap
UNIT
cat > /etc/systemd/system/okuc-dl-cap.timer <<'UNIT'
[Unit]
Description=海峰五笔网站：每小时统计一次流量

[Timer]
OnCalendar=hourly
Persistent=true

[Install]
WantedBy=timers.target
UNIT
systemctl daemon-reload

# ---------------------------------------------------------------- 防火墙
if command -v ufw >/dev/null 2>&1 && grep -q '^Status: active' <<<"$(ufw status 2>/dev/null)"; then
  ufw allow 80/tcp >/dev/null
  ufw allow "$PORT"/tcp >/dev/null
  echo "已在 ufw 中放行 80 和 $PORT 端口。"
fi

# ---------------------------------------------------------------- 启动
systemctl enable caddy >/dev/null 2>&1
systemctl restart caddy || true
sleep 2
if ! systemctl is-active --quiet caddy; then
  journalctl -u caddy -n 15 --no-pager >&2 || true
  die "Caddy 没能启动，原因见上面的日志。"
fi
systemctl enable --now okuc-site-sync.timer okuc-dl-sync.timer okuc-dl-cap.timer >/dev/null
/usr/local/bin/okuc-dl-cap >/dev/null || true
say "同步主页和下载"
systemctl start okuc-site-sync.service okuc-dl-sync.service || true
journalctl -u okuc-site-sync -u okuc-dl-sync --since=-10min --no-pager -o cat 2>/dev/null | tail -n 6 || true
touch "$CONF/installed"

say "等待 HTTPS 证书（最多 3 分钟）"
cert_ok=0
for _ in $(seq 36); do
  if curl -sS -o /dev/null --max-time 5 --resolve "$DOMAIN:$PORT:127.0.0.1" "https://$site/haifengwubi/" 2>/dev/null; then
    cert_ok=1; break
  fi
  sleep 5
done
if [ "$cert_ok" -eq 1 ]; then
  echo "证书已就绪。"
else
  echo "证书还没签下来。请把下面这条命令的输出贴出来：journalctl -u caddy -n 50 --no-pager"
fi

ip=$(curl -fsS4 --max-time 10 https://api.ipify.org 2>/dev/null || echo "本机公网 IP")
resolved=$(getent ahostsv4 "$DOMAIN" 2>/dev/null | awk 'NR==1{print $1}')
say "安装完成"
# shellcheck disable=SC1111  # 下面是给人看的中文说明，引号是中文引号
cat <<DONE
  海峰五笔主页：https://$site/haifengwubi/
  海峰五笔下载：https://$site/haifengwubi/download/
  旧资料：放进 /srv/okuc-root/Software/ 即可按原地址下载；直接打开 https://$site/Software/ 会转到海峰五笔主页。
  okuc.net 根目录暂时转到海峰五笔主页；以后放博客等，改 /etc/caddy/okuc.net.d/root.caddy 即可。
  Cloudflare 里 $DOMAIN 需要这三处设置（已设好的可略过）：
    1. DNS：$DOMAIN 加一条 A 记录指向 $ip，www 加一条 CNAME 指向 $DOMAIN，两条都选“已代理”（橙色云朵）；
    2. SSL/TLS 加密模式选“完全（严格）”；
    3. “始终使用 HTTPS”和 Bot Fight Mode（自动程序攻击模式）保持关闭。
  记录加好后不用再做别的，证书会自动申请。
DONE
if [ "$resolved" = "$ip" ]; then
  echo "  注意：$DOMAIN 现在直接指向本机 IP，说明还没打开 Cloudflare 代理。"
fi
cat <<DONE
  若服务商另有防火墙（安全组），请放行 TCP 80 和 $PORT。
  查看同步记录：journalctl -u okuc-site-sync -u okuc-dl-sync -n 20
  查看本月流量：okuc-dl-cap
  改流量上限：  echo 300 > $CONF/cap-gb   （单位 GB）
DONE
