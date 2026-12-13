# RamenOvernight · 熟麵過夜 MOD

讓《Japanese Ramen Simulator》裡放在工作檯上的熟麵留到隔天。只要拉麵碗裡已有熟麵，就算還沒加湯、沒放配料或沒放進冰箱，也會跳過收店時的整碗清空判定。

**[下載 v1.1 安裝包](https://github.com/Alanlvhsm/RamenOvernight/releases/download/v1.1/RamenOvernight-1.1.zip)** · [版本說明](https://github.com/Alanlvhsm/RamenOvernight/releases/tag/v1.1) · [回報問題](https://github.com/Alanlvhsm/RamenOvernight/issues)

> [!IMPORTANT]
> 僅支援 Windows x64、Steam Build **26941433**。這是非官方 MOD，安裝時會備份並修改遊戲主程式，不會讀寫存檔。已通過離線模擬和遊戲副本的安裝與還原測試，尚未在遊戲中實測換日、讀檔或多人連線。

| 收店時的狀態 | MOD 的處理 |
| --- | --- |
| 拉麵碗中有熟麵，含已加湯或配料的拉麵 | 保留整碗內容物 |
| 碗裡只有湯、醬汁或配料 | 沿用原版規則 |
| 生麵、煮麵機中的麵及其他食物 | 沿用原版規則 |

MOD 不會復原已消失的食物，也不會阻止用餐、手動倒掉或其他清理機制。

## 安裝及還原

1. 關閉遊戲並等待 Steam 更新完成。預留約 450 MB 空間。
2. 下載並完整解壓縮 ZIP，將三個 CMD 檔和 PowerShell 腳本留在同一個資料夾。
3. 在 Steam 收藏庫中右鍵點選《Japanese Ramen Simulator》，選擇「管理」→「瀏覽本機檔案」。在開啟的檔案總管按 **Ctrl + L**、**Ctrl + C** 複製完整資料夾路徑。
4. 雙擊 `Install.cmd`，貼上剛才複製的路徑，按 **Enter**。看到安裝完成及 SHA-256 驗證通過後，再從 Steam 啟動遊戲。

雙擊 `Status.cmd` 可唯讀檢查狀態。要移除 MOD，請關閉遊戲並雙擊 `Restore.cmd`。兩者都會詢問資料夾路徑。還原後會保留原版備份。

### 可以貼上哪些路徑？

下列範例中的磁碟和資料夾名稱可以不同。建議直接複製 Steam 開啟的遊戲資料夾路徑。

| 資料夾 | 範例 |
| --- | --- |
| 遊戲根目錄 | `E:\SteamLibrary\steamapps\common\Japanese Ramen Simulator` |
| Steam 遊戲庫 | `E:\SteamLibrary` |
| 遊戲主程式資料夾 | `E:\SteamLibrary\steamapps\common\Japanese Ramen Simulator\RealRamenSimulator\Binaries\Win64` |

路徑可以包含空格或外層引號。找不到主程式時可以重新輸入，留空按 **Enter** 即可取消。工具不會記住路徑。使用 PowerShell 的人仍可傳入 `-Bin` 略過提示。

已安裝 v1.0 的玩家不必重新套用 MOD。v1.1 只更新工具，能辨識舊版修改與備份。

### 第一次試用

在單人遊戲的工作檯上放一碗熟麵，旁邊放一碗只有湯的拉麵作為對照。睡到隔天，檢查熟麵是否仍在、只有湯的碗是否依原規則清空。回報問題時請附上遊戲版本、碗裡的內容物、擺放位置及換日結果。

## 相容性與備份

- 安裝前會驗證整個主程式的 SHA-256。遇到未知版本或其他修改時，工具會停止。
- 備份位於遊戲主程式旁，檔名為 `RealRamenSimulator-Win64-Shipping.exe.RamenOvernight.26941433.bak`。
- Steam 更新或驗證遊戲檔案可能移除 MOD。請勿將舊版備份覆蓋到新版遊戲。
- [完整腳本](RamenOvernight.ps1) 只修改拉麵碗的 `ShouldDiscardAtDayEnd` 判定及相鄰對齊空間，並呼叫遊戲的 `GetAddedBoiledNoodleItemId` 辨識熟麵。儲存庫及安裝包均不含遊戲主程式、遊戲素材或存檔。
