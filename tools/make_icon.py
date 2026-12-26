from pathlib import Path

from PIL import Image, ImageDraw


root = Path(__file__).resolve().parents[1]
size = 256
image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
draw = ImageDraw.Draw(image)
draw.rounded_rectangle((8, 8, 248, 248), radius=48, fill="#0b1d31", outline="#4ba3ff", width=8)
draw.polygon([(53, 61), (146, 61), (185, 100), (185, 195), (53, 195)], fill="#eaf4ff")
draw.polygon([(146, 61), (146, 100), (185, 100)], fill="#b8d5ef")
draw.polygon([(68, 169), (99, 131), (123, 156), (140, 137), (171, 169)], fill="#2491dc")
draw.ellipse((77, 90, 105, 118), fill="#62c5ff")
draw.polygon([(113, 194), (201, 194), (201, 166), (240, 205), (201, 244), (201, 216), (113, 216)], fill="#2799e8", outline="#071321")
image.save(root / "app-icon.ico", sizes=[(16, 16), (32, 32), (48, 48), (256, 256)])
