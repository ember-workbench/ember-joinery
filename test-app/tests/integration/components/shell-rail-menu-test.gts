import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { click, render, triggerKeyEvent } from '@ember/test-helpers'
import { RailGroup } from '@ember-joinery/ember'
import { the } from '@ember-joinery/test-support'

module('Integration | components | shell rail menu', function (hooks) {
  setupRenderingTest(hooks)

  test('the arrow keys start at an end of the menu when no row has focus', async function () {
    await render(
      <template>
        <RailGroup @label="Post" as |group|>
          <group.Button @label="New post" />
          <group.Button @label="Preview" />
          <group.Menu @label="More" as |menu|>
            <menu.Item>Pin</menu.Item>
          </group.Menu>
        </RailGroup>
      </template>,
    )
    await click('[data-jn-rail-menu-trigger]')
    const menu = document.querySelector<HTMLElement>('[role="menu"]')!
    const focused = () => menu.ownerDocument.activeElement!.textContent!.trim()

    // A press between the rows puts focus on the menu.
    menu.focus()
    await triggerKeyEvent(menu, 'keydown', 'ArrowUp')
    await the(focused()).should.equal('Pin')
    await triggerKeyEvent(menu, 'keydown', 'ArrowUp')
    await the(focused()).should.equal('Preview')
    menu.focus()
    await triggerKeyEvent(menu, 'keydown', 'ArrowDown')
    await the(focused()).should.equal('New post')
    await triggerKeyEvent(menu, 'keydown', 'ArrowUp')
    await the(focused()).should.equal('Pin')
  })
})
