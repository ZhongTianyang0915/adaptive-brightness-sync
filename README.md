# Adaptive Brightness Sync

[〔→ English〕](#english) · [〔→ 简体中文〕](#简体中文) · [〔→ 繁體中文（臺灣）〕](#繁體中文臺灣)

## English

When your laptop dims, your external monitors can dim with it. Set each display to follow at its own ratio, stay within a comfortable range, or hold a fixed brightness. Adaptive Brightness Sync v1.2.0 is for Windows 11 laptops with a WMI brightness sensor and external monitors that support DDC/CI. Direct mode works without Twinkle Tray.

[〔↓ Download the latest release ZIP〕](https://github.com/ZhongTianyang0915/adaptive-brightness-sync/releases/latest)

### Install and use

1. Enable DDC/CI in your monitor's menu. The default direct mode uses VCP 0x10. Cloned displays and some docks may prevent independent control. If needed, open Twinkle Tray, select it under **Control method**, and save. [〔↗ Twinkle Tray on GitHub〕](https://github.com/xanderfrangos/twinkle-tray)
2. Extract the ZIP and double-click `Install.cmd`. Open **Adaptive Brightness Sync** from Start. On a fresh install, check the preview before enabling **Sync this display** and saving. Each display starts with sync disabled.
3. Use **Language** to choose English, 简体中文, or 繁體中文（臺灣）. The panel and tray menu update immediately. The choice is saved for your Windows account. The app follows the Windows display language on first use, with English as the fallback for other languages.
4. Save before switching displays. Closing the window hides it in the system tray. Double-click its icon or reopen the Start shortcut to show settings. **Pause** suspends brightness writes. **Exit** stops the app.

### Brightness controls

| Control | Behavior |
| --- | --- |
| Curve exponent | 0.20–3.00. Apply 100 × (input / 100) ^ exponent before the ratio. At 2.00, 50 becomes 25. The default 1.00 is linear. |
| Ratio and offset | Round the adjusted laptop level × ratio / 100 + offset. At the default 75% ratio, with exponent 1 and zero offset, 70 becomes 53. Ratio 0–300%, offset −100 to +100. |
| Minimum and maximum | Clamp the result to the chosen range. With 10–80, a calculated 5 becomes 10 and 90 becomes 80. |
| Fixed brightness | Hold the chosen value within the same limits, including when the laptop sensor is unavailable. |
| Minimum change | Ignore small differences to reduce flicker. Out-of-range readings and fixed mode override this threshold. |
| Start at sign-in | Enable and save to create a Startup shortcut for your account. Disable and save to remove it. |

The app checks the laptop display every 3 seconds and external monitors when laptop brightness changes or about every 15 seconds. Percentages represent device control values. If DDC/CI is unavailable, check the cable, dock, and monitor menu. The monitor's hardware sets its minimum usable brightness.

### Settings, tests, and removal

Profiles and language preferences live under `%LOCALAPPDATA%\AdaptiveBrightnessSync`. To update a running copy, exit it from the tray and run the new installer. To uninstall, clear **Start at sign-in** and save, exit the app, then remove the Start shortcut and `%LOCALAPPDATA%\Programs\AdaptiveBrightnessSync`.

Run `Brightness.ps1 -SelfTest` for offline math and language tests, `-TestUI` for a read-only check with connected displays, or `-Preview` to list detected targets. The optional `-MigrateLocal` mode requires one external display and no existing profiles. It enables 75% sync with a floor of 10 or the current brightness, whichever is lower.

## 简体中文

笔记本调暗时，外接显示器也可以跟着调暗。每台显示器可使用自己的同步比例、亮度范围或固定值。自适应亮度同步 v1.2.0 适用于 Windows 11，需要能通过 WMI 读取亮度的笔记本内屏，以及支持 DDC/CI 的外接显示器。直连模式无需安装 Twinkle Tray。

[〔↓ 下载最新版本 ZIP〕](https://github.com/ZhongTianyang0915/adaptive-brightness-sync/releases/latest)

### 安装和使用

1. 在外接显示器的菜单中启用 DDC/CI。默认直连模式使用 VCP 0x10。复制显示模式和部分扩展坞可能无法独立调节亮度。需要时，启动 Twinkle Tray，在**控制方式**中选择它并保存。 [〔↗ Twinkle Tray 的 GitHub 仓库〕](https://github.com/xanderfrangos/twinkle-tray)
2. 解压 ZIP，双击 `Install.cmd`，从开始菜单打开 **Adaptive Brightness Sync**。首次安装时，先检查预览值，再勾选**同步此显示器**并保存。每台显示器默认关闭同步。
3. 通过**语言**选择 English、简体中文或繁體中文（臺灣）。界面和系统托盘菜单会立即更新，选择保存在当前 Windows 账户下。首次启动跟随 Windows 显示语言，其他语言默认使用英语。
4. 切换显示器前请先保存。关闭窗口后，程序会留在系统托盘。双击托盘图标或再次打开开始菜单中的快捷方式，即可回到设置。**暂停**会暂停调节亮度，**退出**会结束程序。

### 亮度设置

| 设置 | 效果 |
| --- | --- |
| 曲线指数 | 0.20–3.00。先计算 100 ×（输入值 / 100）^ 指数，再应用比例和偏移。指数为 2 时，50 变为 25。默认 1.00 为线性。 |
| 亮度比例和偏移 | 曲线调整后的笔记本亮度 × 比例 / 100 + 偏移，四舍五入。比例为默认的 75%、指数为 1、偏移为 0 时，70 对应 53。比例为 0–300%，偏移为 −100 到 +100。 |
| 最低和最高亮度 | 将结果限制在指定范围内。例如范围为 10–80 时，计算值 5 调整为 10，90 调整为 80。 |
| 锁定亮度 | 保持指定亮度，仍遵守上下限。笔记本内屏亮度读不到时也能工作。 |
| 最小变化量 | 忽略小幅变化以减少闪烁。亮度超出上下限或处于锁定模式时，优先调节。 |
| 登录时启动 | 勾选并保存，为当前用户创建启动快捷方式。取消勾选并保存，可移除快捷方式。 |

程序每 3 秒检查笔记本内屏亮度，在亮度变化时或每隔约 15 秒检查外接显示器。百分比是设备控制值。如果 DDC/CI 不可用，请检查线缆、扩展坞和显示器菜单。最低可用亮度由显示器硬件决定。

### 配置、测试和卸载

显示器配置和语言偏好保存在 `%LOCALAPPDATA%\AdaptiveBrightnessSync`。如果程序正在运行，请先从托盘退出，再运行新版安装程序。卸载时，取消**登录时启动**并保存，退出程序，然后删除开始菜单快捷方式和 `%LOCALAPPDATA%\Programs\AdaptiveBrightnessSync`。

运行 `Brightness.ps1 -SelfTest` 可以离线测试计算和语言设置。使用 `-TestUI` 可以对已连接的显示器做只读检查，使用 `-Preview` 可以列出检测到的目标亮度。可选的 `-MigrateLocal` 需要连接一台外接显示器，且没有历史配置。它会启用 75% 的同步比例，下限取 10 和当前亮度中的较小值。

## 繁體中文（臺灣）

筆電調暗時，外接顯示器也能跟著調暗。每部顯示器都可以設定不同的同步比例、亮度範圍或固定值。自適應亮度同步 v1.2.0 適用於 Windows 11，需要能透過 WMI 讀取亮度的筆電內建螢幕，以及支援 DDC/CI 的外接顯示器。直接控制模式無須安裝 Twinkle Tray。

[〔↓ 下載最新版本 ZIP〕](https://github.com/ZhongTianyang0915/adaptive-brightness-sync/releases/latest)

### 安裝與使用

1. 在外接顯示器的選單中啟用 DDC/CI。預設的直接控制模式使用 VCP 0x10。使用同步顯示模式或部分擴充基座時，可能無法獨立調整亮度。需要時可開啟 Twinkle Tray，在**控制方式**中選取它並儲存。 [〔↗ Twinkle Tray 的 GitHub 儲存庫〕](https://github.com/xanderfrangos/twinkle-tray)
2. 解壓縮 ZIP，按兩下 `Install.cmd`，從開始功能表開啟 **Adaptive Brightness Sync**。首次安裝時，請先確認預覽值，再勾選**同步這部顯示器**並儲存。每部顯示器預設停用同步。
3. 使用**語言**選擇 English、简体中文或繁體中文（臺灣）。設定面板和通知區域選單會立即更新，偏好會儲存在目前的 Windows 帳戶下。首次啟動時會依 Windows 顯示語言選擇介面，其他語言則預設使用英文。
4. 切換顯示器前請先儲存。關閉視窗後，程式會留在通知區域。按兩下圖示或再次開啟開始功能表的捷徑，即可回到設定。**暫停**會暫停調整亮度，**結束**會關閉程式。

### 亮度設定

| 設定 | 效果 |
| --- | --- |
| 曲線指數 | 0.20–3.00。先算 100 ×（輸入值 / 100）^ 指數，再套用比例和偏移。指數為 2 時，50 變為 25。預設值 1.00 為線性。 |
| 亮度比例與偏移 | 套用曲線後的筆電亮度 × 比例 / 100 + 偏移，再四捨五入。在預設比例 75%、指數 1、偏移 0 時，70 會對應到 53。比例為 0–300%，偏移為 −100 至 +100。 |
| 最低與最高亮度 | 將結果限制在指定範圍內。例如範圍為 10–80 時，計算值 5 會調為 10，90 會調為 80。 |
| 固定亮度 | 將亮度維持在指定值，並遵守上下限。無法讀取筆電內建螢幕亮度時也能運作。 |
| 最小變動量 | 忽略小幅變動以減少閃爍。亮度超出上下限或在固定亮度模式下會優先調整。 |
| 登入時啟動 | 勾選並儲存，會為目前使用者建立啟動捷徑。取消勾選並儲存即可移除捷徑。 |

程式每 3 秒檢查筆電內建螢幕的亮度，在亮度變動時或約每 15 秒檢查外接顯示器。百分比代表裝置的控制值。若 DDC/CI 無法使用，請檢查連接線、擴充基座和顯示器選單。最低可用亮度取決於顯示器硬體。

### 設定檔、測試與解除安裝

顯示器設定檔和語言偏好儲存在 `%LOCALAPPDATA%\AdaptiveBrightnessSync`。更新執行中的版本時，請先從通知區域結束程式，再執行新版安裝程式。解除安裝時，請取消**登入時啟動**並儲存，結束程式後刪除開始功能表捷徑和 `%LOCALAPPDATA%\Programs\AdaptiveBrightnessSync`。

執行 `Brightness.ps1 -SelfTest` 可離線測試亮度計算和語言設定。使用 `-TestUI` 可對已連線的顯示器做唯讀檢查，使用 `-Preview` 可列出偵測到的目標亮度。選用的 `-MigrateLocal` 需要連接一部外接顯示器，且尚未有設定檔。它會啟用 75% 的同步比例，下限取 10 和目前亮度中較小的值。
