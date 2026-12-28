import os
import json
from PIL import Image, ImageDraw

os.makedirs("CoupleSchedule/Assets.xcassets/AppIcon.appiconset", exist_ok=True)

with open("CoupleSchedule/Assets.xcassets/Contents.json", "w") as f:
    json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)

size = 1024
img = Image.new("RGBA", (size, size), "#FFF0F5")
draw = ImageDraw.Draw(img)

# Белая страница календаря
draw.rounded_rectangle([200, 180, 824, 844], radius=80, fill="#FFFFFF")

# Розовая шапка
draw.rounded_rectangle([200, 180, 824, 340], radius=80, fill="#FF4081")
draw.rectangle([200, 260, 824, 340], fill="#FF4081")

# Синие крепления
draw.rounded_rectangle([330, 120, 390, 260], radius=30, fill="#64B5F6")
draw.rounded_rectangle([634, 120, 694, 260], radius=30, fill="#64B5F6")

# Сердечко
heart_color = "#FF4081"
draw.ellipse([330, 520, 530, 720], fill=heart_color)
draw.ellipse([494, 520, 694, 720], fill=heart_color)
draw.polygon([(330, 660), (694, 660), (512, 820)], fill=heart_color)

icon_path = "CoupleSchedule/Assets.xcassets/AppIcon.appiconset/icon_1024.png"
img.save(icon_path)

contents = {
    "images": [
        {
            "filename": "icon_1024.png",
            "idiom": "universal",
            "platform": "ios",
            "size": "1024x1024"
        }
    ],
    "info": {"author": "xcode", "version": 1}
}
with open("CoupleSchedule/Assets.xcassets/AppIcon.appiconset/Contents.json", "w") as f:
    json.dump(contents, f, indent=2)
