// Ascension for Windows: opens the app in its own window.
// It also opens by itself when Windows starts and when the laptop wakes from sleep or is unlocked.
// Closing the window keeps Ascension running in the system tray (by the clock) so it can do that;
// right-click the tray icon to change these choices or to quit completely.
const { app, BrowserWindow, shell, Tray, Menu, powerMonitor } = require('electron');
const path = require('path');
const fs = require('fs');

app.setAppUserModelId('com.ascension.app');

// Use the graphics card fully: some laptops block it by default, which makes the app feel slow.
app.commandLine.appendSwitch('ignore-gpu-blocklist');
app.commandLine.appendSwitch('enable-gpu-rasterization');
app.commandLine.appendSwitch('enable-zero-copy');
// On laptops with two graphics chips, use the faster one.
app.commandLine.appendSwitch('force_high_performance_gpu');

const ICON = path.join(__dirname, 'build', 'icon.png');
let win = null;
let tray = null;
let quitting = false;

/* ---- the person's choices, kept in a small file next to the app's other data ---- */
const PREFS_FILE = path.join(app.getPath('userData'), 'startup.json');
const DEFAULTS = { openAtLogin: true, openOnWake: true, keepInTray: true };
function readPrefs() {
  try { return Object.assign({}, DEFAULTS, JSON.parse(fs.readFileSync(PREFS_FILE, 'utf8'))); } catch (e) { return Object.assign({}, DEFAULTS); }
}
let prefs = readPrefs();
function savePrefs() {
  try { fs.mkdirSync(path.dirname(PREFS_FILE), { recursive: true }); fs.writeFileSync(PREFS_FILE, JSON.stringify(prefs, null, 2)); } catch (e) {}
}
/* tell Windows whether to start Ascension when you sign in (only for the installed app, not while testing) */
function applyLogin() {
  if (!app.isPackaged) return;
  try { app.setLoginItemSettings({ openAtLogin: !!prefs.openAtLogin, args: ['--startup'] }); } catch (e) {}
}

if (!app.requestSingleInstanceLock()) {
  app.quit();
} else {
  app.on('second-instance', () => showWindow());

  function createWindow() {
    win = new BrowserWindow({
      width: 1180,
      height: 800,
      minWidth: 380,
      minHeight: 600,
      backgroundColor: '#0B0F17',
      title: 'Ascension',
      icon: ICON,
      show: false,
      autoHideMenuBar: true,
      webPreferences: { contextIsolation: true, nodeIntegration: false, spellcheck: false, backgroundThrottling: false }
    });
    win.removeMenu();
    win.loadFile(path.join(__dirname, 'www', 'index.html'));
    win.once('ready-to-show', () => { win.show(); win.focus(); });
    win.webContents.setWindowOpenHandler(({ url }) => {
      if (/^https?:/i.test(url)) shell.openExternal(url);
      return { action: 'deny' };
    });
    // closing hides the window to the tray instead of quitting, so it can open again after sleep
    win.on('close', (e) => {
      if (!quitting && prefs.keepInTray) { e.preventDefault(); win.hide(); }
    });
    win.on('closed', () => { win = null; });
  }

  /* bring the window to the front, creating it again if needed */
  function showWindow() {
    if (!win) { createWindow(); return; }
    if (win.isMinimized()) win.restore();
    if (!win.isVisible()) win.show();
    win.focus();
    // a short stay on top makes sure it appears in front of other windows after waking
    win.setAlwaysOnTop(true);
    setTimeout(() => { if (win) win.setAlwaysOnTop(false); }, 1500);
  }

  function buildTray() {
    if (tray) tray.destroy();
    tray = new Tray(ICON);
    tray.setToolTip('Ascension');
    const toggle = (key) => () => { prefs[key] = !prefs[key]; savePrefs(); applyLogin(); buildTray(); };
    tray.setContextMenu(Menu.buildFromTemplate([
      { label: 'Open Ascension', click: showWindow },
      { type: 'separator' },
      { label: 'Open when Windows starts', type: 'checkbox', checked: !!prefs.openAtLogin, click: toggle('openAtLogin') },
      { label: 'Open when the laptop wakes up or is unlocked', type: 'checkbox', checked: !!prefs.openOnWake, click: toggle('openOnWake') },
      { label: 'Keep running in the tray when closed', type: 'checkbox', checked: !!prefs.keepInTray, click: toggle('keepInTray') },
      { type: 'separator' },
      { label: 'Quit Ascension', click: () => { quitting = true; app.quit(); } }
    ]));
    tray.on('click', showWindow);
  }

  app.whenReady().then(() => {
    applyLogin();
    createWindow();
    buildTray();
    // waking from sleep, or unlocking the screen, opens Ascension in front
    const onWake = () => { if (prefs.openOnWake) setTimeout(showWindow, 1200); };
    powerMonitor.on('resume', onWake);
    powerMonitor.on('unlock-screen', onWake);
  });

  app.on('before-quit', () => { quitting = true; });
  app.on('window-all-closed', () => { if (!prefs.keepInTray) app.quit(); });
}
