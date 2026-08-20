# 休息提醒（break-reminder）

一个常驻 Windows 系统托盘的轻量提醒工具：在每个小时的 **00 / 20 / 40 分** 弹出系统通知，提醒你**看一下远处、活动一下身体**。

## 功能

- 整点对齐提醒：固定在每小时的 00、20、40 分触发，与启动时间无关
- 启动后自动隐藏到系统托盘，无窗口、无控制台
- 双击托盘图标：立即提醒一次
- 右键托盘图标：立即提醒 / 退出
- 通知通过 Windows 系统通知（Toast）弹出，应用名显示为"休息提醒"

## 使用

直接双击 `休息提醒.exe` 即可，程序会静默进入托盘。

## 开机自启

仓库构建脚本会自动在启动文件夹创建快捷方式：

```
%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\BreakReminder.lnk
```

如需取消开机自启，删除该快捷方式即可。

## 从源码构建

需要 Windows 自带的 PowerShell 5.1+（依赖 .NET Framework 的 `Add-Type` 编译，无需安装任何额外工具）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File build.ps1
```

`build.ps1` 会：

1. 将内嵌的 C# 源码编译为 `休息提醒.exe`（WindowsApplication，无控制台窗口）
2. 创建开机自启快捷方式

修改提醒文案或触发时间，编辑 `build.ps1` 中内嵌的 C# 源码（`Message` 字段和 `Arm()` 方法），重新编译并重启程序即可。

## 说明

- 如果系统开启了"专注助手/勿扰模式"，通知会被收进通知中心而不弹出，需要在系统设置里放行
- 托盘图标可能被收进任务栏"隐藏的图标"折叠区
