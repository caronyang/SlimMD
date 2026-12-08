# SlimMD

[English](README.md) | [繁體中文](README.zh-Hant.md)

**SlimMD 是一套免費、開源的 Windows Markdown 編輯器與檢視器**，是 Electron
類 Markdown 工具的輕量替代方案。以 .NET 9 WinForms 與 WebView2 打造，CPU 與
記憶體佔用低、啟動快速，並正確處理 `.md` 檔編碼（UTF-8 / Big5 / GBK）。

![SlimMD 瀏覽模式](art/readme_browse_en.png)

## 功能

- **預設瀏覽模式** — 乾淨的渲染預覽，專心閱讀不分心。
- **編輯** — 點選工具列按鈕（或按 `Ctrl+E` / `F9`）切換為分割檢視：左側是
  Markdown 原始碼，右側是即時預覽。點選**隱藏編輯區**即可切回。

  ![SlimMD 分割檢視](art/readme_split_en.png)

- **區塊式捲動同步** — 編輯區與預覽區依「內容區塊」對應，而非同比例位置：
  渲染時記錄每個區塊的原始行號，任一區塊捲動時，另一邊會跳到對應的區塊
  （編輯停在 `## 4. 引用`，預覽就對到 `4. 引用`），兩邊資料量不成比例也
  照樣對齊。
- **工具列圖示** — 每個工具列動作（新增、開啟、儲存、另存新檔、匯出、編輯、
  語言、關於）標籤前都有小圖示；圖示以 GDI+ 即時繪製，不附帶任何圖檔。
- **快速開檔與載入提示** — 預覽引擎在視窗建立期間就開始啟動、檔案一選好就
  立即讀取，開檔明顯更快。文件準備期間，下方狀態列會顯示「正在讀取
  <檔名>…」與進度條，預覽區也同步顯示載入訊息。
- **開啟 / 新建 / 儲存 / 另存新檔** — `Ctrl+O`、`Ctrl+N`、`Ctrl+S`、
  `Ctrl+Shift+S`，瀏覽與編輯模式皆可使用。也可將 `.md` 檔拖放至視窗開啟，
  或在命令列傳入檔案：`SlimMD.exe notes.md todo.md`。
- **多檔案頁籤** — 可同時開啟多個 Markdown 檔，每個檔案在預覽區上方各佔
  一個頁籤，頁籤標題上有 **✕** 關閉鈕。切換頁籤時，唯一的編輯區會同步切換
  成該檔案的內容；儲存與匯出皆作用於目前頁籤，未存檔的頁籤會標示 `*`。
- **未存檔提醒** — 關閉頁籤或關閉視窗時，若檔案已編輯但尚未存檔，
  會先詢問是否存檔（是／否／取消）。
- **編碼正確處理** — 自動偵測 UTF-8（含/不含 BOM），並回退至系統 ANSI
  碼頁（Big5 / GBK / Windows-1252 …）。儲存時保留檔案原有的行尾格式
  （CRLF / LF）與編碼。
- **英文 / 中文介面** — 隨時從工具列的**語言**選單切換，設定會被記住。

  ![SlimMD 中文介面](art/readme_browse_zh.png)

- **匯出** — 工具列的**匯出**選單可將文件輸出為 **PDF**（A4、列印樣式、
  保留背景、無頁首頁尾）或自帶樣式的 **HTML** 檔（樣式內嵌、相對路徑的
  圖片／連結已改寫，檔案搬到哪裡都能正常顯示）。
- **關於對話框** — 標誌、版本、功能列表、儲存庫與授權連結。

  ![關於 SlimMD](art/readme_about_en.png)

