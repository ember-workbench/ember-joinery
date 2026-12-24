// The shells the test app shows (the live demo's switcher and the stories) are copies of the
// guide's, written by scripts/copy-shells.mjs. These hold the script to the guide.
//
//   node --test scripts/copy-shells.test.mjs

import { test } from 'node:test'
import assert from 'node:assert/strict'
import { existsSync, mkdirSync, mkdtempSync, readFileSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import {
  SHELL_FAMILIES,
  copyShells,
  familyOf,
  shellNames,
  storyOf,
  titleOf,
} from './copy-shells.mjs'

/** A repository with two shells, a guide page that isn't one, and a block. */
function fixture() {
  const repo = mkdtempSync(join(tmpdir(), 'joinery-shells-'))
  const write = (path, text) => {
    mkdirSync(join(repo, path, '..'), { recursive: true })
    writeFileSync(join(repo, path), text)
  }
  write('docs-app/app/templates/shells/index.md', '# Shells')
  write('docs-app/app/templates/shells/pwa.md', '# PWA')
  write('docs-app/app/templates/shells/web-sidebar.md', '# Web Sidebar')
  write('docs-app/app/templates/shells/ios-tabs.md', '# iOS Tabs')
  write('docs-app/app/examples/web-sidebar.gts', 'import "./web-sidebar/data.ts"\n')
  write('docs-app/app/examples/web-sidebar/data.ts', 'export default []\n')
  write('docs-app/app/examples/ios-tabs.gts', '<template>Tabs</template>\n')
  write('docs-app/app/examples/dashboard-01.gts', '<template>A block</template>\n')
  return repo
}

test('shellNames lists the Shells pages that are shells, A–Z', () => {
  assert.deepEqual(shellNames(fixture()), ['ios-tabs', 'web-sidebar'])
})

test('a shell has a family and a title from its name', () => {
  assert.equal(familyOf('macos-three-pane'), 'macos')
  assert.equal(titleOf('macos-three-pane'), 'Three Pane')
  assert.equal(titleOf('web-sidebar'), 'Sidebar')
})

test('every shell of the guide is in a family the stories name', () => {
  for (const name of shellNames()) {
    assert.ok(familyOf(name) in SHELL_FAMILIES, `${name}: no family "${familyOf(name)}"`)
  }
})

test('copyShells copies each shell byte for byte, with its folder, and writes its story', () => {
  const repo = fixture()
  assert.deepEqual(copyShells({ repo }), ['ios-tabs', 'web-sidebar'])
  const read = path => readFileSync(join(repo, path), 'utf8')
  for (const file of ['web-sidebar.gts', 'web-sidebar/data.ts', 'ios-tabs.gts']) {
    assert.equal(read(`test-app/app/shells/${file}`), read(`docs-app/app/examples/${file}`), file)
  }
  assert.equal(existsSync(join(repo, 'test-app/app/shells/dashboard-01.gts')), false, 'no blocks')
  assert.equal(read('test-app/app/stories/shells/ios-tabs.story.gts'), storyOf('ios-tabs'))
})

test('copyShells clears what was there, so a shell the guide drops goes', () => {
  const repo = fixture()
  mkdirSync(join(repo, 'test-app/app/shells'), { recursive: true })
  writeFileSync(join(repo, 'test-app/app/shells/gone.gts'), 'old')
  copyShells({ repo })
  assert.equal(existsSync(join(repo, 'test-app/app/shells/gone.gts')), false)
})

test('copyShells fails for a shell page with no example', () => {
  const repo = fixture()
  writeFileSync(join(repo, 'docs-app/app/templates/shells/web-mail.md'), '# Web Mail')
  assert.throws(() => copyShells({ repo }), /web-mail\.gts is missing/)
})

test('a story shows the shell in the demo root, named by its family', () => {
  const story = storyOf('macos-three-pane')
  assert.match(story, /name: 'Shells\/macOS\/Three Pane'/)
  assert.match(story, /import Shell from '\.\.\/\.\.\/shells\/macos-three-pane\.gts'/)
  assert.match(story, /<div data-jn-demo data-jn-material=/)
})
