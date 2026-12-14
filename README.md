# mpv + Oxbow 个人配置

Windows 下的 mpv 播放配置，搭配 Oxbow 桌面界面使用。这里保存播放器配置，不包含播放器或插件的二进制文件。

- mpv Windows 预编译版：[shinchiro/mpv-winbuild-cmake](https://github.com/shinchiro/mpv-winbuild-cmake)
- 桌面前端：[wzv5/oxbow-player](https://github.com/wzv5/oxbow-player)

## 使用

1. 从上述项目下载并解压适合系统的 mpv 构建。
2. 按 Oxbow 项目的安装说明，将其插件放入 `portable_config/scripts/oxbow/`。
3. 将本仓库的 `portable_config/mpv.conf` 放到 `mpv.exe` 同级目录的 `portable_config/` 中。

配置使用 NVIDIA `nvdec-copy` 硬解和 D3D11，其他硬件可按需调整 `hwdec`；使用音频同步，关闭 mpv 内置 OSC，由 Oxbow 提供界面。各选项说明见配置文件。