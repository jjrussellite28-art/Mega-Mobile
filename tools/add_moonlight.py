# Adds Moonlight's open-source Android streaming code (GPL-3.0, github.com/moonlight-stream/moonlight-android) to the generated Android project.
import os, re, shutil, sys
import xml.etree.ElementTree as ET

ML = sys.argv[1]            # moonlight-android checkout
APP = 'android/app'
MAIN = APP + '/src/main'
src = ML + '/app/src/main'

def merge_tree(s, d, skip_existing=True):
    for root, dirs, files in os.walk(s):
        rel = os.path.relpath(root, s)
        out = os.path.join(d, rel)
        os.makedirs(out, exist_ok=True)
        for f in files:
            t = os.path.join(out, f)
            if skip_existing and os.path.exists(t):
                continue
            shutil.copy2(os.path.join(root, f), t)

# code, native code, assets
merge_tree(src + '/java', MAIN + '/java')
shutil.copytree(src + '/jni', MAIN + '/jni', dirs_exist_ok=True, ignore=shutil.ignore_patterns('.git'))
for extra in ('assets', 'jniLibs'):
    if os.path.isdir(src + '/' + extra):
        merge_tree(src + '/' + extra, MAIN + '/' + extra)

# resources: values files are renamed so they never overwrite Flutter's; everything else keeps its name (Flutter's own wins on a clash)
for d in sorted(os.listdir(src + '/res')):
    sd = src + '/res/' + d
    if not os.path.isdir(sd):
        continue
    od = MAIN + '/res/' + d
    os.makedirs(od, exist_ok=True)
    for f in os.listdir(sd):
        if 'ic_launcher' in f and not d.startswith('values'):
            continue   # Mega Mobile keeps its own app icon, never Moonlight's
        t = od + '/' + (('ml_' + f) if d.startswith('values') else f)
        if d.startswith('mipmap') and os.path.exists(t):
            continue
        if os.path.exists(t) and not d.startswith('values'):
            continue
        if os.path.isdir(sd + '/' + f):
            shutil.copytree(sd + '/' + f, t, dirs_exist_ok=True)
        else:
            shutil.copy2(sd + '/' + f, t)

# manifest: bring over permissions, features and Moonlight's screens (never its launcher: Mega Mobile stays the app that opens)
A = 'http://schemas.android.com/apk/res/android'
ET.register_namespace('android', A)
ET.register_namespace('tools', 'http://schemas.android.com/tools')
mp = MAIN + '/AndroidManifest.xml'
mine = ET.parse(mp); mr = mine.getroot()
theirs = ET.parse(src + '/AndroidManifest.xml').getroot()
have = {(e.tag, e.get('{%s}name' % A)) for e in mr}
for e in theirs:
    if e.tag in ('uses-permission', 'uses-feature') and (e.tag, e.get('{%s}name' % A)) not in have:
        mr.insert(0, e)
app = mr.find('application')
def fq(n): return 'com.limelight' + n if n and n.startswith('.') else n
for e in theirs.find('application'):
    if e.tag in ('activity', 'service', 'provider', 'receiver'):
        nm = '{%s}name' % A
        e.set(nm, fq(e.get(nm)))
        for ifl in list(e.findall('intent-filter')):
            if any(c.get('{%s}name' % A) in ('android.intent.category.LAUNCHER', 'android.intent.category.MULTIWINDOW_LAUNCHER', 'android.intent.category.LEANBACK_LAUNCHER', 'tv.ouya.intent.category.APP') for c in ifl.iter('category')):
                e.remove(ifl)
        app.append(e)
    elif e.tag == 'meta-data' and 'samsung' in (e.get('{%s}name' % A) or '').lower():
        app.append(e)
# Flutter's own screen needs its full name, because the app's code package is now com.limelight (see below)
for e in app.iter('activity'):
    n = e.get('{%s}name' % A)
    if n == '.MainActivity':
        e.set('{%s}name' % A, 'com.megahubplus.mega_hub_app.MainActivity')
