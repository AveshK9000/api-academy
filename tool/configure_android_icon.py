from pathlib import Path

root = Path("android/app/src/main/res")
drawable = root / "drawable"
adaptive = root / "mipmap-anydpi-v26"
legacy = root / "mipmap-anydpi"
drawable.mkdir(parents=True, exist_ok=True)
adaptive.mkdir(parents=True, exist_ok=True)
legacy.mkdir(parents=True, exist_ok=True)

# Original API Academy artwork: dark plum tile, violet connected nodes,
# and a clean code-bracket motif. All paths are original vector artwork.
foreground = """<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
    <path android:fillColor="#171329" android:pathData="M0,0h108v108h-108z"/>
    <path android:fillColor="#2A2146" android:pathData="M54,8a46,46 0,1 0,0 92a46,46 0,1 0,0 -92"/>
    <path android:fillColor="#A98BFF" android:pathData="M38,34L20,54L38,74L44,68L31,54L44,40z"/>
    <path android:fillColor="#A98BFF" android:pathData="M70,34L64,40L77,54L64,68L70,74L88,54z"/>
    <path android:fillColor="#F4F0FF" android:pathData="M60,29L47,79L55,79L68,29z"/>
    <path android:fillColor="#70E1D1" android:pathData="M54,12a5,5 0,1 0,0 10a5,5 0,1 0,0 -10"/>
    <path android:fillColor="#70E1D1" android:pathData="M54,86a5,5 0,1 0,0 10a5,5 0,1 0,0 -10"/>
</vector>
"""
(drawable / "ic_launcher_foreground.xml").write_text(foreground, encoding="utf-8")

legacy_icon = foreground.replace('android:width="108dp" android:height="108dp"', 'android:width="48dp" android:height="48dp"')
(legacy / "ic_launcher.xml").write_text(legacy_icon, encoding="utf-8")

adaptive_icon = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
"""
(adaptive / "ic_launcher.xml").write_text(adaptive_icon, encoding="utf-8")

colors = root / "values"
colors.mkdir(parents=True, exist_ok=True)
color_file = colors / "ic_launcher_background.xml"
color_file.write_text("""<?xml version="1.0" encoding="utf-8"?>
<resources><color name="ic_launcher_background">#171329</color></resources>
""", encoding="utf-8")
print("Generated original API Academy Android launcher icon.")
