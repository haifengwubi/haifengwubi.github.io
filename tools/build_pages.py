#!/usr/bin/env python3
"""由一份模板、两份内容生成两个主页：

  pages/page.tpl          模板：样式、首屏的图、各节的版式、字体一栏、脚本，两页共用
  pages/haifengwubi.txt   海峰五笔主页的内容，生成 index.html
  pages/haifengbihua.txt  海峰笔画主页的内容，生成 haifengbihua/index.html

用法：
  python3 tools/build_pages.py           生成两个页面
  python3 tools/build_pages.py --check   重新生成一遍，与仓库里的两个页面比，不同就报错；
                                         再核对两页共用的样式、首屏的图、标语、字体一栏和脚本逐字节相同，打出校验值

内容文件里每一项以“@@ 名称”开头，到下一项为止；开头的 # 行是说明。模板里的 {{名称}} 换成同名的一项，
内容里的 {{version}} 换成版本号。页首、页脚的标志取自 icon 一项写的图标文件，与网页图标是同一张画。
只用标准库，Python 3.8 以上即可。
"""
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEMPLATE = 'pages/page.tpl'
PAGES = (('pages/haifengwubi.txt', 'index.html'), ('pages/haifengbihua.txt', 'haifengbihua/index.html'))
SLOT = re.compile(r'\{\{(\w+)\}\}')
# 两页必须逐字节相同的部分：名称，起，止
SHARED = (
    ('样式表', '<style>', '</style>'),
    ('首屏的四层图', '<svg id="sky"', '<div class="wrap intro">'),
    ('标语', '<h1>', '</h1>'),
    ('字体一栏', '<article id="font-guide" hidden>', '</article>'),
    ('脚本的共用部分', '// 以下两页相同', '</script>'),
)


def read(path):
    return (ROOT / path).read_text(encoding='utf-8')


def load(path):
    """读内容文件，返回 {名称: 文字}。"""
    items, key = {}, None
    for n, line in enumerate(read(path).split('\n'), 1):
        if line.startswith('@@ '):
            key = line[3:].strip()
            if key in items:
                raise SystemExit('%s:%d “%s”写了两次' % (path, n, key))
            items[key] = []
        elif key is not None:
            items[key].append(line)
        elif line and not line.startswith('#'):
            raise SystemExit('%s:%d 第一项以前只能有 # 开头的说明' % (path, n))
    return {k: '\n'.join(v).strip('\n') for k, v in items.items()}


def seal(icon):
    """页首、页脚的标志：图标文件 <svg> 里面的内容，去掉标题；裁切用的 id 改个名字，免得与页面别处相重。"""
    m = re.fullmatch(r'<svg [^>]*viewBox="0 0 48 48"[^>]*>\s*<title>[^<]*</title>(.*)</svg>\s*', read(icon), re.S)
    if not m:
        raise SystemExit('%s 的写法认不出来' % icon)
    body = re.sub(r'\n\s*', '', m.group(1)).replace('id="plate"', 'id="seal-plate"').replace('url(#plate)', 'url(#seal-plate)')
    return '<g id="seal">%s</g>' % body


def build(path, out):
    """生成一个页面的全文。"""
    d = load(path)
    version, date = d.pop('version'), d.pop('date')
    d = {k: v.replace('{{version}}', version) for k, v in d.items()}
    d['mark'] = seal(Path(out).parent / d['icon'])
    rows = [r.split('|') for r in d['ranges'].split('\n')]
    if any(len(r) != 4 for r in rows):
        raise SystemExit('%s 的 ranges 每行应是“名称|英文名|码位|收录数”' % path)
    if d['total'] != format(sum(int(r[3].replace(',', '')) for r in rows), ','):
        raise SystemExit('%s 的 total 与 ranges 各行之和不符' % path)
    d['range_count'] = str(len(rows))
    d['status'] = version + (' · ' + date if date else '')
    d['rel'] = json.dumps({'version': version, 'date': date}, separators=(',', ':'))
    template, used = read(TEMPLATE), set()

    def fill(m):
        if m.group(1) not in d:
            raise SystemExit('模板里的 {{%s}} 在 %s 里没有' % (m.group(1), path))
        used.add(m.group(1))
        return d[m.group(1)]
    page = SLOT.sub(fill, template)
    if set(d) - used:
        raise SystemExit('%s 里这几项模板没有用到：%s' % (path, '、'.join(sorted(set(d) - used))))
    if SLOT.search(page):
        raise SystemExit('%s 里还有没换掉的 %s' % (path, SLOT.search(page).group(0)))
    return page


def shared(page):
    out = {}
    for name, a, b in SHARED:
        if page.count(a) != 1:
            raise SystemExit('页面里“%s”应当只出现一次' % a)
        i = page.index(a)
        out[name] = page[i:page.index(b, i) + len(b)]
    return out


def main():
    check = sys.argv[1:] == ['--check']
    if sys.argv[1:] and not check:
        raise SystemExit(__doc__)
    pages = {out: build(src, out) for src, out in PAGES}
    for out, page in pages.items():
        if check:
            if read(out) != page:
                raise SystemExit('%s 与模板、内容不一致：先改 pages/ 里的文件，再运行 python3 tools/build_pages.py' % out)
        else:
            (ROOT / out).write_text(page, encoding='utf-8', newline='\n')
        print('%s：%d 字节，%s' % (out, len(page.encode('utf-8')), '与仓库里的一致' if check else '已生成'))
    a, b = (shared(p) for p in pages.values())
    for name in a:
        if a[name] != b[name]:
            raise SystemExit('两页的%s不相同' % name)
        print('两页相同：%s，%d 字节，SHA-256 %s' % (name, len(a[name].encode('utf-8')), hashlib.sha256(a[name].encode('utf-8')).hexdigest()))


if __name__ == '__main__':
    main()
