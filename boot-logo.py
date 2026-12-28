from PIL import Image, ImageDraw, ImageFont

# Kali background screen (800x600)
img = Image.new('RGB', (800, 600), color=(0, 0, 0))
draw = ImageDraw.Draw(img)

# Safed Apple-style icon draw karna
draw.ellipse((365, 210, 405, 260), fill=(255, 255, 255))
draw.ellipse((395, 210, 435, 260), fill=(255, 255, 255))
draw.ellipse((422, 222, 445, 248), fill=(0, 0, 0)) # Apple bite
draw.polygon([(400, 205), (412, 185), (418, 192)], fill=(255, 255, 255)) # Leaf

# Neeche "MacOS PC" likhna
try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 32)
except:
    font = ImageFont.load_default()

draw.text((315, 285), "MacOS PC", fill=(255, 255, 255), font=font)
img.save("splash.png")
