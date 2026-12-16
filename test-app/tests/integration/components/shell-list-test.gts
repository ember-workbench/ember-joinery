import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { AppShell, RailButton, ShellList, ShellSplit } from '@ember-joinery/ember'
import {
  AppShellHarness,
  POSTURE_INPUTS as P,
  ShellListHarness,
  ShellSplitHarness,
  setupDevicePosture,
  the,
} from '@ember-joinery/test-support'
import { cssBox as box, near } from 'test-app/tests/helpers/harnesses/components/shell'

const LONG = 'Kaffeehaus-zum-goldenen-Löwen-am-Marktplatz-'.repeat(8)
const rows = Array.from({ length: 14 }, (_, index) => `Cafe ${index + 1}`)

/** Two groups of cafes. The first row has a name that is much wider than the page. */
const Cafes: TOC<{ Args: { name?: string; first?: string; second?: string } }> = <template>
  <ShellList @name={{if @name @name "cafes"}} as |list|>
    <list.Group @title={{if @first @first "To fix"}} @count={{3}} as |group|>
      <group.Row><a href="https://example.com/long"><group.Text
          >{{LONG}}</group.Text></a></group.Row>
      <group.Row><button type="button"><group.Text>Cafe Sol</group.Text></button></group.Row>
    </list.Group>
    <list.Group @title={{if @second @second "Berlin"}} as |group|>
      {{#each rows as |name|}}
        <group.Row><a href="https://example.com/cafe"><group.Text
            >{{name}}</group.Text></a></group.Row>
      {{/each}}
    </list.Group>
  </ShellList>
</template>

const Page: TOC<{ Args: { fullscreen?: boolean } }> = <template>
  <AppShell @name="app" @fullscreen={{@fullscreen}} as |shell|>
    <shell.Toolbar><RailButton @label="Menu" /></shell.Toolbar>
    <shell.Main><Cafes /></shell.Main>
  </AppShell>
</template>

module('Integration | components | shell list | closed in portrait', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('a long name does not make a group wider than the page: the text is cut', async function () {
    await render(<template><Page /></template>)
    const shell = new AppShellHarness('app')
    const list = new ShellListHarness('cafes')
    const page = box(shell.main)
    await the(near(page.width, 382)).should.be.true()
    await the(list.titles).should.eql(['To fix', 'Berlin'])
    for (const group of list.groups) {
      await the(box(group).width <= page.width).should.be.true()
    }
    // the page has no content beside it
    await the(shell.main.scrollWidth).should.equal(shell.main.clientWidth)
    // the long name is cut with an ellipsis
    await the(list.cutRows).should.eql([LONG])
    await list.styleOf(list.texts[0]!, 'text-overflow').should.equal('ellipsis')
    await a11yAudit()
  })

  test('a group has its title as its name, and its count', async function () {
    await render(<template><Page /></template>)
    const list = new ShellListHarness('cafes')
    await the(list.groups[0]!.getAttribute('aria-labelledby')).should.equal(list.headers[0]!.id)
    await the(list.headers[0]!.textContent.replace(/\s+/g, ' ').trim()).should.equal('To fix 3')
    await the(list.rowNames.slice(0, 3)).should.eql([LONG, 'Cafe Sol', 'Cafe 1'])
  })

  test('the header of a group sticks at the top edge of the page, and is not under the rail', async function () {
    await render(<template><Page /></template>)
    const shell = new AppShellHarness('app')
    const list = new ShellListHarness('cafes')
    const header = list.headers[1]!
    await list.styleOf(header, 'position').should.equal('sticky')
    shell.main.scrollTop = 250
    await the(shell.main.scrollTop).should.equal(250)
    const page = box(shell.main)
    await the(Math.round(box(header).top - page.top)).should.equal(0)
    await the(box(header).right <= page.right + 0.5).should.be.true()
    await the(Math.round(page.right - box(shell.element).left)).should.equal(382)
  })
})

module('Integration | components | shell list | a phone with no strip', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.phoneInstalled)

  test('the header keeps clear of the top safe area and of the floating menu button', async function () {
    await render(<template><Page @fullscreen={{true}} /></template>)
    const shell = new AppShellHarness('app')
    const list = new ShellListHarness('cafes')
    const header = list.headers[0]!
    const menu = box(shell.shellToolbar.setControls()[0]!)
    const title = box(header.firstElementChild!)
    // the title starts after the menu button
    await the(title.left >= menu.right).should.be.true()
    // 0.6rem and the safe area, which is 0 in a test
    await list.styleOf(header, 'padding-top').should.equal('9.6px')
    // 20 px to the edge, a button of 48 px, and 0.9rem
    await list.styleOf(header, 'padding-left').should.equal('82.4px')
    await a11yAudit()
  })
})

module('Integration | components | shell split | open in landscape', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.openLandscape)

  test('a list and a detail are side by side, and each side scrolls in its own box', async function () {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Toolbar><RailButton @label="Menu" /></shell.Toolbar>
          <shell.Main>
            <ShellSplit @name="cafes" as |split|>
              {{#if split.isSplit}}
                <split.List @label="Cafes"><Cafes /></split.List>
                <split.Detail @label="Cafe">
                  <Cafes @name="detail" @first="Open now" @second="Closed" />
                </split.Detail>
              {{else}}
                <p>One page</p>
              {{/if}}
            </ShellSplit>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const shell = new AppShellHarness('app')
    const split = new ShellSplitHarness('cafes')
    await the(split.isSplit).should.be.true()
    const [list, detail] = [box(split.list!), box(split.detail!)]
    const page = box(shell.main)
    // side by side, in the page
    await the(near(list.left, page.left)).should.be.true()
    await the(near(list.right, detail.left)).should.be.true()
    await the(near(detail.right, page.right)).should.be.true()
    await the(near(page.width, 867)).should.be.true()
    // each side is one screen tall and scrolls in its own box
    await the(near(list.height, 669) && near(detail.height, 669)).should.be.true()
    split.list!.scrollTop = 200
    await the(split.list!.scrollTop).should.equal(200)
    await the(split.detail!.scrollTop).should.equal(0)
    await the(shell.main.scrollTop).should.equal(0)
    // a header sticks in its column
    const header = new ShellListHarness('detail').headers[1]!
    split.detail!.scrollTop = 400
    await the(near(box(header).top, detail.top)).should.be.true()
    await the(box(header).left >= detail.left).should.be.true()
    // the header of the list keeps clear of the menu button, which floats on the page
    const first = new ShellListHarness('cafes').headers[0]!
    const menu = box(shell.shellToolbar.setControls()[0]!)
    await the(box(first.firstElementChild!).left >= menu.right).should.be.true()
    await a11yAudit()
  })
})

module('Integration | components | shell split | closed in portrait', function (hooks) {
  setupRenderingTest(hooks)
  setupDevicePosture(hooks, P.closedPortrait)

  test('with no room for two sides, it is not split', async function () {
    await render(
      <template>
        <AppShell @name="app" as |shell|>
          <shell.Main>
            <ShellSplit @name="cafes" as |split|>
              {{#if split.isSplit}}<split.List @label="Cafes" />{{else}}<p>One page</p>{{/if}}
            </ShellSplit>
          </shell.Main>
        </AppShell>
      </template>,
    )
    const split = new ShellSplitHarness('cafes')
    await the(split.isSplit).should.be.false()
    await the(split.list).should.be.null()
    await split.styleOf('element', 'display').should.equal('contents')
  })
})
