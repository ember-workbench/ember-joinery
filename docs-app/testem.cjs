'use strict'

const { existsSync } = require('node:fs')

// CI runs the suite in the runner's preinstalled Chrome. Elsewhere, the Playwright Chromium at
// /opt/pw-browsers/chromium (cloud dev containers often have one) is used when it is there, and
// CHROME_BIN names any other Chrome or Chromium.
const LOCAL_CHROMIUM = '/opt/pw-browsers/chromium'
const chrome =
  process.env.CHROME_BIN || (!process.env.CI && existsSync(LOCAL_CHROMIUM) ? LOCAL_CHROMIUM : null)

// Chrome's sandbox can't start inside a container, or as root.
const noSandbox = process.env.CI || process.getuid?.() === 0

// CI runs the suite in parts, each on its own runner: GUIDE_TEST_PART=2-3 is the second of three. The
// work of these tests is for the CPU, so more pages on one runner would not end sooner.
const part = process.env.GUIDE_TEST_PART
if (part && !/^[1-9]\d*-[1-9]\d*$/.test(part)) {
  throw new Error(`GUIDE_TEST_PART needs a part such as 2-3, not ${part}`)
}

if (typeof module !== 'undefined') {
  module.exports = {
    test_page: `tests/index.html?hidepassed${part ? `&part=${part}` : ''}`,
    cwd: 'dist',
    disable_watching: true,
    launch_in_ci: ['Chrome'],
    launch_in_dev: ['Chrome'],
    browser_start_timeout: 120,
    // The IncrementalEach page's audits of its 20,000 rows run as tasks of 5-7s each on a slow
    // or shared machine, one after another. Testem's defaults drop a browser that misses a 5s
    // heartbeat and fail the run if it isn't back within 10s, so a heartbeat landing in the
    // first of them failed the run though every test passed. This sets both to 30s.
    browser_disconnect_timeout: 30,
    ...(chrome && { browser_paths: { Chrome: chrome } }),
    browser_args: {
      Chrome: {
        ci: [
          noSandbox ? '--no-sandbox' : null,
          '--headless',
          '--disable-dev-shm-usage',
          '--disable-software-rasterizer',
          '--mute-audio',
          '--remote-debugging-port=0',
          '--window-size=1440,900',
        ].filter(Boolean),
      },
    },
  }
}
