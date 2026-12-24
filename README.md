# iptv-clean

> 家庭 IPTV 播放列表清洗、质检、同台归并、屏蔽词管理与 M3U/TXT 订阅发布工具，支持 Docker 通用部署。

一个面向家庭 IPTV 场景的轻量清洗与订阅整理服务：读取原 IPTV 应用生成的 M3U，完成探测、去重、同台归并、分组整理、备胎保留、EPG 挂载和订阅输出，并提供内置 Web 控制台。

> 仅用于个人学习、家庭自用和合法授权的媒体源。请勿公开传播未授权频道或转售订阅。

## 功能

- 多来源 M3U 导入、失效源检测、分辨率/时延探测
- 同台多源合并、备胎保留、按分辨率排序
- 央视/卫视/体育等分组整理，支持手动分组、排序和频道归属调整
- 成品清单、单地址版、配置档、分类清单等订阅输出
- 自定义 EPG、屏蔽词、黑名单、伪直播检测、熔断保护
- 控制台屏蔽词标签增删，支持：
  - **仅保存**：下一轮检测时生效；
  - **保存并过滤当前页**：当前控制台立即隐藏匹配频道；
  - **保存并重新检测**：保存后触发新一轮完整检测并改写订阅产物。
- 通用 LAN 部署：未显式填写 `PUBLIC_BASE` / `GATEWAY_HOSTS` 时，会尝试根据 `IPTV_URL` 或控制台已保存主源自动推导局域网地址。

## 快速开始

### 1. 获取代码

```bash
git clone https://github.com/OWNER/iptv-clean.git
cd iptv-clean
```

或者下载 Release 中的源码包并解压。

### 2. 配置环境变量

```bash
cp .env.example .env
```

至少填写原 IPTV 应用的订阅地址：

```env
IPTV_URL=http://host.docker.internal:1905/interface.m3u
WEB_PORT=1906
```

如果 IPTV 应用和本服务不在同一个容器/主机，把 `host.docker.internal` 换成实际局域网 IP，例如：

```env
IPTV_URL=http://NAS_IP:1905/interface.m3u
```

也可以把 `IPTV_URL` 留空，启动后进入控制台的“源管理”填写并保存。

### 3. 启动

```bash
docker compose up -d --build
```

浏览器访问：

```text
http://<NAS或主机IP>:1906/
```

首次启动后，在“我的频道”或“源管理”中确认主源，然后在“运行状态”中开始检测。

## 屏蔽词

进入 **设置 → 整类过滤关键词**：

1. 在输入框输入关键词并回车，或用逗号/中文逗号分隔多个词；
2. 点击标签右侧 `×` 删除；
3. 选择保存方式：
   - **仅保存**：写入 `settings.json`，下一轮检测时在探测前过滤；
   - **保存并过滤当前页**：保存后立即隐藏当前控制台匹配项；
   - **保存并重新检测**：保存并触发新一轮检测，重新生成 M3U、channels.json 等产物。

关键词会同时匹配频道名和原始分组。原始 RAW 审计池仍保留原始数据，避免调试时丢失上游内容。

## 地址自适应说明

容器内的 `127.0.0.1`、`localhost`、`host.docker.internal` 等地址不能直接作为电视端访问地址。服务会在以下情况下自动处理：

- `PUBLIC_BASE` 为空时，从 `IPTV_URL` 或已保存主源提取协议、主机和端口；
- 主机是回环/容器名时，尝试替换为容器探测到的局域网 IP；
- `GATEWAY_HOSTS` 为空时，自动加入 `host.docker.internal` 和探测到的局域网 IP。

如果自动探测到的是错误网卡（例如多网卡、VPN、Docker 内部网段），请显式设置：

```env
PUBLIC_BASE=http://NAS_IP:1905
GATEWAY_HOSTS=127.0.0.1,localhost,host.docker.internal,NAS_IP
```

控制台复制链接使用浏览器当前访问地址，因此从正确的 LAN IP 打开控制台即可。

## 常用配置

| 变量 | 说明 | 默认值 |
|---|---|---|
| `IPTV_URL` | 原 IPTV 应用 M3U 地址，多个地址用逗号分隔 | 空 |
| `WEB_PORT` | 控制台宿主机端口 | `1906` |
| `PUBLIC_BASE` | 输出源地址的局域网前缀 | 自动推导 |
| `EPG_URL` | XMLTV 节目单地址 | 空 |
| `EXCLUDE_KEYWORDS` | 初始屏蔽词 | 购物,商城,电视购物,游戏,电竞,shopping |
| `KEEP_PER_CHANNEL` | 每台保留的备胎数量 | `4` |
| `INTERVAL_MIN` | 自动检测间隔（分钟），`0` 表示不自动循环 | `1440` |
| `ENABLE_PUBLIC_PROFILE` | 是否生成纯公网直连配置档 | `false` |
| `TZ` | 时区 | `Asia/Shanghai` |

完整变量见 [`.env.example`](.env.example)。

## 数据与升级

- 输出、配置、手动布局、主源等数据保存在 `./clean/`。
- 升级前建议备份整个 `./clean/` 目录。
- 更新代码：

```bash
git pull
docker compose up -d --build
```

也可以执行：

```bash
./update.sh
```

## 目录结构

```text
checker/checker.py    # 单文件后端、清洗管线和内置控制台
Dockerfile
docker-compose.yml
.env.example
install.sh
update.sh
clean/                # 运行产物与持久化配置（不提交 Git）
docs/                 # 历史版本说明
.github/workflows/    # 源码包自动打包
```

## 发布到 GitHub

1. 在 GitHub 创建仓库，例如 `iptv-clean`；
2. 本地初始化并推送：

```bash
git init
git add .
git commit -m "release: v6.9.0"
git branch -M main
git remote add origin https://github.com/OWNER/iptv-clean.git
git push -u origin main
```

3. 打 tag 会触发源码包构建：

```bash
git tag v6.9.0
git push origin v6.9.0
```

如果使用 `install.sh` 中的一键脚本，需要把 `REPO_URL` 中的 `OWNER/iptv-clean` 替换为实际仓库地址，或在执行时传入：

```bash
REPO_URL=https://github.com/OWNER/iptv-clean.git bash install.sh
```

## 致谢

本项目在频道管理、分组交互、订阅组织和容器化部署等方面参考了开源项目 [akiralereal/iptv](https://github.com/akiralereal/iptv)，在此感谢原作者的分享与开源贡献。

同时感谢所有提供节目单、公开源、问题反馈和使用建议的社区用户。本项目仅用于个人学习、家庭自用和合法授权媒体源的整理，不存储、转售或公开传播任何未授权频道内容；相关音视频、节目单及商标的版权均归原权利人所有。

## 历史版本

v6.8.03 及更早的详细变更记录保留在 [`docs/README-v6.8.03-legacy.md`](docs/README-v6.8.03-legacy.md)。
