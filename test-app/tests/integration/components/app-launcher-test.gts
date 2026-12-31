import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { unlocalized } from 'test-app/tests/helpers/pseudo'
import { getRootElement, render } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { Calendar, Mail } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { AppLauncher, Badge, Button, Dialog, Icon } from '@ember-joinery/ember'
import {
  AppLauncherHarness,
  pseudoTranslator,
  setupTranslator,
  tab,
  the,
} from '@ember-joinery/test-support'
import { Apps } from 'test-app/tests/helpers/harnesses/components/app-launcher'

module('Integration | components | app-launcher', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders its groups, and each app in a list', async function () {
    await render(
      <template>
        <AppLauncher @name="apps" as |launcher|>
          <launcher.Group @title="Work" as |group|>
            <group.App as |app|>
              <app.Icon><Icon @icon={{Mail}} /></app.Icon>
              <app.Link href="#mail">Mail</app.Link>
              <app.Description>Read and write messages.</app.Description>
            </group.App>
            <group.App as |app|>
              <app.Icon><Icon @icon={{Calendar}} /></app.Icon>
              <app.Title>Calendar</app.Title>
              <app.Description>Plan the week.</app.Description>
              <Badge @variant="secondary">Coming soon</Badge>
            </group.App>
          </launcher.Group>
          <launcher.Group as |group|>
            <group.App as |app|><app.Link href="#files">Files</app.Link></group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const launcher = new AppLauncherHarness('apps')
    await launcher.attributeOf('element', 'data-jn-app-launcher').should.not.be.null()
    await launcher.attributeOf('element', 'data-test-jn-wrapper').should.not.be.null()
    await launcher.attributeOf('element', 'data-slot').should.be.null()
    await launcher.read('groups').should.eql([
      { title: 'Work', apps: ['Mail', 'Calendar'] },
      { title: null, apps: ['Files'] },
    ])
    await launcher.read('apps').should.eql(['Mail', 'Calendar', 'Files'])
    // an app with a title and no link is not available
    await launcher.read('available').should.eql(['Mail', 'Files'])
    await the(launcher.descriptionOf('Mail')).should.equal('Read and write messages.')
    await the(launcher.descriptionOf('Files')).should.equal('')
    await the(launcher.iconOf('Files')).should.be.null()

    // the heading names its group, and a group with no title has no name
    const [work, other] = launcher.groupElements
    const heading = work!.querySelector('h2')!
    await launcher.attributeOf(work!, 'aria-labelledby').should.equal(heading.id)
    await launcher.attributeOf(other!, 'aria-labelledby').should.be.null()
    // Safari does not read a list with no bullets as a list, unless it has the role
    const list = launcher.app('Mail').parentElement!
    await launcher.tagNameOf(list).should.equal('ul')
    await launcher.attributeOf(list, 'role').should.equal('list')
    await launcher.tagNameOf(launcher.app('Mail')).should.equal('li')
    // the icon is decoration: the name is beside it
    await launcher.attributeOf(launcher.iconOf('Mail')!, 'aria-hidden').should.equal('true')
    await launcher.attributeOf(launcher.linkOf('Mail')!, 'href').should.equal('#mail')
    await a11yAudit()
  })

  test('the link covers the app, and a control in the app stays above it', async function (assert) {
    const save = () => assert.step('pin')
    await render(
      <template>
        <AppLauncher as |launcher|>
          <launcher.Group as |group|>
            <group.App as |app|>
              <app.Icon><Icon @icon={{Mail}} /></app.Icon>
              <app.Link href="#mail">Mail</app.Link>
              <app.Description>Read and write messages.</app.Description>
              <Button @size="sm" {{on "click" save}}>Pin</Button>
            </group.App>
            <group.App as |app|><app.Title>Calendar</app.Title></group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const launcher = new Apps()
    const link = launcher.linkOf('Mail')!
    await the(launcher.pressedAt('Mail', 4, 4) === link).should.be.true()
    await the(launcher.pressedIn(launcher.iconOf('Mail')!) === link).should.be.true()
    const button = launcher.buttonOf('Mail')
    await the(button.element.contains(launcher.pressedIn(button.element))).should.be.true()
    await button.click()
    assert.verifySteps(['pin'])
    // a press on an app with no link goes nowhere
    await the(launcher.pressedAt('Calendar', 4, 4)?.closest('a') ?? null).should.be.null()
    await a11yAudit()
  })

  test('each kind of control stays above the link, and other content under it', async function () {
    await render(
      <template>
        <AppLauncher as |launcher|>
          <launcher.Group as |group|>
            <group.App as |app|>
              <app.Link href="#mail">Mail</app.Link>
              <app.Icon><Icon @icon={{Mail}} /></app.Icon>
              <p data-test-content style="position: relative">3 unread messages</p>
              <div>
                <label data-test-above for="start">Show on start</label>
                <input data-test-above id="start" type="checkbox" />
                <div data-test-above role="button" tabindex="0">Pin</div>
                <Button data-test-above disabled>Archive</Button>
              </div>
            </group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const launcher = new Apps()
    const link = launcher.linkOf('Mail')!
    const controls = [...launcher.app('Mail').querySelectorAll('[data-test-above]')]
    await the(controls.map(control => launcher.pressedIn(control) === control)).should.eql([
      true,
      true,
      true,
      true,
    ])
    const content = launcher.app('Mail').querySelector('[data-test-content]')!
    await the(launcher.pressedIn(content) === link).should.be.true()
    await the(launcher.pressedIn(launcher.iconOf('Mail')!) === link).should.be.true()
    await a11yAudit()
  })

  test('a dialog in an app keeps its own layout', async function () {
    await render(
      <template>
        <AppLauncher as |launcher|>
          <launcher.Group as |group|>
            <group.App as |app|>
              <app.Link href="#mail">Mail</app.Link>
              <Dialog @defaultOpen={{true}} as |dialog|>
                <dialog.Content>
                  <dialog.Title>Settings</dialog.Title>
                  <dialog.Description>Change how Mail works.</dialog.Description>
                </dialog.Content>
              </Dialog>
            </group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const close = getRootElement().querySelector('.jn-dialog-close')!
    await the(getComputedStyle(close).position).should.equal('absolute')
  })

  test('its harness opens an app, and says which one it cannot find or open', async function (assert) {
    const open = (event: Event) => {
      event.preventDefault()
      assert.step('open')
    }
    await render(
      <template>
        <AppLauncher @name="apps" as |launcher|>
          <launcher.Group @title="Favourites" as |group|>
            <group.App as |app|><app.Title>Mail</app.Title></group.App>
          </launcher.Group>
          <launcher.Group @title="All" as |group|>
            <group.App as |app|><app.Link href="#mail">Mail</app.Link></group.App>
            <group.App as |app|>
              <app.Link href="#files" {{on "click" open}}>Files</app.Link>
            </group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const launcher = new AppLauncherHarness('apps')
    await launcher.open('Files')
    assert.verifySteps(['open'])
    // an app in two groups counts one time for each link
    await launcher.read('available').should.eql(['Mail', 'Files'])
    await assert.rejects(launcher.open('Mail'), /the app "Mail" has no link/)
    assert.throws(() => launcher.app('Chat'), /no app "Chat"/)
  })

  test('the link can be a LinkTo', async function () {
    await render(
      <template>
        <AppLauncher as |launcher|>
          <launcher.Group as |group|>
            <group.App as |app|>
              <LinkTo @route="index" class="mine" {{app.link}}>Home</LinkTo>
            </group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const launcher = new Apps()
    await launcher.read('available').should.eql(['Home'])
    const link = launcher.linkOf('Home')!
    await launcher.attributeOf(link, 'href').should.equal('/')
    await launcher.classesOf(link).should.include('mine')
    await the(launcher.pressedAt('Home', 4, 4) === link).should.be.true()
    await a11yAudit()
  })

  test('Tab goes through the links, and the focus ring is around the app', async function () {
    await render(
      <template>
        <AppLauncher as |launcher|>
          <launcher.Group as |group|>
            <group.App as |app|><app.Link href="#mail">Mail</app.Link></group.App>
            <group.App as |app|><app.Title>Calendar</app.Title></group.App>
            <group.App as |app|><app.Link href="#files">Files</app.Link></group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const launcher = new Apps()
    await tab()
    await the(document.activeElement === launcher.linkOf('Mail')).should.be.true()
    const ring = getComputedStyle(document.activeElement!, '::after')
    await the(ring.outlineStyle).should.equal('solid')
    await the(ring.outlineWidth).should.equal('2px')
    // the app with no link has no stop
    await tab()
    await the(document.activeElement === launcher.linkOf('Files')).should.be.true()
    await a11yAudit()
  })

  test('the heading can have a different level', async function () {
    await render(
      <template>
        <AppLauncher as |launcher|>
          <launcher.Group @title="Work" @titleAs="h3" as |group|>
            <group.App as |app|><app.Link href="#mail">Mail</app.Link></group.App>
          </launcher.Group>
        </AppLauncher>
      </template>,
    )
    const launcher = new Apps()
    const [group] = launcher.groupElements
    await the(group!.querySelector('h3')?.textContent?.trim()).should.equal('Work')
    await the(group!.querySelector('h2')).should.be.null()
    await launcher.read('groups').should.eql([{ title: 'Work', apps: ['Mail'] }])
    await a11yAudit()
  })

  test('the apps are side by side where there is room, and one on each line where not', async function () {
    await render(
      <template>
        <div style="width: 720px">
          <AppLauncher @name="wide" as |launcher|>
            <launcher.Group as |group|>
              <group.App as |app|><app.Link href="#mail">Mail</app.Link></group.App>
              <group.App as |app|><app.Link href="#files">Files</app.Link></group.App>
            </launcher.Group>
          </AppLauncher>
        </div>
        <div style="width: 200px">
          <AppLauncher @name="narrow" as |launcher|>
            <launcher.Group as |group|>
              <group.App as |app|><app.Link href="#mail">Mail</app.Link></group.App>
              <group.App as |app|><app.Link href="#files">Files</app.Link></group.App>
            </launcher.Group>
          </AppLauncher>
        </div>
      </template>,
    )
    const wide = new Apps('wide')
    const mail = await wide.boxOf(wide.app('Mail'))
    const files = await wide.boxOf(wide.app('Files'))
    await the(files.left >= mail.right).should.be.true()
    await the(files.top).should.equal(mail.top)
    const narrow = new Apps('narrow')
    const above = await narrow.boxOf(narrow.app('Mail'))
    const below = await narrow.boxOf(narrow.app('Files'))
    await the(below.top >= above.bottom).should.be.true()
    // no app is wider than its launcher
    await the(above.right <= (await narrow.boxOf()).right + 1).should.be.true()
    await a11yAudit()
  })

  test('the name is beside the top of its icon, also in an app as tall as its neighbour', async function () {
    await render(
      <template>
        <div style="width: 720px">
          <p data-test-reference style="border: 1px solid var(--border)">Reference</p>
          <AppLauncher as |launcher|>
            <launcher.Group as |group|>
              <group.App as |app|>
                <app.Icon><Icon @icon={{Mail}} /></app.Icon>
                <app.Link href="#mail">Mail</app.Link>
                <app.Description>Read and write messages.</app.Description>
              </group.App>
              <group.App as |app|>
                <app.Icon><Icon @icon={{Calendar}} /></app.Icon>
                <app.Link href="#calendar">Calendar</app.Link>
                <div style="height: 120px">Other content</div>
              </group.App>
            </launcher.Group>
            <launcher.Group as |group|>
              <group.App as |app|>
                <app.Icon><Icon @icon={{Mail}} /></app.Icon>
                <app.Link href="#files">Files</app.Link>
              </group.App>
            </launcher.Group>
          </AppLauncher>
        </div>
      </template>,
    )
    const launcher = new Apps()
    for (const name of ['Mail', 'Calendar']) {
      const icon = await launcher.boxOf(launcher.iconOf(name)!)
      const link = await launcher.boxOf(launcher.linkOf(name)!)
      await the(Math.abs(link.top - icon.top) <= 2).should.be.true()
    }
    // a name with nothing under it is in the middle of its icon
    const icon = await launcher.boxOf(launcher.iconOf('Files')!)
    const link = await launcher.boxOf(launcher.linkOf('Files')!)
    const middles = [icon, link].map(box => (box.top + box.bottom) / 2)
    await the(Math.abs(middles[0]! - middles[1]!) <= 2).should.be.true()
    // the border has the colour of the theme
    await launcher
      .styleOf(launcher.app('Mail'), 'border-top-color')
      .should.equal(await new FixtureHarness('reference').styleOf('element', 'border-top-color'))
    await a11yAudit()
  })

  test('right to left, the icon is on the right of the name', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <AppLauncher as |launcher|>
            <launcher.Group @title="العمل" as |group|>
              <group.App as |app|>
                <app.Icon><Icon @icon={{Mail}} /></app.Icon>
                <app.Link href="#mail">البريد</app.Link>
              </group.App>
            </launcher.Group>
          </AppLauncher>
        </DirectionProvider>
      </template>,
    )
    const launcher = new Apps()
    const icon = await launcher.boxOf(launcher.iconOf('البريد')!)
    const link = await launcher.boxOf(launcher.linkOf('البريد')!)
    await the(icon.left >= link.right - 1).should.be.true()
    await a11yAudit()
  })

  module('with the pseudo-locale', function (hooks) {
    setupTranslator(hooks, pseudoTranslator)

    test('it shows no string of its own', async function () {
      await render(
        <template>
          <AppLauncher as |launcher|>
            <launcher.Group @title="⟦work⟧" as |group|>
              <group.App as |app|><app.Link href="#mail">⟦mail⟧</app.Link></group.App>
            </launcher.Group>
          </AppLauncher>
        </template>,
      )
      await the(unlocalized()).should.eql([])
    })
  })
})
