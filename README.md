# mpv-package

Windows 便携版 mpv 播放器，集成 Oxbow Player 桌面界面和个人播放配置。Release 提供解压即用的压缩包。

- mpv Windows 预编译构建：[shinchiro/mpv-winbuild-cmake](https://github.com/shinchiro/mpv-winbuild-cmake)
- 桌面前端：[wzv5/oxbow-player](https://github.com/wzv5/oxbow-player)

## 使用

从 Releases 下载播放器压缩包，解压后运行 `mpv.exe`，或将视频文件拖入播放器。播放器设置位于 `portable_config/mpv.conf`，Oxbow 插件位于 `portable_config/scripts/oxbow/`。

配置使用 NVIDIA `nvdec-copy` 硬解和 D3D11，其他硬件可按需调整 `hwdec`；使用显示同步和帧混合插值；本机通过关闭 D3D11 flip 模式解决同步加速异常。关闭 mpv 内置 OSC，由 Oxbow 提供界面。各项设置说明见配置文件。

源码仓库中的大型二进制文件使用 Git LFS 管理；克隆时需安装 Git LFS。直接下载 Release 压缩包无需 Git LFS。

播放器及插件归各自项目所有，其更新和许可信息请参阅上游项目。