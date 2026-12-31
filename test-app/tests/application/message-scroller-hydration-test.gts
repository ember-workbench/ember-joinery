import Application from '@ember/application'
import type { BootOptions } from '@ember/engine/instance'
import EmberRouter from '@ember/routing/router'
import { MessageScrollerProvider } from '@ember-joinery/primitives/message-scroller'
import { MessageScrollerHarness } from '@ember-joinery/test-support'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import Resolver from 'ember-resolver'
import { module, test } from 'qunit'

const Transcript = <template>
  <MessageScrollerProvider @defaultScrollPosition="start" as |s|>
    <s.Root @name="hydrated">
      <s.Viewport style="height: 100px; overflow-y: auto">
        <s.Content>
          <s.Item @messageId="example-turn" style="height: 200px">Example transcript entry</s.Item>
          <s.Item @messageId="latest" style="height: 200px">Latest entry</s.Item>
        </s.Content>
      </s.Viewport>
      <s.Button @behavior="instant" />
    </s.Root>
  </MessageScrollerProvider>
</template>

class Router extends EmberRouter {}
Router.map(function () {})

class TestApplication extends Application {
  modulePrefix = 'message-scroller-hydration'
  Resolver = Resolver.withModules({
    'message-scroller-hydration/router': { default: Router },
    'message-scroller-hydration/templates/application': { default: Transcript },
  })
}

module('Application | message-scroller hydration', function () {
  test('keeps the serialized transcript nodes and connects scrolling', async function (assert) {
    const app = TestApplication.create({ autoboot: false })
    const serverDocument = document.implementation.createHTMLDocument()
    const root = document.createElement('div')
    document.querySelector('#qunit-fixture')!.append(root)

    try {
      await app.boot()
      const server = app.buildInstance()
      const browser = app.buildInstance()
      // Use the same serialize and rehydrate modes as Ember SSR adapters.
      await server.boot({
        isBrowser: false,
        document: serverDocument,
        rootElement: serverDocument.body as unknown as BootOptions['rootElement'],
        _renderMode: 'serialize',
      })
      await server.visit('/')
      root.innerHTML = serverDocument.body.innerHTML

      const chat = new MessageScrollerHarness({ name: 'hydrated', within: root })
      const row = chat.item('example-turn')
      assert.strictEqual(row.textContent, 'Example transcript entry')

      await browser.boot({
        rootElement: root as unknown as BootOptions['rootElement'],
        location: 'none',
        _renderMode: 'rehydrate',
      })
      await browser.visit('/')
      await chat.settle()

      assert.strictEqual(chat.item('example-turn'), row, 'Ember keeps the server-rendered row')
      assert.true(chat.isAtStart)
      assert.true(chat.canScrollToEnd)
      await chat.clickButton()
      assert.true(chat.isAtEnd)
      await a11yAudit(root)
    } finally {
      app.destroy()
      root.remove()
    }
  })
})
