# 設計系統 — sudal_1

> Garmin Connect IQ 錶面的設計源文件。所有視覺與 UI 決策以此為準。
> 改視覺前先讀這份;偏離原則需明確理由。技術值與程式碼對齊(`core/source/Constants.mc`、`source/styles/dot_matrix/`)。

## 產品脈絡
- **這是什麼**:Garmin Connect IQ 錶面,signature 是自製 dot-matrix 點陣渲染引擎,把時間、資料欄、圖示畫成復古高對比的像素格。
- **目標使用者**:重視資訊密度、但要乾淨秩序的人(不是純極簡只看時間)。
- **通路**:Connect IQ Store(需在縮圖海中被一眼認出,需打磨與上架基本盤)。
- **目標裝置**:`fr970`(圓)、`venux1`(矩形,448×486)、`vivoactive6`(圓)。皆 AMOLED 高解析。

## 核心原則(Memorable Thing)

> **復古、但乾淨,而且不失資訊排版感。**

從這句話導出一條統領全系統的設計律:

> **點陣只用來「呈現數據」,不用來「裝飾」。**

這條同時餵養三個目標:點陣 = 復古;不濫用 + 大留白 = 乾淨;數據用點陣突出 = 資訊感。它也是與市場其他 dot-matrix 錶面(滿屏點陣裝飾、高飽和螢光色)的根本分野。任何「為了好看而加的點陣裝飾」都違反這條,應否決。

## 美學方向
- **方向**:Retro-Functional Dot-Matrix(機能點陣)。
- **質感來源**:retro 來自點陣 + Orbitron 科技感;clean 來自嚴格網格對齊、充足區塊留白、克制用色。
- **點形**:可切圓/方(`dotShape`,`Core.DotShape` CIRCLE=0 / SQUARE=1,預設 SQUARE)。方=硬派工程感,圓=柔和。預設方形,圓形作為使用者選項。
- **反模式**(永遠不做):滿屏點陣填充、高飽和螢光 LCD 色當主色、點陣用於純裝飾、為填滿畫面而加元素。

## 字型系統

採「**數據點陣 / 文字向量**」的分工語言 — 這是刻意的階層,不是並存的裂縫。

- **點陣 = 數據**(retro 主角):時間、四個資料欄數值。資源:`FontXL{Square,Circle}`、`FontLarge{Square,Circle}`、`FontSmall{Square,Circle}`,由 `resources/json/patterns.json` 經 `json2fnt.py` 生成。
- **Orbitron = 文字標籤**(clean 輔助層):月 / 日 / 星期 / 秒 / 進度條標籤。資源:`FontAZ`(`Orbitron_az.fnt`)。字重與大小**從屬於**點陣,不搶戲。
- **點陣尺寸階層**(`ThemeRenderer` 的 `[dotSize, spacing]`):
  - XL `[4,2]` — 13×13 點,時間,絕對主角。
  - Large `[7,2]` — 7×7 點。
  - Small `[2,1]` — 資料欄數值、次要資訊。
- **自律規則**:數字一律點陣,文字標籤一律 Orbitron。不混用。小尺寸不用點陣字母(可讀性差且變吵)。

## 色彩系統

關鍵手法:**分層用色** — 主體單色高對比,資料欄用 Morandi 點綴(善用既有的 per-field `iconColor`)。

- **背景**:純黑 `#000000`(`Background.mc`)。AMOLED 省電 + 對比拉滿。
- **主結構(單色高對比)**:時間、分隔線、進度條主弧。預設接近白的前景(`foregroundColor`,使用者可改)。最乾淨、對比最高、Store 縮圖最跳、戶外最可讀。
- **資料欄 Morandi 點綴**:四個資料欄圖示各給一個 Morandi 色,一眼分辨四類數據(資訊秩序)+ 注入柔氣質(`Core.Colors`):
  - Haze Blue `#6A8493`、Sage Green `#8FA691`、Dusty Rose `#BC8F8F`、Ochre `#D4C4A8`、Lavender `#B6A6CA`、Warm Grey `#A9A9A9`。
