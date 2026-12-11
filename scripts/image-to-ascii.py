from PIL import Image, ImageOps, ImageEnhance
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent
SOURCE = BASE / "assets/fish-source.jpg"
OUTPUT = BASE / "assets/fish-ascii.txt"

WIDTH = 68

# Karakter dari gelap ke terang
CHARS = "  ..,,::--==++**##%%@@"

# Baca gambar utuh, tanpa crop
image = Image.open(SOURCE).convert("RGB")

# Ambil tingkat kecerahan gambar
image = ImageOps.grayscale(image)

# Perbaiki kontras agar detail wajah lebih terlihat
image = ImageOps.autocontrast(image, cutoff=1)
image = ImageEnhance.Contrast(image).enhance(1.5)

# Sesuaikan rasio karakter terminal
height = round(image.height * WIDTH / image.width * 0.52)

image = image.resize(
    (WIDTH, height),
    Image.Resampling.LANCZOS
)

pixels = image.load()
result = []

for y in range(height):
    line = ""

    for x in range(WIDTH):
        brightness = pixels[x, y]

        if brightness < 22:
            line += " "
        else:
            index = round(
                brightness / 255 * (len(CHARS) - 1)
            )
            line += CHARS[index]

    result.append(line.rstrip())

OUTPUT.write_text("\n".join(result) + "\n")

print("ASCII berhasil dibuat!")
print("Ukuran:", WIDTH, "x", height)
print("Warna ANSI: tidak dimasukkan ke file")
print("Hasil:", OUTPUT)
