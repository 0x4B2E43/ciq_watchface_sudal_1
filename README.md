# Sudal Watch Face 開發手冊

## 1. 專案概述 (Project Overview)

本專案是一個基於 Garmin Connect IQ (Monkey C) 的數位錶面 (Watch Face)。
核心特色是使用自定義的 **Dot Matrix (點陣)** 渲染引擎來繪製時間、數據和圖示，呈現復古且高對比的視覺效果。

專案採用模組化架構，分為 `core` (通用核心) 和 `source` (應用實作) 兩大部分，方便未來擴充或移植。

---

## 2. 系統架構 (System Architecture)

### 2.1 目錄結構

```
sudal_1/
├── core/                   # 通用核心模組 (可重用於其他錶面)
│   ├── source/
│   │   ├── components/     # UI 元件 (DataFieldElement, TimeElement 等)
│   │   ├── interfaces/     # 介面定義 (BaseRenderer)
│   │   └── managers/       # 邏輯管理器 (DataManager, SettingsManager)
│
├── source/                 # 應用層實作
│   ├── sudal_1App.mc       # 應用程式入口
│   ├── views/              # 視圖層 (sudal_1View)
│   ├── drawables/          # 佈局繪製 (MainLayoutDrawable)
│   └── styles/
│       └── dot_matrix/     # 點陣渲染引擎實作 (DotMatrix, ThemeRenderer)
│
├── resources/              # 資源檔
│   ├── drawables/          # 圖片資源
│   ├── json/               # 點陣圖案定義 (patterns.json)
│   ├── layouts/            # 介面佈局 XML
│   ├── settings/           # 設定選單定義
│   └── strings/            # 字串資源
```

### 2.2 核心模組 (Core Module)

*   **Managers**:
    *   `DataManager`: 負責從系統 (`ActivityMonitor`, `SystemStats`, `SensorHistory`) 獲取數據 (如心率、步數、電量)。它緩存了數據以減少系統呼叫。
    *   `SettingsManager`: 負責讀取 `Properties`，處理付費/免費邏輯 (Premium Check)，以及複雜的「夜間模式」邏輯 (全域日夜 vs 個別欄位覆蓋)。
*   **Components**:
    *   `DataFieldElement`: 通用的數據顯示元件。包含圖示 (Icon) 和數值 (Text)。負責計算動態間距 (Dynamic Gap) 以確保視覺平衡。
    *   `TimeElement`: 顯示時間 (HH:MM)。
*   **Interfaces**:
    *   `BaseRenderer`: 定義了繪圖所需的標準介面 (如 `drawText`, `drawIcon`, `getTextWidth`)，讓 Components 與具體的渲染風格解耦。

### 2.3 應用實作 (App Implementation)

*   **Dot Matrix Engine (`source/styles/dot_matrix/`)**:
    *   `DotMatrix.mc`: 核心繪圖引擎。
        *   讀取 `patterns.json` 定義的 0/1 矩陣。
        *   支援動態 `dotSize` (點大小) 和 `spacing` (間距)。
        *   **Caching 機制**: 使用 `BufferedBitmap` 緩存已繪製的符號，提升效能。
        *   **Padding Calculation**: 動態掃描圖案的像素，計算精確的視覺邊界 (Visual Bounding Box)，解決圖示與文字的間距問題。
    *   `ThemeRenderer.mc`: 實作 `BaseRenderer` 介面。將通用的繪圖請求轉換為 `DotMatrix` 的具體操作。定義了不同大小 (Large, Small) 的具體參數。

---

## 3. 數據流程 (Data Flow)

### 3.1 初始化流程 (Initialization)

1.  **App Start (`sudal_1App.mc`)**: 初始化 `SettingsManager` 和 `DataManager`。
2.  **View Load (`sudal_1View.mc`)**: 載入 Layout。
3.  **Layout Load (`MainLayoutDrawable.mc`)**:
    *   實例化 `ThemeRenderer`。
    *   建立各個 UI 元件 (`TimeElement`, `DataFieldElement`...)。
    *   將 `Renderer`, `Settings`, `DataManager` 注入到元件中 (Dependency Injection)。