ip = ET.SubElement(mr, 'uses-permission'); ip.set('{%s}name' % A, 'android.permission.REQUEST_INSTALL_PACKAGES')
fp = ET.SubElement(app, 'provider'); fp.set('{%s}name' % A, 'androidx.core.content.FileProvider'); fp.set('{%s}authorities' % A, '${applicationId}.fileprovider'); fp.set('{%s}exported' % A, 'false'); fp.set('{%s}grantUriPermissions' % A, 'true')
md = ET.SubElement(fp, 'meta-data'); md.set('{%s}name' % A, 'android.support.FILE_PROVIDER_PATHS'); md.set('{%s}resource' % A, '@xml/mega_update_paths')
os.makedirs(MAIN + '/res/xml', exist_ok=True)
open(MAIN + '/res/xml/mega_update_paths.xml', 'w').write('<?xml version="1.0" encoding="utf-8"?>\n<paths><cache-path name="update" path="update/"/></paths>\n')
mine.write(mp, encoding='utf-8', xml_declaration=True)

# the screen that opens Moonlight's PC list from Mega Mobile's Play on PC button
kt = None
for root, _, files in os.walk(MAIN + '/kotlin'):
    for f in files:
        if f == 'MainActivity.kt': kt = os.path.join(root, f)
open(kt, 'w').write('''package com.megahubplus.mega_hub_app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mega/stream").setMethodCallHandler { call, result ->
            if (call.method == "open") {
                startActivity(Intent().setClassName(this, "com.limelight.PcView"))
                result.success(true)
            } else if (call.method == "install") {
                val url = call.argument<String>("url")!!
                Thread {
                    try {
                        val f = java.io.File(cacheDir, "update/MegaMobile.apk")
                        f.parentFile!!.mkdirs()
                        java.net.URL(url).openStream().use { i -> f.outputStream().use { o -> i.copyTo(o) } }
                        val uri = androidx.core.content.FileProvider.getUriForFile(this, "$packageName.fileprovider", f)
                        runOnUiThread {
                            startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, "application/vnd.android.package-archive").addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK))
                            result.success(true)
                        }
                    } catch (e: Exception) { runOnUiThread { result.error("fail", e.message, null) } }
                }.start()
            } else result.notImplemented()
        }
    }
}
''')

# gradle: Moonlight's code expects its classes (R, BuildConfig) in the com.limelight package, so the app's code namespace becomes that;
# the app id (what Android calls the app) stays com.megahubplus.mega_hub_app.
gp = APP + '/build.gradle.kts'
if not os.path.exists(gp):
    gp = APP + '/build.gradle'
g = open(gp).read()
g = re.sub(r'compileSdk(Version)?\s*=\s*[^\n]+', 'compileSdk = 37', g)
g = re.sub(r'namespace\s*=\s*"[^"]*"', 'namespace = "com.limelight"', g)
g += '''

android {
    ndkVersion = "29.0.14206865"
    buildFeatures { buildConfig = true }
    defaultConfig {
        buildConfigField("boolean", "ROOT_BUILD", "false")
        ndk { abiFilters += listOf("arm64-v8a", "armeabi-v7a") }
        externalNativeBuild { ndkBuild { arguments("PRODUCT_FLAVOR=nonRoot") } }
    }
    externalNativeBuild { ndkBuild { path = file("src/main/jni/Android.mk") } }
    compileOptions { isCoreLibraryDesugaringEnabled = true }
    packaging { resources { pickFirsts += listOf("META-INF/LICENSE.md", "META-INF/LICENSE", "META-INF/NOTICE.md", "META-INF/NOTICE", "META-INF/versions/9/OSGI-INF/MANIFEST.MF", "META-INF/DEPENDENCIES") } }
}

dependencies {
    implementation("org.bouncycastle:bcprov-jdk18on:1.85.2")
    implementation("org.bouncycastle:bcpkix-jdk18on:1.85")
    implementation("org.jcodec:jcodec:0.2.5")
    implementation("com.squareup.okhttp3:okhttp:5.5.0")
    implementation("org.jmdns:jmdns:3.6.3")
    implementation("com.github.cgutman:ShieldControllerExtensions:1.0.1")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
'''
open(gp, 'w').write(g)
print('Moonlight added')

# one of Moonlight's libraries is hosted on JitPack
for rp in ('android/build.gradle.kts', 'android/build.gradle'):
    if os.path.exists(rp):
        open(rp, 'a').write('\nallprojects {\n    repositories {\n        maven { url = uri("https://jitpack.io") }\n    }\n}\n' if rp.endswith('.kts') else '\nallprojects {\n    repositories {\n        maven { url "https://jitpack.io" }\n    }\n}\n')
