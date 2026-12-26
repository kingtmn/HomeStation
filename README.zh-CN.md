# HomeStation

**给旧 Android 手机第二次生命。**

一部约 24 美元的二手 Android 手机。  
一块 21.5 英寸触摸屏。  
一台独立工作站。

手机购入价为人民币 170 元（约合 24 美元）。显示器、扩展坞、DAC 和其他外设都不包含在这 24 美元里。

**本地预览：** 克隆本仓库后，用浏览器打开 [`demo/index.html`](demo/index.html)。  
**在线预览：** [在线演示](https://kingtmn.github.io/HomeStation/)  
[English](README.md)

![仪表盘演示截图](docs/images/dashboard-demo.png)

*上图是带模拟数据的浏览器演示截图，不是我的桌面实拍。*

## HomeStation 是什么？

HomeStation 把闲置 Android 手机变成触摸仪表盘和扩展坞工作站。

插上坞就能用，拔下来又是一部手机。

日常使用不需要电脑。应用由你自己选择。你的应用，你的仪表盘。

我平时桌上用的是已验证的原始自用版本。公开版 v1.4.0 做了通用化和脱敏，仍处于实机兼容性复验阶段。

## 为什么做这个

我花 170 元买了一台二手 OnePlus 7T，大约 24 美元。

家里已经有一块触摸显示器，我就想看看一台旧旗舰还能被推到哪一步。

刷了 LineageOS，修了 USB 音频路由，写了自己的仪表盘，也踩了不少 Android 的坑之后，我得到一台现在每天都在用的机器。

一开始只是个玩具。后来它在我桌上留了下来。

## 功能

- 全屏仪表盘：时钟、日期、天气、媒体、快捷入口
- 兼容外屏接入时进入工作站界面
- 全局返回浮标
- 在播放器提供标准 Android MediaSession 时，显示标题、艺术家、封面并控制播放
- 可选 Magisk 脚本：坞模式、限充、音频观察
- 无需手机、Root 或登录的浏览器预览

这些是公开源码里已经实现的能力，并不等于公开版 v1.4.0 的全部功能都经过长期实机验证。

## 硬件组成

自用版本作为日常主力验证过的硬件：

| 部件 | 实际使用 |
|---|---|
| 手机 | OnePlus 7T（1+7T），骁龙 855+，8 GB / 256 GB |
| 系统 | LineageOS 24 / Android 17，Magisk |
| 扩展坞 | 带 HDMI、USB 和供电的 USB-C 坞 |
| 显示器 | 21.5 英寸 1920×1080 触摸屏 |
| DAC | Topping DX3 Pro+（可选） |

有线外屏要求手机本身支持 USB-C 视频输出。很多手机并不支持。

## 快速开始

1. 在本地打开 [`demo/index.html`](demo/index.html)，无需安装。
2. 自行构建或侧载 Android 应用，见 [docs/installation.md](docs/installation.md)。
3. 从启动器打开 HomeStation，这是基础模式。
4. 完整坞模式必须由你明确选择安装。限充默认关闭。

## 基础模式与完整模式

| 等级 | 需要什么 | 能做什么 |
|---|---|---|
| 1. 浏览器预览 | 任意现代浏览器 | 布局、演示媒体、快捷入口编辑 |
| 2. 基础 Android | 兼容 Android 手机，无需 Root | 仪表盘、自行设置城市后的天气、应用快捷启动、授权后的媒体控制 |
| 3. 完整坞模式 | Root、Magisk、USB-C 视频输出、扩展坞 | 外屏自动管理、守护脚本、可选项限充、可选 DAC 说明 |

某项能力如果依赖硬件或权限，界面会明确提示，不会假装成功。

## 自定义应用

长按快捷入口，或点编辑。可以选择任意已安装且可启动的应用，改名、排序、删除，或恢复默认。

HomeStation 不分发第三方 APK，也不绑定某个音乐或聊天应用。

## 从源码构建

需要 JDK 17，以及带 `platforms;android-36` 和较新 `build-tools` 的 Android SDK。

```bash
export ANDROID_HOME="$HOME/Library/Android/sdk"
export JAVA_HOME="/path/to/jdk-17"
./app/build.sh
```

Windows：

```powershell
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
.\app\build.ps1
```

公开版包名是 `dev.homestation.dashboard`，版本 `1.4.0`。

## 兼容性

目前的日常实机使用来自一台 OnePlus 7T，跑的是自用 v1.3。公开版 v1.4.0 还需要重新做设备复验。其他手机如果能安装该 APK，可能可以使用基础模式。坞站功能取决于视频输出、系统行为和 Root。

见 [docs/compatibility.md](docs/compatibility.md)。

## 已知限制

- 外屏热插拔后偶发变成小窗口，重插或重启可恢复。
- 不保证所有应用都支持外接显示器或完整媒体控制。
- USB DAC 策略补丁仅针对 OnePlus 7T 案例。
- 无电池直供尚未完成。
- 限充依赖可写的 `input_suspend` 节点，且默认关闭。
- 公开版 v1.4.0 尚未重新安装到我的日常手机上。

## 故障排除

见 [docs/troubleshooting.md](docs/troubleshooting.md)。

## 路线图

- 公开版 v1.4.0 的实机复验
- 收集更多机型报告
- 在不杀 SystemUI 的前提下改善热插拔恢复
- 审核后再考虑正式签名发布

## 参与贡献

见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 许可

HomeStation 自有代码采用 MIT。见 [LICENSE](LICENSE) 与 [NOTICE](NOTICE)。