### 3.2 渲染迴圈 (Rendering Loop - `onUpdate`)

1.  **`sudal_1View.onUpdate(dc)`**:
    *   呼叫 `DataManager.update()` 更新感測器數據。
    *   呼叫 `View.onUpdate(dc)` 觸發 Layout 繪製。
2.  **`MainLayoutDrawable.draw(dc)`**:
    *   計算佈局座標 (置中、行距)。
    *   呼叫各個 Element 的 `draw()` 方法。
3.  **`DataFieldElement.draw(dc)`**:
    *   從 `SettingsManager` 獲取當前欄位類型 (考慮日夜模式)。
    *   從 `DataManager` 獲取對應數值。
    *   呼叫 `Renderer` 計算寬度與間距。
    *   **間距計算**: `Gap = TargetVisualGap - IconRightPadding - TextLeftPadding`。
    *   呼叫 `Renderer.drawIcon` 和 `Renderer.drawText`。
4.  **`ThemeRenderer` -> `DotMatrix`**:
    *   檢查 Cache 是否有對應 Bitmap。
    *   若無，根據 JSON Pattern 繪製點陣到 Bitmap 並緩存。
    *   將 Bitmap 繪製到螢幕 (`dc.drawBitmap`)。

---

## 4. 關鍵邏輯詳解

### 4.1 夜間模式 (Night Mode)

位於 `SettingsManager.mc`。
*   **免費版 (Free)**: 全域切換。根據日出日落時間，強制所有欄位顯示/隱藏，或切換為特定樣式。
*   **付費版 (Premium)**: 支援 "Night Data" 覆蓋。
    *   每個數據欄位都有對應的 `_night` 設定 (例如 `Data1` vs `Data1_Night`)。
    *   邏輯：如果是夜間，且設定了特殊的夜間數據類型，則顯示夜間數據；否則顯示日間數據或隱藏。

### 4.2 動態間距 (Dynamic Spacing)

位於 `DataFieldElement.mc` 與 `DotMatrix.mc`。
為了讓不規則形狀的圖示 (Icon) 與數字 (Text) 保持視覺上一致的距離：
1.  **Visual Gap**: 設定目標視覺間距 (例如 2 個單位)。
2.  **Scanning**: `DotMatrix` 掃描圖示最右側的像素行，與文字最左側的像素行。
3.  **Calculation**: 算出 "物理間距" (Physical Gap)，這可能是負值 (代表 Bounding Box 重疊)，但視覺上像素是不重疊的。

---

## 5. 開發者指南 (Developer Guide)

### 如何新增一個圖示?
1.  在 `resources/json/patterns.json` 的 `icons` 陣列中新增 0/1 矩陣。
2.  在 `core/source/managers/DataManager.mc` 定義新的數據類型 ID。
3.  在 `core/source/components/DataFieldElement.mc` 新增對應 ID 的數據獲取邏輯。

### 如何調整點的大小?
*   修改 `source/styles/dot_matrix/ThemeRenderer.mc` 中的 `SIZE_LARGE` 或 `SIZE_SMALL` 常數。
    *   格式: `[dotSize, spacing]`。

### 如何修改預設設定?
*   修改 `resources/settings/properties.xml` 中的預設值。
*   修改 `core/source/managers/SettingsManager.mc` 中的 `DEFAULT_` 常數以確保程式碼中的預設值同步。

---

## 6. 已知問題與注意事項

*   **記憶體限制**: 由於使用了大量的 `BufferedBitmap` 進行緩存，需注意舊款設備 (如 FR245) 的記憶體用量。
*   **系統預設錶面崩潰**: 若繪圖座標超出螢幕範圍，或記憶體溢出，手錶可能會強制切回系統預設錶面。需確保 `DotMatrix` 的邊界檢查。
