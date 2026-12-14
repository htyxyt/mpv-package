# mpv-package

一个 Windows 便携播放器整合包：以 [mpv](https://mpv.io/) 为播放内核，使用 [Oxbow](https://github.com/wzv5/oxbow-player) 提供桌面界面，并加入可手动切换的补帧和超分配置。解压即可播放，适合观看本地电影、剧集和其他视频。

## 下载与使用

1. 前往 [Releases](https://github.com/htyxyt/mpv-package/releases/latest) 下载 `mpv-package-*-win64.zip`。
2. 解压到自己选择的目录，运行 `mpv.exe`，或将视频拖到播放器中。
3. 通过界面、自定义工具或快捷键选择需要的播放功能。

发布包为 Windows 64 位便携版，使用 x86-64-v3 构建，需要支持该指令集的处理器。无需安装 Git、Git LFS 或系统 Python。下载源码仓库时，二进制文件由 Git LFS 管理，需要安装 Git LFS 才能完整获取。

## 功能

### 播放与界面

- **mpv 播放内核**：支持常见音视频格式、字幕、音轨与快捷键配置，支持通过 `yt-dlp` 处理其支持的在线媒体链接。
- **Oxbow 桌面界面**：提供播放控制、菜单、播放列表和 Windows 任务栏播放状态。
- **播放列表与媒体库**：支持多标签页，可使用本地目录、手动列表、M3U/TXT、WebDAV 和 Jellyfin 等来源；远程服务需自行配置。
- **播放导航**：提供续播记忆、书签、章节跳转和本地视频进度条悬停缩略图。
- **观看工具**：提供小窗模式、画面导航器、字幕浏览器、截图、音视频滤镜编辑器和可视化快捷键编辑器。
- **字幕和音轨**：自动查找名称相近的外挂字幕与音轨，并搜索常见字幕子目录；字幕样式使用 mpv 默认设置。
- **自定义工具**：补帧和缩放模式已加入 Oxbow 自定义工具，可在其设置中选择是否显示到工具栏。

Oxbow 还提供可选的 AI 字幕生成与翻译功能；相关程序和模型不包含在本包中，可按需安装。更多界面功能、支持范围和使用方法见 [Oxbow 中文文档](https://github.com/wzv5/oxbow-player/blob/v0.1.7/README.zh-CN.md)。

### 运动补帧

默认使用 mpv 的 `display-resample` 同步和内置帧混合插值。需要更明显的运动补帧时，可以手动选择：

- **open-svpflow**：社区开源的 SVPFlow 兼容实现，使用 [mpvTools](https://github.com/mpvConfig/mpvTools) 的 MQ 脚本，目标 60 fps。
- **MVTools**：通过 CPU 进行运动补偿，同样使用 mpvTools 的 MQ 脚本，目标 60 fps。

默认插值、open-svpflow 和 MVTools 三种模式互斥。再次选择当前的 open-svpflow 或 MVTools 会恢复 mpv 默认插值；接近或高于目标帧率的片源会跳过补帧。实际流畅度和画面效果取决于片源、显示器及硬件。

open-svpflow 脚本处理时会转为 8 位 YUV420；识别到 PQ/HLG HDR 时会阻止启用或自动关闭。MVTools 的 10 位 YUV420 输出已用合成视频测试，HDR 元数据及真实片源表现仍需按实际情况核查。

### 画面缩放与超分

- **mpv 默认缩放**：使用 `high-quality` 预设中的 `ewa_lanczossharp`，作为默认画面。
- **NVIDIA RTX VSR**：使用驱动提供的视频超分功能；需要支持的 NVIDIA RTX 显卡，以及在 NVIDIA 控制面板或 NVIDIA App 中启用超分辨率。
- **FSRCNNX**：使用 x2 16 GLSL 着色器进行亮度放大，在需要足够放大时触发。

三种缩放模式互斥，与补帧模式独立选择。VSR 选中时根据当前显示器尺寸计算倍率，最高 2 倍；画面尺寸不小于显示器时恢复默认缩放。FSRCNNX 需要画面宽和高均放大超过约 1.2 倍才会运行。是否获得 VSR 增强，以及同时开启超分和补帧的性能，取决于显卡、驱动和片源。

## 快捷键

| 快捷键 | 功能 |
| --- | --- |
| `Ctrl+Alt+1` | 恢复 mpv 默认插值 |
| `Ctrl+Alt+2` | 切换 open-svpflow 补帧 |
| `Ctrl+Alt+3` | 切换 MVTools 补帧 |
| `Ctrl+Alt+4` | 恢复 mpv 默认缩放 |
| `Ctrl+Alt+5` | 选择 RTX VSR 超分 |
| `Ctrl+Alt+6` | 选择 FSRCNNX 超分 |

播放器同时保留 mpv 和 Oxbow 的常用操作。自定义快捷键可在 `portable_config/input.conf` 中修改。

## 配置与目录

| 路径 | 说明 |
| --- | --- |
| `mpv.exe` | 播放器入口 |
| `portable_config/mpv.conf` | 播放、渲染、音频和字幕配置 |
| `portable_config/input.conf` | 自定义快捷键 |
| `portable_config/scripts/oxbow/` | Oxbow 插件与界面设置 |
| `portable_config/scripts/` | 补帧、缩放模式切换脚本 |
| `portable_config/vs/` | VapourSynth 补帧脚本与插件 |
| `portable_config/shaders/` | FSRCNNX 着色器 |
| `vs-runtime/` | 便携式 Python 和 VapourSynth 运行环境 |

当前视频配置针对 NVIDIA 显卡使用 `nvdec-copy` 硬解和 D3D11；其他硬件可在 `mpv.conf` 中调整 `hwdec`。配置中的 `d3d11-flip=no` 用于解决原使用环境下显示同步时的加速异常，可按自己的设备情况调整。

## 项目来源与致谢

- [mpv](https://github.com/mpv-player/mpv) 与 [shinchiro/mpv-winbuild-cmake](https://github.com/shinchiro/mpv-winbuild-cmake)：播放器和 Windows 预编译构建。
- [Oxbow](https://github.com/wzv5/oxbow-player)：桌面界面、播放列表及其他交互功能。
- [open-svpflow](https://github.com/Z1xus/open-svpflow) 和 [VapourSynth MVTools](https://github.com/dubhatervapoursynth/vapoursynth-mvtools)：运动补帧插件。本包使用 open-svpflow `nightly-20261123-badc0debd33f` 和 MVTools 29。
- [mpvTools](https://github.com/mpvConfig/mpvTools)：open-svpflow 和 MVTools 的 MQ 补帧脚本。
- [VapourSynth](https://github.com/vapoursynth/vapoursynth) 和 [Python](https://www.python.org/)：便携式补帧运行环境，本包分别使用 R82 和 Python 3.14.0。
- [FSRCNN-TensorFlow](https://github.com/igv/FSRCNN-TensorFlow) 和 [mpv_PlayKit](https://github.com/hooke007/mpv_PlayKit)：FSRCNNX 着色器及其整理版本。
- [yt-dlp](https://github.com/yt-dlp/yt-dlp)：在线媒体链接支持。

各组件保留其原有版权和许可；具体许可与更新信息请参阅上游项目及随包的许可文件。
