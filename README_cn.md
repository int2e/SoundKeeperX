# SoundKeeperX

SoundKeeperX 是一款 macOS 菜单栏工具，通过输出低强度音频信号保持设备活跃，避免扬声器、DAC 或音频接口进入休眠/断连。

## 功能
- 菜单栏应用，操作快捷
- 多种输出选择模式（主输出 / 全部 / 数字 / 模拟 / 自定义）
- 多种信号类型：仅保持打开、静音、间歇、正弦、白噪、棕噪、粉噪
- 可调频率、振幅、间歇时序
- 开机启动开关
- 设备级诊断状态
- 内置语言切换（英文 / 简体中文）

## 环境要求
- macOS 14 及以上（适配 macOS 14/15）
- Xcode 15 及以上（Swift 5）

## 构建与运行
1. 使用 Xcode 打开 `SoundKeeperX.xcodeproj`。
2. 选择 `SoundKeeperX` scheme。
3. Build and Run。

## 使用说明
- 点击菜单栏图标开关音频保持输出。
- 打开 **设置...** 配置输出选择与信号类型。
- 在 **诊断** 查看每个设备的引擎状态。

## 设置说明
- **类型** 决定保持音频活跃的信号。
- **频率** 只对「正弦」和「间歇」生效。
- **开启/关闭/淡入淡出** 只对「间歇」生效。
- 语言切换后 UI 文案立即更新。

## 多语言
语言资源使用 JSON 存储：
- `SoundKeeperX/Resources/localization_en.json`
- `SoundKeeperX/Resources/localization_zh-Hans.json`

如需新增语言，创建 `localization_<code>.json` 文件并加入 app bundle。

## 排查
- 若菜单栏显示正常但未保持音频活跃，请在 **诊断** 查看设备状态。
- 不同设备可能对信号类型敏感，可尝试「正弦」或「白噪」。

## 许可
保留所有权利。如需发布，请添加 License 文件。
