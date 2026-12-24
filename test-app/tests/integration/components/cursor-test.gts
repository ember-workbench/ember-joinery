import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  Accordion,
  Button,
  Checkbox,
  NativeSelect,
  Switch,
  Tabs,
  ToggleGroup,
} from '@ember-joinery/ember'
import { the } from '@ember-joinery/test-support'

/** The cursor of the innermost Joinery part with this text or `aria-label`. */
function cursorOf(name: string): string {
  const element = [...document.querySelectorAll<HTMLElement>('[data-slot]')].findLast(
    part => part.getAttribute('aria-label') === name || part.textContent?.trim() === name,
  )
  if (!element) throw new Error(`No Joinery part named "${name}"`)
  return getComputedStyle(element).cursor
}

// Tailwind's preflight and the browser give a button the arrow cursor. Joinery's base gives each
// part that acts on a click the pointer, and a disabled part keeps the arrow.
module('Integration | base | cursor', function (hooks) {
  setupRenderingTest(hooks)

  test('each part that acts on a click shows the pointer', async function () {
    await render(
      <template>
        <Button>Refresh</Button>
        <Button @variant="outline">Outline</Button>
        <Button @variant="link">Link</Button>
        <ToggleGroup @type="single" @name="view" @defaultValue="graph" aria-label="View" as |g|>
          <g.Item @value="tree">Tree</g.Item>
          <g.Item @value="graph">Graph</g.Item>
        </ToggleGroup>
        <Tabs @defaultValue="account" as |t|>
          <t.List aria-label="Settings">
            <t.Trigger @value="account">Account</t.Trigger>
            <t.Trigger @value="password">Password</t.Trigger>
          </t.List>
        </Tabs>
        <Accordion @type="single" @collapsible={{true}} as |accordion|>
          <accordion.Item @value="shipping" as |i|>
            <i.Trigger>Shipping</i.Trigger>
            <i.Content>Two days.</i.Content>
          </accordion.Item>
        </Accordion>
        <Checkbox @name="terms" aria-label="Terms" />
        <Switch @name="airplane" aria-label="Airplane mode" />
        <NativeSelect aria-label="Status" as |s|>
          <s.Option @value="todo">Todo</s.Option>
        </NativeSelect>
      </template>,
    )

    const names = [
      'Refresh',
      'Outline',
      'Link',
      'Tree',
      'Graph',
      'Account',
      'Password',
      'Shipping',
      'Terms',
      'Airplane mode',
      'Status',
    ]
    await the(names.map(name => `${name}: ${cursorOf(name)}`)).should.eql(
      names.map(name => `${name}: pointer`),
    )
    await a11yAudit()
  })

  test('a disabled button keeps the arrow', async function () {
    await render(
      <template>
        <Button disabled>Save</Button>
        <Button aria-disabled="true">Send</Button>
        <Button data-disabled="">Share</Button>
      </template>,
    )

    await the(['Save', 'Send', 'Share'].map(cursorOf)).should.eql(['default', 'default', 'default'])
  })

  // As the `data-disabled:` variant of the styles: `data-disabled="false"` is not disabled.
  test('a part with data-disabled="false" shows the pointer', async function () {
    await render(
      <template>
        <Button data-disabled="false">Close</Button>
      </template>,
    )

    await the(cursorOf('Close')).should.equal('pointer')
  })
})
