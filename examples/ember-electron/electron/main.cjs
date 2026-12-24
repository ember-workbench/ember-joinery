'use strict'

const path = require('node:path')
const { pathToFileURL } = require('node:url')
const { app, BrowserWindow, net, protocol } = require('electron')

const DIST = path.join(__dirname, '..', 'dist')
// The built app has absolute asset paths (`/assets/…`) and the router uses the History API.
// A `file://` page can do neither, so a custom protocol serves `dist/` from the root.
const APP_ORIGIN = 'app://joinery'
// `pnpm electron:dev` gives the URL of the Vite dev server. A packaged app ignores the argument,
// so nobody can point a release at another origin.
const devArg = process.argv.find(arg => arg.startsWith('--dev-url='))?.slice('--dev-url='.length)
const devUrl = app.isPackaged ? undefined : devArg
const origin = devUrl ? new URL(devUrl).origin : APP_ORIGIN

protocol.registerSchemesAsPrivileged([
  { scheme: 'app', privileges: { standard: true, secure: true, supportFetchAPI: true } },
])

function windowOptions(platform = process.platform) {
  return {
    width: 1200,
    height: 800,
    minWidth: 640,
    minHeight: 400,
    // The page must be clear where the window's material shows. Vibrancy and Mica do not
    // need `transparent: true`, and a transparent window has limits (Electron says it is not
    // resizable), so only the background colour is clear.
    transparent: false,
    backgroundColor: '#00000000',
    ...(platform === 'darwin' && {
      // No title bar. The window controls stay, inset, and the page's TitleBar keeps room
      // for them (`@controls="start"`).
      titleBarStyle: 'hiddenInset',
      trafficLightPosition: { x: 14, y: 12 },
      vibrancy: 'sidebar',
      visualEffectState: 'followWindow',
    }),
    ...(platform === 'win32' && {
      titleBarStyle: 'hidden',
      // The window controls are an overlay, as tall as the page's compact TitleBar.
      titleBarOverlay: { color: '#00000000', height: 38 },
      backgroundMaterial: 'mica',
    }),
    webPreferences: {
      preload: path.join(__dirname, 'preload.cjs'),
      contextIsolation: true,
      nodeIntegration: false,
      sandbox: true,
      webSecurity: true,
    },
  }
}

/** Serves `dist/`. A path with no file extension is a route of the app, thus `index.html`. */
function serveDist(request) {
  const url = new URL(request.url)
  const file = path.join(DIST, decodeURIComponent(url.pathname))
  const relative = path.relative(DIST, file)
  if (url.host !== 'joinery' || relative.startsWith('..') || path.isAbsolute(relative)) {
    return new Response('Not found', { status: 404 })
  }
  const target = path.extname(file) ? file : path.join(DIST, 'index.html')
  return net.fetch(pathToFileURL(target).toString())
}

const isAppUrl = url => url === origin || url.startsWith(`${origin}/`)

function createWindow() {
  const win = new BrowserWindow(windowOptions())
  // The window shows only the app: no other origin, and no new window.
  win.webContents.on('will-navigate', (event, url) => {
    if (!isAppUrl(url)) event.preventDefault()
  })
  win.webContents.setWindowOpenHandler(() => ({ action: 'deny' }))
  win.loadURL(devUrl ?? `${APP_ORIGIN}/`)
  return win
}

app.whenReady().then(() => {
  protocol.handle('app', serveDist)
  createWindow()
  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow()
  })
})

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit()
})

module.exports = { windowOptions, serveDist, isAppUrl }
