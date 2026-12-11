from PIL import Image
from pathlib import Path

src = Path.home() / "HXurn-Universal-Downloader/assets/fish-head.txt"
dst = src.parent / "fish-head-small.txt"

lines = src.read_text().splitlines()
width = max(len(line) for line in lines)
height = len(lines)

# Konversi setiap karakter asli menjadi intensitas
chars = " .:-=+*#%@"
levels = {c: i for i, c in enumerate(chars)}

img = Image.new("L", (width, height), 0)
pixels = img.load()

for y, line in enumerate(lines):
    for x, char in enumerate(line):
        value = levels.get(char, 0)
        pixels[x, y] = int(value * 255 / (len(chars) - 1))

# Ukuran target
new_width = 40
new_height = max(1, round(height * new_width / width * 2))

img = img.resize(
    (new_width, new_height),
    Image.Resampling.LANCZOS
)

palette = " .,:;irsXA253hMHGS#9B&@"
result = []

for y in range(new_height):
    row = ""
    for x in range(new_width):
        value = img.getpixel((x, y))
        index = round(value / 255 * (len(palette) - 1))
        row += palette[index]
    result.append(row.rstrip())

dst.write_text("\n".join(result) + "\n")

print("Berhasil membuat:", dst)
print("Ukuran:", new_width, "x", new_height)
