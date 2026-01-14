def generate_fnt():
    # Dimensions derived from user input and file verification:
    # uppercase_font_letter.png: 840x28
    # lowercase_font_letter.png: 526x28

    height = 28

    uppercase_file = "uppercase_font_letter.png"
    lowercase_file = "lowercase_font_letter.png"
    output_filename = "Orbitron_az.fnt"
    output_path = f"resources/fonts/{output_filename}"

    # Char sets
    # Uppercase file sequence: A-Z, 0-9, /, :
    chars_page0 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/:"

    # Lowercase file sequence: a-z
    chars_page1 = "abcdefghijklmnopqrstuvwxyz"

    with open(output_path, "w") as f:
        # Header
        f.write(
            f'info face="Orbitron_az" size={height} bold=0 italic=0 charset="" unicode=0 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=0,0\n'
        )
        f.write(
            f"common lineHeight={height} base={int(height * 0.8)} scaleW=840 scaleH={height} pages=2 packed=0\n"
        )

        # Pages
        f.write(f'page id=0 file="{uppercase_file}"\n')
        f.write(f'page id=1 file="{lowercase_file}"\n')

        # Count total chars
        total_chars = len(chars_page0) + len(chars_page1)
        f.write(f"chars count={total_chars}\n")

        # --- Page 0: Uppercase + Digits + Special ---
        current_x = 0
        for char in chars_page0:
            char_id = ord(char)
            # W is 26, others 22
            width = 26 if char == "W" else 22
            # xadvance usually width + 1 spacing
            xadvance = width + 1

            f.write(
                f"char id={char_id} x={current_x} y=0 width={width} height={height} xoffset=0 yoffset=0 xadvance={xadvance} page=0 chnl=15\n"
            )

            current_x += width

        # --- Page 1: Lowercase ---
        current_x = 0
        for char in chars_page1:
            char_id = ord(char)
            # w and m are 26, others 20
            width = 26 if char in ["w", "m"] else 20
            xadvance = width + 1

            f.write(
                f"char id={char_id} x={current_x} y=0 width={width} height={height} xoffset=0 yoffset=0 xadvance={xadvance} page=1 chnl=15\n"
            )

            current_x += width

    print(f"Generated {output_path}")


if __name__ == "__main__":
    generate_fnt()
