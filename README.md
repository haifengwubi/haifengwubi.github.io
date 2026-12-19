# haifengwubi.github.io

海峰五笔主页 <https://okuc.net> 的源文件，同一份内容也可从 <https://haifengwubi.github.io> 访问。

- `index.html`：整页内容，无需构建，推送到 main 分支后由 GitHub Pages 直接发布。
- `mac.sh`：macOS 终端安装脚本，主页上的安装命令即运行它。
- `assets/haifengwubi.svg`：海峰五笔标志，用作网页图标。
- `tools/okuc-dl-setup.sh`：下载点 dl.okuc.net 的安装脚本（Ubuntu 24.04）。

下载点 <https://dl.okuc.net:8443/> 每 10 分钟从主仓库同步一次最新正式版，文件逐个核对大小和 SHA-256 后才上线，只保留最近两版。主页的下载链接指向下载点上的最新版文件，版本号和发布日期取自下载点的 `latest.json`，所以发布新版时主页不用改。主页另附 GitHub 发布页作备用。下载点每月发出的流量设有上限，超过后下载自动转到 GitHub，下月初恢复。

`mac.sh` 先从下载点下载，下不到再从 GitHub 下载，两处都核对 SHA-256。

安装包的文件名不带版本号，改名时要同步改主页的链接。

码表、安装包和发布流程都在主仓库：<https://github.com/haifengwubi/haifengwubi>
