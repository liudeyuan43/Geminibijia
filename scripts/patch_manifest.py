from pathlib import Path

manifest = Path("apps/flutter_app/android/app/src/main/AndroidManifest.xml")
xml = manifest.read_text(encoding="utf-8")

perm = '    <uses-permission android:name="android.permission.INTERNET"/>\n'
if "android.permission.INTERNET" not in xml:
    xml = xml.replace("<application", perm + "    <application", 1)

scheme_entries = "\n".join([
    '        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent>',
    '        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="taobao"/></intent>',
    '        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="openapp.jdmobile"/></intent>',
    '        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="pinduoduo"/></intent>',
    '        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="snssdk1128"/></intent>',
    '        <intent><action android:name="android.intent.action.VIEW"/><data android:scheme="vipshop"/></intent>',
])

if "<queries>" not in xml:
    xml = xml.replace("</manifest>", f"    <queries>\n{scheme_entries}\n    </queries>\n</manifest>", 1)
elif 'android:scheme="taobao"' not in xml:
    xml = xml.replace("</queries>", f"{scheme_entries}\n    </queries>", 1)

manifest.write_text(xml, encoding="utf-8")
print("Patched AndroidManifest.xml successfully.")
