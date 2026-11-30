from pathlib import Path
import base64
import os
import re

encoded = os.environ.get("ANDROID_KEYSTORE_BASE64", "").strip()
if not encoded:
    raise SystemExit(
        "Missing ANDROID_KEYSTORE_BASE64 GitHub Actions secret. "
        "Add the four Android signing secrets described in the repository setup instructions."
    )

store_password = os.environ.get("ANDROID_KEYSTORE_PASSWORD", "")
key_password = os.environ.get("ANDROID_KEY_PASSWORD", "")
key_alias = os.environ.get("ANDROID_KEY_ALIAS", "")
if not all((store_password, key_password, key_alias)):
    raise SystemExit("Android signing secrets are incomplete.")

keystore = Path("android/app/api-academy-release.jks")
keystore.write_bytes(base64.b64decode(encoded))
Path("android/key.properties").write_text(
    f"storePassword={store_password}\n"
    f"keyPassword={key_password}\n"
    f"keyAlias={key_alias}\n"
    f"storeFile=app/api-academy-release.jks\n",
    encoding="utf-8",
)

gradle = Path("android/app/build.gradle.kts")
source = gradle.read_text(encoding="utf-8")
if "signingConfigs" in source and 'create("release")' in source:
    raise SystemExit("Release signing configuration already exists; refusing to patch twice.")

imports = "import java.util.Properties\nimport java.io.FileInputStream\n"
if "import java.util.Properties" not in source:
    source = imports + source

plugin_end = source.find("\n}", source.find("plugins {"))
if plugin_end < 0:
    raise SystemExit("Could not locate the end of the Android Gradle plugins block.")
load_props = """
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
"""
source = source[:plugin_end + 2] + load_props + source[plugin_end + 2:]

android_start = source.find("android {")
build_types = source.find("    buildTypes {", android_start)
if android_start < 0 or build_types < 0:
    raise SystemExit("Could not locate android/buildTypes blocks in generated Gradle file.")

signing = """    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

"""
source = source[:build_types] + signing + source[build_types:]
source, replacements = re.subn(
    r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
    'signingConfig = signingConfigs.getByName("release")',
    source,
    count=1,
)
if replacements != 1:
    raise SystemExit("Could not replace the generated release debug-signing setting.")
gradle.write_text(source, encoding="utf-8")
print("Configured stable release signing. The keystore stays out of the repository.")
