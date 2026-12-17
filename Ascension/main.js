// Ascension for Windows: opens the app in its own window.
const { app, BrowserWindow, shell } = require('electron');
const path = require('path');

app.setAppUserModelId('com.ascension.app');

// Use the graphics card fully: some laptops block it by default, which makes the app feel slow.
app.commandLine.appendSwitch('ignore-gpu-blocklist');
app.commandLine.appendSwitch('enable-gpu-rasterization');
app.commandLine.appendSwitch('enable-zero-copy');
// On laptops with two graphics chips, use the faster one.
app.commandLine.appendSwitch('force_high_performance_gpu');

let win = null;

if (!app.requestSingleInstanceLock()) {
  app.quit();
} else {
  app.on('second-instance', () => {
    if (win) {
      if (win.isMinimized()) win.restore();
      win.focus();
    }
  });

  function createWindow() {
    win = new BrowserWindow({
      width: 1180,
      height: 800,
      minWidth: 380,
      minHeight: 600,
      backgroundColor: '#0B0F17',
      title: 'Ascension',
      icon: path.join(__dirname, 'build', 'icon.png'),
      autoHideMenuBar: true,
      webPreferences: { contextIsolation: true, nodeIntegration: false, spellcheck: false, backgroundThrottling: false }
    });
    win.removeMenu();
    win.loadFile(path.join(__dirname, 'www', 'index.html'));
    win.webContents.setWindowOpenHandler(({ url }) => {
      if (/^https?:/i.test(url)) shell.openExternal(url);
      return { action: 'deny' };
    });
    win.on('closed', () => { win = null; });
  }

  app.whenReady().then(createWindow);
  app.on('window-all-closed', () => app.quit());
}
