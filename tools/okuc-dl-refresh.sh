#!/bin/bash
# 海峰五笔最新一版的文件在 GitHub 发布页上换过以后，让下载点重新取这一版。
# 平时每一版只同步一次，所以换过文件要单独运行一次：
#   sudo bash /srv/okuc-site/current/tools/okuc-dl-refresh.sh
# 新文件没有取全或校验不符，就把原来的放回去。
set -euo pipefail
ROOT=${ROOT:-/srv/okuc-dl}
UNIT=okuc-dl-sync
[ "$(id -u)" = 0 ] || { echo "请在前面加 sudo" >&2; exit 1; }

tag=v$(jq -r .version "$ROOT/www/latest.json")
dir=$ROOT/www/$tag
[ -f "$dir/.complete" ] || { echo "下载点上没有 $tag，不用换" >&2; exit 1; }

# 停下定时同步，等正在跑的那一次结束
systemctl stop "$UNIT.timer"
trap 'systemctl start "$UNIT.timer"' EXIT
while [ "$(systemctl show -p ActiveState --value "$UNIT.service")" = activating ]; do sleep 1; done

old=$(mktemp -d "$ROOT/tmp/$tag-old.XXXXXX")
mv -T "$dir" "$old/$tag"
systemctl start "$UNIT.service" || true
if [ ! -f "$dir/.complete" ]; then
  [ ! -e "$dir" ] || mv -T "$dir" "$old/incomplete"
  mv -T "$old/$tag" "$dir"
  rm -rf -- "$old"
  echo "没有取成，已放回原来的文件。原因见：journalctl -u $UNIT -n 20 --no-pager" >&2
  exit 1
fi
changed=$(diff <(sort -k2 "$old/$tag/SHA256SUMS.txt") <(sort -k2 "$dir/SHA256SUMS.txt") | sed -n 's/^> [0-9a-f]*  /  /p' || true)
rm -rf -- "$old"
if [ -n "$changed" ]; then echo "$tag 已重新取过，换了这些文件："; echo "$changed"; else echo "$tag 已重新取过，文件与原来的相同。"; fi
