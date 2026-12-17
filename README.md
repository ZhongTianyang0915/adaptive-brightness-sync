# Adaptive Brightness Sync

When your laptop dims at night, your external monitors can dim with it. Set each display to follow at a different ratio, stay within a comfortable range, or hold a fixed brightness. For example, at 75% with no offset, a laptop setting of 70 gives an external setting of 53.

Windows 11 · WMI laptop brightness sensor · DDC/CI monitor. Direct mode works without Twinkle Tray.

**[Download ZIP](https://github.com/ZhongTianyang0915/adaptive-brightness-sync/releases/latest)** · **[简体中文](#简体中文)**

1. Enable DDC/CI in the monitor menu. Direct mode reads and writes VCP 0x10. Cloned displays and some docks may not expose a single controllable panel. If needed, run [**Twinkle Tray**](https://github.com/xanderfrangos/twinkle-tray), select it under **Control method** and save. Check the preview before enabling a new display.
2. Extract the ZIP and double-click Install.cmd. Open **Adaptive Brightness Sync** from Start. Select a display, enable sync and choose Save. A fresh install leaves every monitor disabled until you opt in.
3. Edit one display at a time. Save before switching monitors. Closing the window hides it in the system tray. Double-click its tray icon or launch it again for settings. Pause temporarily suspends all writes. Exit stops the app.

| Control | Behavior |
| --- | --- |
| Curve exponent | 0.20–3.00. Apply 100 × (input / 100) ^ exponent before the ratio. At 2.00, 50 becomes 25. The default 1.00 is linear. |
| Ratio and offset | Round laptop × ratio / 100 + offset. At 75%, 70 becomes 53. Ratio 0–300%, offset −100 to +100. |
| Minimum / maximum | Clamp the result to the selected range. 10–80 keeps a calculated 5 at 10 and 90 at 80. |
| Fixed | Hold the selected value within the same limits, even when the laptop sensor is unavailable. |
| Minimum change | Ignore small differences to reduce flicker. Out-of-range readings and fixed mode override this threshold. |
| Start at sign-in | Save a per-user Startup shortcut. Disable and save to remove it. |

The panel is checked every 3 seconds. The external display is checked on changes and about every 15 seconds. Values are percentages of device controls, not measured luminance. If DDC/CI is unavailable, check the cable, dock and monitor menu. The tool never lowers brightness below a hardware limit.

Profiles live under %LOCALAPPDATA%\AdaptiveBrightnessSync. To remove the app, disable startup and save, exit, remove the Start shortcut and delete %LOCALAPPDATA%\Programs\AdaptiveBrightnessSync. Run Brightness.ps1 with -SelfTest for math checks, -TestUI for a read-only control check or -Preview for detected targets. -MigrateLocal is an optional first-run migration for a single external display with no existing profiles. It enables 75% sync with a floor of 10 or the current brightness, whichever is lower.

## 简体中文

晚上笔记本自动调暗了，外接显示器却还很亮？让每台显示器按自己的比例跟随笔记本，设置亮度上下限，或锁定在固定值。例如，比例设为 75%、偏移为 0 时，笔记本亮度为 70，外接屏就会调到 53。

需要 Windows 11、能通过 WMI 读取亮度的笔记本内屏，以及支持 DDC/CI 的显示器。直连模式无需安装 Twinkle Tray。

1. 在外接屏菜单中打开 DDC/CI。默认直连模式使用 VCP 0x10。部分扩展坞或复制模式不支持独立调节。需要时可启动 Twinkle Tray，在控制方式里选择它并保存。先检查预览值再启用。
2. **[下载](https://github.com/ZhongTianyang0915/adaptive-brightness-sync/releases/latest)** 并解压，双击 Install.cmd。从开始菜单打开 Adaptive Brightness Sync，选择显示器，勾选同步并保存。新安装默认不接管任何显示器。
3. 切换显示器前请保存。关闭窗口后程序驻留系统托盘，双击图标或重新启动快捷方式即可打开设置。暂停可暂时停止调节，退出会关闭程序。

| 设置 | 效果 |
| --- | --- |
| 曲线指数 | 0.20–3.00。先算 100 × (输入值 / 100) ^ 指数，再应用比例和偏移。指数为 2 时，50 变为 25。默认 1 保持线性。 |
| 比例和偏移 | 笔记本亮度 × 比例 + 偏移，四舍五入。默认 75%，70 对应 53。比例可设 0–300%，偏移可设 −100 到 +100。 |
| 最低和最高亮度 | 例如设置 10–80，计算值为 5 时输出 10，为 90 时输出 80。 |
| 锁定亮度 | 固定在指定值，仍遵守上下限，内置屏幕不可用时也能工作。 |
| 最小变化量 | 忽略小幅变化以减少闪烁，超出上下限及锁定模式时优先纠正。 |
| 登录时启动 | 勾选后保存即可随当前用户登录启动，取消勾选并保存可关闭。 |

每 3 秒检查笔记本亮度，在亮度变化时或约每 15 秒检查外接显示器。百分比是设备控制值，不等于实际物理亮度。若无法调节，请检查线缆、扩展坞和显示器菜单。程序无法突破显示器硬件最低亮度。

配置保存在 %LOCALAPPDATA%\AdaptiveBrightnessSync。卸载时取消登录启动并保存，退出应用，删除开始菜单快捷方式和 %LOCALAPPDATA%\Programs\AdaptiveBrightnessSync。Brightness.ps1 支持 -SelfTest 计算测试、-TestUI 只读界面检查、-Preview 预览目标。可选的 -MigrateLocal 仅用于无历史配置且只有一台外接显示器时迁移，启用 75% 同步，下限取 10 和当前亮度中的较小值。
