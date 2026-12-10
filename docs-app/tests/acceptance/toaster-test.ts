import { module, test } from 'qunit'
import { setupApplicationTest } from 'docs-app/tests/helpers'
import { visit } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ToasterPageHarness } from 'docs-app/tests/helpers/harnesses/acceptance/toaster'
import { ToasterHarness, press } from '@ember-joinery/test-support'

module('Acceptance | the guide’s Toaster', function (hooks) {
  setupApplicationTest(hooks)

  test('the examples’ toasts take the look of the preview they come from', async function () {
    await visit('/components/sonner.md')
    const page = new ToasterPageHarness()
    // Nova, until a preview lends its look
    await page.attributeOf('stage', 'data-style').should.equal('nova')
    await page.classesOf('stage').should.not.include('dark')

    await page.pickStyle('lyra')
    await page.clickControl('dark')
    await page.clickControl('rtl')
    await press(page.demoButton)
    const toaster = new ToasterHarness()
    await toaster.waitForToast('Event has been created')

    await page.attributeOf('stage', 'data-style').should.equal('lyra')
    await page.classesOf('stage').should.include('dark')
    await page.attributeOf('stage', 'dir').should.equal('rtl')
    // the preview's tokens: its base colour and radius
    await page.attributeOf('stage', 'style').should.include('--radius')
    // dark, as the preview is
    await toaster.read('theme').should.equal('dark')
    await toaster.attributeOf(toaster.lists[0]!, 'dir').should.equal('rtl')
    await a11yAudit()
  })
})
