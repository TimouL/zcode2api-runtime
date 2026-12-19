# zcode2api-runtime

[zcode2api](https://github.com/7sen1ot/zcode2api) 的官方镜像不带验证运行时，所以定时领卡在活动要求安全验证时只能把项目标成“待浏览器验证”。这个仓库在官方镜像上叠一层薄运行时，不碰源码。

## 镜像里多了什么

- Node.js 22，带 npm。程序要用 npm 装 Playwright 驱动，官方 `CAPTCHA_RUNTIME=1` 装完会把 npm 卸掉，所以那个开关帮不上领卡。
- 无头 Chromium 需要的 Debian 系统库和一个中文字体。
- jsdom，按官方镜像自带的 `captcha_node` 锁文件装。领卡用不上它，推理验证要用。

Playwright 驱动和 Chromium 本身不在镜像里。程序会在设置页点安装时把它们装进数据目录的 `tools/`，更新镜像不会丢，也不用重下那几百兆。

领卡验证在程序里写死走真浏览器（`CaptchaUsesBrowser` 不看配置，设置里的 `claim_runtime` 是历史遗留字段），不需要桌面、Xvfb 或原生浏览器。jsdom 服务的是推理验证：上游要求验证时，程序在模拟的 DOM 里跑阿里云验证码 SDK 拿票据，不必为每次推理开 Chromium。推理验证默认 `off`，jsdom 备着不碍事，切到 auto 时不用再装东西。

## 自动更新

GitHub Actions 每 6 小时查一次上游最新 release。发现新版本就用那个版本的官方镜像当底座重新 build，跑一次冒烟测试（jsdom 能加载解析，再装程序同版本的 Playwright 驱动、下载 Chromium 无头壳、真无头启动一次），通过了才推到 GHCR。已经有当前版本时定时任务直接跳过。

也可以手动触发 workflow，留空用上游最新版，填版本号则 build 指定版本。改 Dockerfile 推到 main 也会重新 build。

镜像地址：

```text
ghcr.io/timoul/zcode2api-runtime:latest
ghcr.io/timoul/zcode2api-runtime:<上游版本>
```

## 使用

把 compose 里的 `image:` 换成上面的地址，其他不用动。容器起来后进「设置 → 上游安全验证」，点安装浏览器依赖，程序会把 Playwright 和 Chromium 装进数据目录。

自动 build 不等于自动部署。宿主机还得自己拉新镜像重建容器，免得半夜重启撞上定时领卡。
