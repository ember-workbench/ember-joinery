'use strict'

// The page gets one value from the host: the platform. It gets no Node.js and no Electron API.
const { contextBridge } = require('electron')

contextBridge.exposeInMainWorld('joineryHost', { platform: process.platform })