- **亮色 / 暗色主題**，跟隨系統設定。
- **Mermaid 圖表** — ` ```mermaid ` 圍欄區塊會渲染成真正的圖表（循序圖、
  流程圖、類別圖、狀態圖、甘特圖、圓餅圖等），預覽、PDF 與匯出的 HTML 都會
  包含渲染結果。渲染器已內建於程式中（可離線使用），且只有文件真的含有圖表
  時才會載入；若圖表語法有誤，會保留原始程式碼區塊。
- **Markdown 支援**：標題、段落、強調、連結、圖片、清單（有序／任務清單）、
  引用、圍欄程式碼區塊（含語言標籤）、表格、水平線、行內程式碼、刪除線、
  HTML front-matter 區塊，以及原始 HTML（白名單過濾）。
- **連結以系統瀏覽器開啟**，不會在程式內瀏覽。
- **免安裝執行環境** — 不需另外安裝 .NET 執行環境。

## 系統需求

- Windows 10 1809+ / Windows 11（x64）
- Microsoft Edge WebView2 Runtime（Windows 11 已內建；安裝程式會自動偵測，
  缺少時提供下載連結）

## 安裝

執行 `dist\SlimMD-1.1.1-Setup.exe` — 僅安裝給目前使用者（不需要系統管理員
權限），預設安裝至 `%LOCALAPPDATA%\Programs\SlimMD`。

安裝程式提供選用項目：桌面捷徑、`.md` 檔關聯。

解除安裝：*設定 → 應用程式 → SlimMD*，或執行安裝資料夾中的 `unins000.exe`。

### 靜默安裝

```
SlimMD-1.1.1-Setup.exe /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
```

## 從原始碼建置

前置需求：.NET 9 SDK、Inno Setup 6、（選用）Node.js 執行渲染器測試、
（選用）Python + Pillow 重新產生圖示。

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1
```

執行內容：圖示產生 → 建置 → 渲染器測試 → 自足式發佈 → 安裝檔編譯。
產物位於 `dist\SlimMD-<version>-Setup.exe`。

常用旗標：`-SkipIcon`、`-SkipTests`、`-SkipInstaller`。

## 測試

| 指令 | 涵蓋範圍 |
|---|---|
| `node tests\render.test.js` | Markdown 渲染器 — 58 個單元測試 |
| `powershell -File tools\e2e.ps1` | UI 端對端 — 34 項檢查（瀏覽/分割切換、兩種模式的快捷鍵、文字選取、匯出選單、關於對話框、中英切換、設定持久化） |
| `powershell -File tools\export-test.ps1` | 匯出流程（選單 → 儲存對話框 → PDF/HTML 落盤，含 Mermaid SVG 驗證）— 21 項檢查 |
| `powershell -File tools\tabs-test.ps1` | 多檔案頁籤 + 未存檔關閉提醒 + 頁籤 ✕ 關閉鈕 — 15 項檢查 |
| `powershell -File tools\scroll-test.ps1` | 編輯區 ↔ 預覽區捲動同步（雙向）— 4 項檢查 |
| `powershell -File tools\blocksync-test.ps1` | 區塊式捲動同步：編輯區頂行 ↔ 預覽區頂部區塊對齊 — 7 項檢查 |
| `powershell -File tools\loading-test.ps1` | 載入狀態（狀態列 + 預覽區，中英各一輪）— 9 項檢查 |
| `powershell -File tools\pdf-test.ps1` | PDF 匯出分頁：含大圖表的文件不得產生空白頁 — 3 項檢查 |
| `powershell -File tools\installer-test.ps1` | 正式安裝檔：靜默安裝 → 執行 → 匯出選單 → 解除安裝 — 6 項檢查 |

## 專案結構

```
SlimMD.sln
src\SlimMD\            WinForms 應用程式
  MainForm.cs          工具列、分割檢視、檔案 I/O、PDF/HTML 匯出、設定
  ToolbarIcons.cs      GDI+ 繪製的工具列圖示（無圖檔資源）
  AboutDialog.cs       關於對話框
  AppInfo.cs           儲存庫 / 授權 / 版權常數
  Strings.cs           中英文 UI 字串
  MsgDialog.cs         在地化對話框
  AppSettings.cs       持久化設定（%LOCALAPPDATA%\SlimMD\settings.json）
  assets\              preview.html / preview.css / preview.js（渲染器）
  SlimMD.ico           程式圖示
tests\render.test.js   渲染器單元測試
tools\                 圖示產生器、E2E/匯出/安裝檔測試腳本與輔助工具
installer\SlimMD.iss    Inno Setup 腳本
build.ps1              完整建置管線
```

## 偵錯

啟動前於環境變數設定 `SLIMMD_DEBUG=1`，日誌會追加寫入
`%LOCALAPPDATA%\SlimMD\debug.log`。

## 授權

[MIT](LICENSE) © 2026 Caron Yang。
