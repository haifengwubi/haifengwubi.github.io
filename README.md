# haifengwubi.github.io

海峰五笔主页 <https://okuc.net/haifengwubi/> 和海峰笔画主页 <https://okuc.net/haifengbihua/> 的源文件。okuc.net 由自备服务器提供，海峰五笔占用其中的 `/haifengwubi/` 及其下的路径；服务器每 10 分钟从本仓库的 main 分支同步一次。同一份内容也由 GitHub Pages 发布在 <https://haifengwubi.github.io>，作为备用。

- `index.html`、`haifengbihua/index.html`：两个主页，由 `pages/` 里的文件生成，不要直接改。
- `pages/haifengwubi.txt`、`pages/haifengbihua.txt`：两页各自的内容。改文字、链接、版本号和日期，改这里。
- `pages/page.tpl`：模板，两页共用的样式、首屏的图、标语、版式、字体一栏和脚本。
- `tools/build_pages.py`：生成脚本，只用 Python 标准库。`python3 tools/build_pages.py` 生成两个主页；`python3 tools/build_pages.py --check` 核对两个主页与模板、内容一致，并核对两页共用的部分逐字节相同。
- `404.html`：找不到页面时显示。
- `mac.sh`：macOS 终端安装脚本，主页上的安装命令即运行它，地址为 <https://okuc.net/haifengwubi/mac.sh>。
- `assets/haifengwubi.svg`：海峰五笔标志，用作网页图标；页首、页脚的标志也取自它，换了要重新生成主页。海峰笔画的 `haifengbihua/assets/haifengbihua.svg` 相同。
- `tools/okuc-setup.sh`：okuc.net 服务器的安装脚本（Ubuntu / Debian），网站经 Cloudflare 代理。
- `haifengbihua/`：海峰笔画主页 <https://okuc.net/haifengbihua/> 的目录（`index.html`、`404.html`、标志 `assets/haifengbihua.svg`），随本仓库一起同步；GitHub Pages 上的备用地址是 <https://haifengwubi.github.io/haifengbihua/>。
- `haifengbihua/mac.sh`：海峰笔画 macOS 版的终端安装脚本，与 haifengbihua 仓库的 `platforms/macos/install.sh` 相同；那边改了，这边要照样换上。
- `tools/okuc-bh-setup.sh`：在 okuc.net 上加海峰笔画的主页和下载栏目 <https://okuc.net/haifengbihua/download/>，须先装好海峰五笔的配置。

下载目录 <https://okuc.net/haifengwubi/download/> 每 10 分钟从主仓库同步一次最新正式版，文件逐个核对大小和 SHA-256 后才上线；旧版不会自动删除，每版一个目录（如 `download/v10.0.1/`），附文件清单。主页的下载链接指向这里的最新版文件。页面上的版本号和发布日期以 `download/latest.json` 为准，取不到时显示内容文件里写的 `version` 和 `date`。主页另附 GitHub 发布页作备用下载。服务器每月发出的流量设有上限，超过后下载自动转到 GitHub，下月初恢复。

`mac.sh` 先从 okuc.net 下载，下不到再从 GitHub 下载，两处都核对 SHA-256。

9.5.1 及以前的旧资料按原路径放在 okuc.net 的 `/Software/` 下；直接打开 <https://okuc.net/Software/> 会转到新主页。

安装包的文件名不带版本号，改名时要同步改内容文件里的链接。

码表、安装包和发布流程都在主仓库：<https://github.com/haifengwubi/haifengwubi>
