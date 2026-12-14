# mpv-package

Windows 便携版 mpv 播放器，集成 Oxbow Player 桌面界面和个人播放配置。Release 提供解压即用的压缩包。

- mpv Windows 预编译构建：[shinchiro/mpv-winbuild-cmake](https://github.com/shinchiro/mpv-winbuild-cmake)
- 桌面前端：[wzv5/oxbow-player](https://github.com/wzv5/oxbow-player)
- 运动补帧：[open-svpflow](https://github.com/Z1xus/open-svpflow)、[VapourSynth MVTools](https://github.com/dubhatervapoursynth/vapoursynth-mvtools)
- 补帧脚本：[mpvTools](https://github.com/mpvConfig/mpvTools)
- 脚本运行环境：[VapourSynth](https://github.com/vapoursynth/vapoursynth)、[Python](https://www.python.org/)

## 使用

从 Releases 下载播放器压缩包，解压后运行 `mpv.exe`，或将视频文件拖入播放器。播放器设置位于 `portable_config/mpv.conf`，Oxbow 插件位于 `portable_config/scripts/oxbow/`。

配置使用 NVIDIA `nvdec-copy` 硬解和 D3D11，其他硬件可按需调整 `hwdec`；使用显示同步和帧混合插值；本机通过关闭 D3D11 flip 模式解决同步加速异常。关闭 mpv 内置 OSC，由 Oxbow 提供界面。各项设置说明见配置文件。

源码仓库中的大型二进制文件使用 Git LFS 管理；克隆时需安装 Git LFS。直接下载 Release 压缩包无需 Git LFS。

播放器及插件归各自项目所有，其更新和许可信息请参阅上游项目。

## 手动切换运动补帧

播放器默认使用 mpv 的显示同步和内置帧混合。播放视频时按 `Ctrl+Alt+S` 切换 open-svpflow，按 `Ctrl+Alt+M` 切换 MVTools；再次按相同快捷键恢复 mpv 内置插值，也可按 `Ctrl+Alt+D` 直接恢复。三种模式互斥，运动补帧模式的目标帧率均为 60 fps；Oxbow 自定义工具栏也配置了三个入口。快捷键统一在 `portable_config/input.conf` 中设置。

本配置使用 [open-svpflow](https://github.com/Z1xus/open-svpflow)（社区开源重实现，nightly-20261123-badc0debd33f）、[MVTools 29](https://pypi.org/project/vapoursynth-mvtools/29/) 和 [mpvTools](https://github.com/mpvConfig/mpvTools) 的 MQ 脚本，随包使用便携版 [VapourSynth R82](https://github.com/vapoursynth/vapoursynth/releases/tag/R82) 和 Python 3.14.0，不需要更改系统 Python 或系统环境变量。组件协议见对应目录的 LICENSE 文件。

open-svpflow 脚本会将需要处理的视频转为 8 位 YUV420，因此开启时不保留 10 位精度；检测到 PQ/HLG HDR 时会阻止启用或自动关闭。MVTools 使用 CPU 运算，10 位 YUV420 合成视频测试保留 10 位；HDR 元数据和实际片源仍需核查。两种脚本对接近或高于 60 fps 的片源会跳过补帧。
