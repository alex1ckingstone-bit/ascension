// Adds Ascension's phone features to the Android project that "npx cap add android" creates:
// the home screen widget, the pinned progress notification and the open-the-app reminders.
// Run from the Ascension folder:  node native/android/apply.js
// To take them out again (used by the build if the phone features fail to build):  node native/android/apply.js --undo
const fs = require('fs');
const path = require('path');

const root = process.cwd();
const src = path.join(__dirname);
const main = path.join(root, 'android', 'app', 'src', 'main');
const javaDir = path.join(main, 'java', 'com', 'ascension', 'app');
const resDir = path.join(main, 'res');
const manifest = path.join(main, 'AndroidManifest.xml');
const backup = path.join(root, 'android', '.asc-backup');

function copyDir(from, to, list) {
  fs.mkdirSync(to, { recursive: true });
  for (const name of fs.readdirSync(from)) {
    const a = path.join(from, name), b = path.join(to, name);
    if (fs.statSync(a).isDirectory()) copyDir(a, b, list);
    else { fs.copyFileSync(a, b); list.push(b); }
  }
}

if (process.argv.includes('--undo')) {
  if (!fs.existsSync(backup)) { console.log('Nothing to undo.'); process.exit(0); }
  const info = JSON.parse(fs.readFileSync(path.join(backup, 'info.json'), 'utf8'));
  for (const f of info.added) { try { fs.unlinkSync(f); } catch (e) {} }
  fs.copyFileSync(path.join(backup, 'AndroidManifest.xml'), manifest);
  fs.copyFileSync(path.join(backup, 'MainActivity.java'), path.join(javaDir, 'MainActivity.java'));
  console.log('Phone features removed; building the plain app instead.');
  process.exit(0);
}

if (!fs.existsSync(manifest)) { console.error('No Android project found. Run "npx cap add android" first.'); process.exit(1); }
if (!fs.existsSync(path.join(javaDir, 'MainActivity.java'))) { console.error('MainActivity.java not found in ' + javaDir); process.exit(1); }

// keep the originals so the build can fall back to the plain app
fs.mkdirSync(backup, { recursive: true });
fs.copyFileSync(manifest, path.join(backup, 'AndroidManifest.xml'));
fs.copyFileSync(path.join(javaDir, 'MainActivity.java'), path.join(backup, 'MainActivity.java'));

const added = [];
// Java code (MainActivity is replaced, so it is not listed as added)
for (const name of fs.readdirSync(path.join(src, 'java'))) {
  const to = path.join(javaDir, name);
  fs.copyFileSync(path.join(src, 'java', name), to);
  if (name !== 'MainActivity.java') added.push(to);
}
// layouts, pictures and the widget settings
copyDir(path.join(src, 'res'), resDir, added);

// the manifest: permission to run after a restart, the widget and the restart receiver
let xml = fs.readFileSync(manifest, 'utf8');
if (!xml.includes('android.permission.RECEIVE_BOOT_COMPLETED')) {
  xml = xml.replace('</manifest>', '    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />\n</manifest>');
}
if (!xml.includes('com.ascension.app.AscWidget')) {
  const parts = `
        <receiver android:name="com.ascension.app.AscWidget" android:exported="true" android:label="Ascension">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/asc_widget_info" />
        </receiver>
        <receiver android:name="com.ascension.app.AscBootReceiver" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED" />
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED" />
            </intent-filter>
        </receiver>
    </application>`;
  if (!xml.includes('</application>')) { console.error('Could not find </application> in the manifest.'); process.exit(1); }
  xml = xml.replace('</application>', parts);
}
fs.writeFileSync(manifest, xml);
fs.writeFileSync(path.join(backup, 'info.json'), JSON.stringify({ added }, null, 2));
console.log('Added the Ascension widget and phone notifications (' + added.length + ' files).');
