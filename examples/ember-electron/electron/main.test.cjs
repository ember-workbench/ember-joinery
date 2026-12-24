'use strict'

// Loads main.cjs with a stub in place of `electron`, which is not installed: the scripts get
// it with `pnpm dlx`. The stub records what main.cjs gives to Electron.
const assert = require('node:assert/strict')
const Module = require('node:module')
const path = require('node:path')
const { test } = require('node:test')

const windows = []
const handlers = {}
const fetched = []

class BrowserWindow {
  static getAllWindows = () => windows
  webContents = {
    on: (name, listener) => (handlers[name] = listener),
    setWindowOpenHandler: handler => (handlers.open = handler),
  }
  constructor(options) {
    this.options = options
    windows.push(this)
  }
  loadURL(url) {
    this.url = url
  }
}

const electron = {
  app: { whenReady: () => Promise.resolve(), on() {}, quit() {} },
  BrowserWindow,
  net: { fetch: url => fetched.push(url) },
  protocol: {
    registerSchemesAsPrivileged: schemes => (handlers.schemes = schemes),
    handle: (scheme, handler) => (handlers[scheme] = handler),
  },
}

const load = Module._load
Module._load = (request, ...rest) => (request === 'electron' ? electron : load(request, ...rest))
const main = require('./main.cjs')
Module._load = load

test('the window keeps the page away from Node.js and Electron', () => {
  assert.equal(windows.length, 1)
  const { webPreferences } = windows[0].options
  assert.equal(webPreferences.contextIsolation, true)
  assert.equal(webPreferences.sandbox, true)
  assert.equal(webPreferences.nodeIntegration, false)
  assert.equal(webPreferences.enableRemoteModule, undefined)
  assert.equal(path.basename(webPreferences.preload), 'preload.cjs')
})

test('a macOS window has no title bar, inset controls and sidebar vibrancy', () => {
  const options = main.windowOptions('darwin')
  assert.equal(options.titleBarStyle, 'hiddenInset')
  assert.deepEqual(options.trafficLightPosition, { x: 14, y: 12 })
  assert.equal(options.vibrancy, 'sidebar')
  assert.equal(options.visualEffectState, 'followWindow')
  assert.equal(options.backgroundColor, '#00000000')
})

test('a Windows window has Mica and an overlay for its controls', () => {
  const options = main.windowOptions('win32')
  assert.equal(options.titleBarStyle, 'hidden')
  assert.equal(options.backgroundMaterial, 'mica')
  assert.ok(options.titleBarOverlay)
  assert.equal(options.vibrancy, undefined)
})

test('the window loads the app from its own protocol', () => {
  assert.equal(windows[0].url, 'app://joinery/')
  assert.equal(handlers.schemes[0].scheme, 'app')
  assert.equal(handlers.app, main.serveDist)
})

test('the protocol serves only files in dist, and index.html for a route', () => {
  const dist = path.join(__dirname, '..', 'dist')
  const served = url => {
    fetched.length = 0
    const response = main.serveDist({ url })
    return fetched[0] ?? response.status
  }
  const file = name => require('node:url').pathToFileURL(path.join(dist, name)).toString()

  assert.equal(served('app://joinery/'), file('index.html'))
  assert.equal(served('app://joinery/notes/2'), file('index.html'))
  assert.equal(served('app://joinery/assets/app.js'), file('assets/app.js'))
  assert.equal(served('app://joinery/%2e%2e%2f%2e%2e%2fsecret.txt'), 404)
  assert.equal(served('app://other/index.html'), 404)
})

test('the window denies other origins and new windows', () => {
  const navigate = url => {
    let prevented = false
    handlers['will-navigate']({ preventDefault: () => (prevented = true) }, url)
    return prevented
  }
  assert.equal(navigate('app://joinery/notes'), false)
  assert.equal(navigate('https://example.com/'), true)
  assert.equal(navigate('app://joinery.example.com/'), true)
  assert.deepEqual(handlers.open({ url: 'https://example.com/' }), { action: 'deny' })
})
