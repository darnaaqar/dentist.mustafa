from pathlib import Path

from PIL import Image, ImageOps


source_path = Path("assets/images/doctor_mustafa.png")
output_path = Path("assets/images/dr_mustafa_icon_source.png")

photo = Image.open(source_path).convert("RGB")
width, height = photo.size

# Trim the thin black capture border, then center-crop a square for the icon.
photo = photo.crop((0, round(height * 0.014), width, height))
icon = ImageOps.fit(
    photo,
    (1024, 1024),
    method=Image.Resampling.LANCZOS,
    centering=(0.5, 0.45),
)
icon.save(output_path, format="PNG", optimize=True)
print(f"Created {output_path}")
