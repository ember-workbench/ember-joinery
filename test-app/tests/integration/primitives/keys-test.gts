import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { array } from '@ember/helper'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Key, KeyCombo, isMac } from '@ember-joinery/primitives/keys'
import { KeyComboHarness, KeyHarness, the } from '@ember-joinery/test-support'

/** Makes the page look like it runs on a Mac, or not, until the test ends. */
function emulatePlatform(hooks: { afterEach(callback: () => void): void }) {
  let restore: (() => void) | undefined
  hooks.afterEach(() => restore?.())
  return (mac: boolean) => {
    restore?.()
    const userAgent = mac
      ? 'Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0) AppleWebKit/537.36'
      : 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36'
    Object.defineProperty(navigator, 'userAgent', { value: userAgent, configurable: true })
    Object.defineProperty(navigator, 'userAgentData', {
      value: { platform: mac ? 'macOS' : 'Linux' },
      configurable: true,
    })
    restore = () => {
      // The own properties shadow the real ones on Navigator.prototype; removing them restores them.
      delete (navigator as unknown as Record<string, unknown>)['userAgent']
      delete (navigator as unknown as Record<string, unknown>)['userAgentData']
      restore = undefined
    }
  }
}

module('Integration | primitives | keys', function (hooks) {
  setupRenderingTest(hooks)
  const platform = emulatePlatform(hooks)

  test('Key renders a kbd', async function () {
    await render(
      <template>
        <p>Press <Key @name="escape" class="mine">Esc</Key> to close.</p>
      </template>,
    )
    const key = new KeyHarness('escape')
    await key.tagNameOf('element').should.equal('kbd')
    await key.classesOf('element').should.include('mine')
    await key.attributeOf('element', 'data-slot').should.equal('key')
    await key.read('label').should.equal('Esc')
    await a11yAudit()
  })

  test('KeyCombo renders each key, with separators between', async function () {
    platform(false)
    await render(
      <template>
        <KeyCombo @name="save" @keys="ctrl+s" />
        <KeyCombo @name="list" @keys={{array "Shift" "Alt" "N"}} @separator="then" />
      </template>,
    )
    const save = new KeyComboHarness('save')
    // a + string is split into keys
    await save.read('keys').should.eql(['ctrl', 's'])
    await save.read('separators').should.eql(['+'])
    await save.read('label').should.equal('ctrl + s')
    // each key is a Key
    await the(save.keyHarnesses.map(key => key.label)).should.eql(['ctrl', 's'])

    const list = new KeyComboHarness('list')
    // an array is used as given
    await list.read('keys').should.eql(['Shift', 'Alt', 'N'])
    // @separator replaces +
    await list.read('separators').should.eql(['then', 'then'])
    await a11yAudit()
  })

  test('in the string form, ++ is the plus key', async function () {
    platform(false)
    await render(
      <template>
        <KeyCombo @name="zoom" @keys="ctrl++" />
        <KeyCombo @name="plus" @keys="+" />
        <KeyCombo @name="between" @keys="shift + + + a" />
      </template>,
    )
    await new KeyComboHarness('zoom').read('keys').should.eql(['ctrl', '+'])
    await new KeyComboHarness('plus').read('keys').should.eql(['+'])
    await new KeyComboHarness('between').read('keys').should.eql(['shift', '+', 'a'])
    await a11yAudit()
  })

  test('KeyCombo shows @mac on a Mac, and @keys elsewhere', async function () {
    platform(true)
    await the(isMac()).should.be.true()
    await render(<template><KeyCombo @keys="ctrl+k" @mac="⌘+k" /></template>)
    await new KeyComboHarness().read('keys').should.eql(['⌘', 'k'])

    platform(false)
    await the(isMac()).should.be.false()
    await render(<template><KeyCombo @keys="ctrl+k" @mac="⌘+k" /></template>)
    await new KeyComboHarness().read('keys').should.eql(['ctrl', 'k'])

    platform(true)
    await render(<template><KeyCombo @keys="ctrl+k" /></template>)
    // without @mac, @keys everywhere
    await new KeyComboHarness().read('keys').should.eql(['ctrl', 'k'])
    await a11yAudit()
  })
})
