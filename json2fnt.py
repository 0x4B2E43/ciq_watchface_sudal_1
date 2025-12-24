import json

from PIL import Image

# ================= 設定區 =================
OUTPUT_NAME = "custom_pixel_font"  # 輸出的檔名
FONT_HEIGHT_PADDING = 1  # 字體上下留白
CHAR_SPACING = 1  # 字元間距
# ========================================


def generate_font(json_data):
    # 1. 整理所有字元數據
    chars = {}

    # 處理數字 (patterns) -> ASCII 48('0') 到 57('9')
    if "patterns" in json_data:
        for idx, grid in enumerate(json_data["patterns"]):
            chars[str(idx)] = grid

    # 處理大寫字母 (letters)
    if "letters" in json_data:
        for char, grid in json_data["letters"].items():
            chars[char] = grid

    # 處理冒號 (colon)
    if "colon" in json_data:
        chars[":"] = json_data["colon"]

    # 處理百分比與符號
    # 你的 JSON 裡面有 "%", "^" 等等，直接讀入即可

    # 2. 計算圖片尺寸
    # 我們將所有字元排成一行 (這是最簡單的 Atlas 策略)
    total_width = 0
    max_height = 0

    char_meta = {}  # 存儲每個字的 x, y, w, h, xoff, yoff, xadv

    for char_key, grid in chars.items():
        h = len(grid)
        w = len(grid[0]) if h > 0 else 0

        # 記錄這個字的資訊
        char_meta[char_key] = {"width": w, "height": h, "x": total_width}

        total_width += w + CHAR_SPACING
        if h > max_height:
            max_height = h

    # 加上上下留白
    final_height = max_height + (FONT_HEIGHT_PADDING * 2)

    # 3. 建立圖片 (RGBA, 透明底)
    img = Image.new("RGBA", (total_width, final_height), (255, 255, 255, 0))
    pixels = img.load()

    # 4. 開始繪製
    current_x = 0
    fnt_output = []

    # FNT Header
    fnt_output.append(
        f'info face="{OUTPUT_NAME}" size={max_height} bold=0 italic=0 charset="" unicode=0 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1'
    )
    fnt_output.append(
        f"common lineHeight={final_height} base={max_height} scaleW={total_width} scaleH={final_height} pages=1 packed=0"
    )
    fnt_output.append(f'page id=0 file="{OUTPUT_NAME}.png"')
    fnt_output.append(f"chars count={len(chars)}")

    for char_key, grid in chars.items():
        meta = char_meta[char_key]
        char_w = meta["width"]
        char_h = meta["height"]
        start_x = meta["x"]

        # 繪製像素 (白色)
        # 你的資料 1=亮, 0=暗
        for r in range(char_h):
            for c in range(char_w):
                if grid[r][c] == 1:
                    # 在 Garmin 中通常字體是白色，透過 setColor 染色
                    # 這裡畫純白，Alpha 255
                    pixels[start_x + c, r + FONT_HEIGHT_PADDING] = (255, 255, 255, 255)

        # 產生 FNT 這一行的資料
        # ASCII ID
        char_id = ord(char_key)

        line = (
            f"char id={char_id} x={start_x} y={FONT_HEIGHT_PADDING} "
            f"width={char_w} height={char_h} xoffset=0 yoffset=0 "
            f"xadvance={char_w + 1} page=0 chnl=15"
        )
        fnt_output.append(line)

    # 5. 輸出檔案
    # 儲存 PNG
    img.save(f"{OUTPUT_NAME}.png")
    print(f"Generated image: {OUTPUT_NAME}.png ({total_width}x{final_height})")

    # 儲存 FNT
    with open(f"{OUTPUT_NAME}.fnt", "w", encoding="utf-8") as f:
        f.write("\n".join(fnt_output))
    print(f"Generated font info: {OUTPUT_NAME}.fnt")


# ================= 執行區 =================
# 將你的 JSON 貼在這裡或是從檔案讀取
# 為了示範，假設你的 json 檔案叫做 source_font.json

try:
    with open("resources/json/patterns.json", "r", encoding="utf-8") as f:
        data = json.load(f)

    print("Processing Large Font...")
    # 這裡你可以選擇要處理 letters 還是 lettersSmall
    # 如果要分開存成兩個字體檔，要改一下邏輯
    # 這裡示範產生標準大小 (patterns + letters + colon)

    generate_font(data)

except FileNotFoundError:
    print("錯誤: 請把你的 JSON 存成 source_font.json 放在同一個資料夾")
