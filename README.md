# 花笺 BloomDesk

> 把一束会呼吸的花，放在 Mac 桌面上。

花笺 BloomDesk 是一款原生 macOS 桌面花艺小组件 + 花艺工作室。桌面组件为**全透明花艺主体**，直接融入你的壁纸；在工作室里可以从带花语的花材库点选搭配、更换照片级花器与花束包装、题写寓意吊牌、写一段附言导出心意卡片，并一键部署到桌面。

![macOS](https://img.shields.io/badge/macOS-13.0%2B-blue)
![Architecture](https://img.shields.io/badge/架构-Universal%20(Apple%20Silicon%20%2F%20Intel)-success)
![Swift](https://img.shields.io/badge/Swift-5-orange)
![License](https://img.shields.io/github/license/chris0213/BloomDesk)
![Release](https://img.shields.io/github/v/release/chris0213/BloomDesk)
![Downloads](https://img.shields.io/github/downloads/chris0213/BloomDesk/total)

---

## 效果预览

| 透明组件融入真实壁纸 | 花艺工作室 |
| --- | --- |
| ![桌面效果](docs/images/desktop.jpg) | ![工作室](docs/images/studio.jpg) |

| 导出的心意卡片（花束 + 吊牌 + 附言，3:4 高清 PNG） |
| --- |
| ![心意卡片](docs/images/card.jpg) |

右侧「花器与包装」库共 **12 款照片级款式**（7 款花器 + 5 款花束包装），每款都经过精细抠图与逐款锚点标定：

![花器与包装库](docs/images/vessels.jpg)

## 功能特性

### 桌面组件

- **真正透明**：窗口只保留花艺主体与轻落影，四角 alpha = 0，没有任何背景板，花束直接「开」在壁纸上；也可切换纸白 / 米杏 / 浅灰 / 淡蓝底色。
- **原生桌面层级**：默认位于壁纸与桌面图标之上、所有应用窗口之下，不挡操作；可切换为悬浮置顶。
- **可拖动定位**，位置自动记忆；提供小 / 中 / 大三档尺寸。
- **微风轻摆动画**，可一键开关。
- **每日花语自动切换**：每天自动换一束应景花艺，也可以在工作室手动「换一束」或「随机灵感」。
- 右键组件即可：编辑这束花、调整尺寸 / 层级 / 背景、开关微风动画、从桌面移除。

### 花艺工作室

- **10 款摄影级花艺预设**：玻璃鱼缸瓶粉白花园玫瑰、燕麦陶罐多彩毛茛、钴蓝高瓶飞燕、岁朝红陶、春日珐琅壶、青瓷、藤篮、韩式柔雾花束等。
- **12 款照片级花器与包装**，分两组陈列：
  - 花器：霁蓝釉瓶、粗陶圆罐、奶油竖纹瓶、圆肚玻璃缸、青瓷玉壶春、洞石圆筒、藤编提篮；
  - 花束包装：牛皮纸花束、法式亚麻花束、韩式柔雾 / 粉雾 / 绿雾花束。
- **花材库自由搭配**：30 余种花材按主花 / 配花 / 叶材分类，每种都标注一句花语；点击添加，画布中拖动调整花朵姿态、滚轮缩放，支持清空与删除选中。
- **「花笺」吊牌**：每束花可配一枚牛皮纸竖排宋体吊牌，题写「好运常伴 / 财源茂盛 / 事业登高 / 安然自若」等寓意；题字区会根据当前花材联想四字短语，一键填入（最多 8 字）。
- **心意卡片导出**：为花束写一段附言，连同花束、吊牌、日期与朱红印章渲染成 1200×1600（Retina 下 2400×3200）的奶油墨绿 editorial 风卡片，可复制到剪贴板或保存 PNG，直接发给朋友。
- **风格灵感面板**：浏览全部预设与个人收藏，一键套用；喜欢的搭配可收藏。
- 一键「放到桌面 / 从桌面移除」，支持多个桌面组件与定位管理。

## 安装

### Homebrew 安装（推荐，免手动放行）

已安装 [Homebrew](https://brew.sh) 的 Mac 可直接执行：

```bash
brew tap chris0213/tap
brew trust chris0213/tap   # 仅 Homebrew 7+ 需要；旧版本可跳过
brew install --cask bloomdesk
```

Cask 会自动下载对应版本的 Universal DMG、把 BloomDesk 放入「应用程序」，并清除下载隔离属性，安装后即可直接打开，不会出现「Apple 无法验证」弹窗。升级时执行 `brew upgrade --cask bloomdesk`。

### 下载 DMG 手动安装

1. 前往 [Releases 页面](https://github.com/chris0213/BloomDesk/releases/latest) 下载最新的 `BloomDesk-<版本>-universal.dmg`。
2. 打开 DMG，将 **BloomDesk** 拖入 **Applications** 文件夹。
3. 首次打开若被 macOS 拦截（提示「Apple 无法验证」「未打开 BloomDesk」，当前版本未做 Apple 公证），任选一种方式放行：
   - 在「应用程序」中 **右键点 BloomDesk → 打开**，在弹窗中再点「打开」；
   - 或先点弹窗的「完成」（**不要**点「移到废纸篓」），前往 **系统设置 → 隐私与安全性**，拉到最底部点击「仍要打开」；
   - 若以上入口不出现，可在「终端」执行一条命令直接解除隔离（无需 sudo）：
     ```bash
     xattr -dr com.apple.quarantine /Applications/BloomDesk.app
     ```
4. 系统要求：**macOS 13.0 或更高版本**，Universal 包同时支持 Apple Silicon 与 Intel。

> 也可以在 [Releases 页面](https://github.com/chris0213/BloomDesk/releases/latest) 直接查看校验信息。安装后启动 App，点击工作室右上角「放到桌面」即可看到桌面花束。

### 从源码构建

依赖：macOS 13+，安装 Xcode Command Line Tools（`xcode-select --install`，提供 `swiftc` / `lipo` / `hdiutil`）。

```bash
git clone https://github.com/chris0213/BloomDesk.git
cd BloomDesk

# 仅编译本机 App：产物在 build/BloomDesk.app
./build.sh
open build/BloomDesk.app

# （可选）生成 Universal DMG 安装包：产物在 dist/
./release.sh 1.1.2
```

## 使用指南

**桌面组件**

- 左键拖动花束到任意位置，位置与尺寸会自动保存。
- 右键花束打开菜单：编辑这束花、尺寸（小 / 中 / 大）、层级（桌面 / 悬浮）、切换背景（透明 / 纸白 / 米杏 / 浅灰 / 淡蓝）、切换微风动画、从桌面移除。
- 顶部菜单栏的花笺图标可重新打开工作室或管理已部署的花束。

**花艺工作室**

1. 在左侧「花材库」按分类点选花材（每张卡片下方有一句花语，悬停可看完整说明），花枝会自动插入当前花器；在中间画布拖动花朵可微调姿态，滚轮缩放。在摄影整图预设下首次添加或拖动花材，会自动切换到可自由编辑的合成模式。
2. 在右侧选择「花器」或「花束包装」，画面与桌面组件实时更新。
3. 在右侧「吊牌题字」输入框自定义吊牌文字（建议 4–6 字，最多 8 字），也可点下方按当前花材联想的短语；竖排宋体实时显示在牛皮纸吊牌上。
4. 想把花送给朋友时，在「心意卡片」里写一段附言（最多 80 字），点「复制卡片图」直接粘贴到聊天，或点「保存 PNG」导出 3:4 高清卡片。
5. 点击顶部「随机灵感」获取一束随机摄影级搭配，或点「风格灵感」从 10 款预设与收藏中挑选。
6. 点击右上角「放到桌面」部署；开启「每日花语自动切换」后每天会自动更换。

所有数据仅保存在本机：

```
~/Library/Application Support/BloomDesk/state.json
```

包含当前作品、已部署组件、收藏与偏好设置；卸载 App 后删除该目录即可完全清除。

## 项目结构

```
BloomDesk/
├── Sources/
│   ├── main.swift                  # 程序入口
│   ├── AppDelegate.swift           # App 生命周期、状态栏菜单、多组件管理
│   ├── WidgetWindowController.swift# 桌面透明窗口、层级、拖动与右键菜单
│   ├── StudioView.swift            # SwiftUI 花艺工作室界面
│   ├── StudioStore.swift           # 状态管理与 state.json 持久化
│   ├── ArrangementEngine.swift     # 预设、随机灵感、换花器等业务逻辑
│   ├── ArrangementCanvasView.swift # 工作室画布交互（拖动 / 缩放 / 选中）
│   ├── Models.swift                # 数据模型、花材 / 花器 / 尺寸等枚举
│   ├── PhotoRenderer.swift         # 摄影素材渲染、花器锚点、吊牌绘制
│   ├── FlowerRenderer.swift        # 程序化花材绘制（矢量回退）
│   └── VesselRenderer.swift        # 程序化花器绘制（矢量回退）
├── Assets/
│   ├── png/                        # App 实际打包的透明底素材（花材 / 花器 / hero 整图）
│   └── raw/                        # 原始照片与制作过程素材（不打包进 App）
├── docs/images/                    # README 截图
├── build.sh                        # 本地编译脚本（arm64）
└── release.sh                      # Universal DMG 发版脚本
```

## 技术实现要点

- **SwiftUI + AppKit 混合架构**：工作室用 SwiftUI 构建，桌面组件用无边框 `NSWindow`（`.desktopIcon + 1` 层级）承载 Core Graphics 绘制视图，兼顾开发效率与桌面层级 / 透明 / 拖动控制。
- **照片级素材 + 程序化回退**：花艺主体采用精细抠修的透明 PNG 素材，按每款花器标定的瓶口锚点、开口宽度与吊牌孔位合成；素材缺失时自动回退到 Core Graphics 矢量绘制。
- **统一吊牌系统**：牛皮纸竖排吊牌使用 `Songti SC`（简体宋体）逐字排版，避免手写体字体的日文异体错字问题。
- **透明渲染纪律**：摄影棚光效（辉光 / 暗角）仅在非透明底色下绘制，保证透明模式窗口四角 alpha = 0。
- **纯原生、无第三方依赖**：仅使用 AppKit / SwiftUI / CoreGraphics / CoreText / Foundation；无网络请求、无埋点。
- **Universal 构建**：`swiftc` 分别编译 arm64 与 x86_64 切片，`lipo` 合成通用二进制，`hdiutil` 生成带 Applications 快捷方式的 DMG。

## 常见问题

**Q：打开 App 提示「Apple 无法验证 BloomDesk 是否包含恶意软件」/「未打开 BloomDesk」？**
A：这是因为手动下载的 DMG 未经过 Apple 公证（个人项目未使用 99 美元/年的开发者账号），并非 App 真的有恶意行为。最省心的方式是改用上面的 **Homebrew 安装**（自动清除隔离属性）；手动安装请点「完成」而不是「移到废纸篓」，然后右键 App 选「打开」，或在「系统设置 → 隐私与安全性」底部点「仍要打开」，也可以在终端执行 `xattr -dr com.apple.quarantine /Applications/BloomDesk.app` 后重新打开。从源码自行编译的版本不受此限制。

**Q：桌面组件不见了？**
A：点击顶部菜单栏的花笺图标，在「桌面组件」子菜单中选择对应花束的「定位」；或打开工作室重新「放到桌面」。

**Q：换了花器为什么画面变了？**
A：对摄影整图预设手动更换花器 / 包装时，会退出整图模式，改为「所选照片花器 + 当前花材 + 吊牌」的实时合成；在「风格灵感」中重新选择预设即可回到摄影整束效果。

## 许可

本项目基于 [MIT 许可证](LICENSE) 开源，源码与仓库内素材均可自由使用、修改与分发（包括商用），在副本中保留版权声明与许可文本即可。