- **三階灰(結構/未點亮)**:`INACTIVE #303030`(未點亮的點 / 分隔線)、`TRACK #444444`(進度條軌道)、`LABEL #888888`(次要標籤)。
- **日夜模式**:夜間整體降亮,Morandi 點綴退成單一暗色以減光害(用既有 per-field `*_Night` 機制)。
- **取捨提醒**:Morandi 為低飽和,對比較弱。**主體保持高對比單色**正是為此;Morandi 僅作點綴。資料欄若改用 Morandi 當數值主色,須實測小縮圖與戶外可讀性,必要時加深。

## 排版

**以圓為基準,矩形加分。**

- 用「圓形安全可視區」當設計基準(fr970 / vivoactive6 兩台圓),確保四角資料欄在圓上不被切;矩形(venux1)的多餘邊角當 bonus 呼吸空間,不反過來先塞滿方形。
- **三條水平帶**(資訊秩序的骨架):
  1. 日期帶(上):月 / 日 / 星期 / 秒,Orbitron。
  2. 時間帶(中):XL 點陣「時:分」,置中,絕對主角。
  3. 進度帶(下):底部 240–300° 環形進度條 + Orbitron 標籤(`ProgressBarElement`)。
- **四角資料欄**:嚴格錨定在「時:分」的 H1 / H2 / M1 / M2 數字正上方(`Position` TOP_LEFT=0 / MID_LEFT=1 / TOP_RIGHT=2 / MID_RIGHT=3)。對齊網格是「資訊排版感」的來源。
- **留白原則**:區塊內點陣可密,**區塊之間留白要大**;用上下分隔線(`INACTIVE` 色)切出三帶。
- **置中**:`MainLayoutDrawable` 以 `dc.getWidth()/getHeight()` 動態置中,自適應三裝置。

## 點陣語言一致性(Iconography)
- 所有圖示與字符共用同一套點陣定義(`patterns.json` 的 digits / icons / letters)。
- 資料欄圖示(`0xE000 + iconId`)、數字、字母必須是**同一點陣語言**,維持視覺統一。
- 新增資料欄/圖示:先在 `patterns.json` 加 0/1 矩陣 → 跑 `json2fnt.py` 重生成字型(見 `CLAUDE.md`)。

## Always-on / 低功耗 / 燒屏
- **低功耗(always-on)隱藏秒數**:避免靜態秒數常駐(`TimeElement` 用 `BurnInManager.isLowPower()` → `SecondaryDisplay.NONE`)。
- **燒屏防護交給 OS**:不做手動像素位移(會與 OS 重複位移產生殘影);`BurnInManager` 僅持有低功耗旗標。
- **對比優先**:always-on 下柔色更難讀,主體維持高對比單色;Morandi 點綴在低功耗可進一步退色。

## 記憶體約束對設計的影響
錶面 RAM 極有限,設計複雜度直接受限:
- **字型數量是成本**:點陣字型依 `dotShape` 延遲載入,只常駐當前形狀的一套(`ThemeRenderer.loadFontsForShape`)。新增字型變體前先評估 RAM。
- **不在繪製路徑配置**:視覺若需每幀計算,先在 manager 預算好(見 `.agent/` 規則)。
- **設計傾向「少而精」**:克制的元素數量同時服務 clean 與記憶體。

## 裝置適配(兩圓一方)
- `fr970`(圓)、`vivoactive6`(圓):四角資料欄須在圓內安全區,勿被切。
- `venux1`(矩形 448×486):邊角空間較寬裕,作為呼吸空間,排版不因此變擁擠。
- 三台皆 AMOLED:黑底省電、高對比可讀的策略一致適用。

## 決策記錄
| 日期 | 決策 | 理由 |
|------|------|------|
| 2026-05-20 | 建立 watchface 設計系統 | 由 /design-consultation 產生。定錨「復古但乾淨 + 資訊排版」,導出「點陣只呈現數據不裝飾」統領律。 |
| 2026-05-20 | 字型分工:數據點陣 / 文字 Orbitron | 收掉點陣與向量字並存的一致性裂縫,讓 retro 與 clean 同時成立。 |
| 2026-05-20 | 色彩分層:主體單色高對比 + 資料欄 Morandi 點綴 | 兼顧 Store 縮圖識別度、戶外可讀性與 Morandi 柔氣質;善用既有 per-field iconColor。 |
| 2026-05-20 | 排版以圓為基準、矩形加分 | 三台中兩台為圓;確保圓錶四角資料欄不被切,矩形邊角作 bonus。 |
