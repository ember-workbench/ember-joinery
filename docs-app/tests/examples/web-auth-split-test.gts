import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { the, POSTURE_INPUTS, setupDevicePosture } from '@ember-joinery/test-support'
import WebAuthSplit from 'docs-app/examples/web-auth-split'
import { phoneFrame, AuthSplit } from 'docs-app/tests/helpers/harnesses/examples/web-auth-split'

module('Example | web-auth-split', function (hooks) {
  setupRenderingTest(hooks)

  test('the desktop layout: a brand panel beside the sign-in form', async function () {
    await render(<template><WebAuthSplit /></template>)
    const shell = new AuthSplit()
    await shell.tagNameOf('brand').should.equal('aside')
    await shell.attributeOf('brand', 'aria-label').should.equal('About Fernbank')
    // a quote
    await shell.locate('quote').should.not.be.absent()
    // it has no navigation
    await shell.read('hasNavigation').should.be.false()
    await shell.textOf('heading').should.equal('Sign in to Fernbank')
    const brand = await shell.boxOf('brand')
    const form = await shell.boxOf('main')
    // two halves
    await the(Math.round(brand.width)).should.equal(Math.round(form.width))
    await shell.email.read('label').should.equal('Email')
    await shell.password.read('label').should.equal('Password')
    await shell.password.read('type').should.equal('password')
    await shell.sso.read('text').should.equal('Continue with SSO')
    await shell.textOf('signUp').should.equal('Sign up')

    await shell.email.fillIn('ada@fernbank.test')
    await shell.password.fillIn('correct horse')
    await shell.submit.click()
    await shell.read('status').should.equal('Signing in as ada@fernbank.test…')
    await a11yAudit()
  })

  test('on a phone: the brand panel hides, and the form fills the screen', async function () {
    const page = await phoneFrame('web-auth-split')
    const shell = new AuthSplit({ within: page })
    // hidden
    await shell.styleOf('brand', 'display').should.equal('none')
    await the((await shell.boxOf('main')).width).should.equal(375)
    await shell.email.fillIn('ada@fernbank.test')
    await shell.password.fillIn('correct horse')
    await shell.submit.click()
    await shell.read('status').should.equal('Signing in as ada@fernbank.test…')
    // axe does not go into the frame. This audit is for the frame's surround.
    await a11yAudit()
  })

  test('right to left: the brand panel is on the right of the form', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl"><WebAuthSplit /></DirectionProvider>
      </template>,
    )
    const shell = new AuthSplit()
    await the(
      (await shell.boxOf('brand')).left >= (await shell.boxOf('main')).right - 1,
    ).should.be.true()
    await a11yAudit()
  })

  test('glass: it has no bar, so it has no material', async function () {
    await render(
      <template>
        <div data-jn-material="glass"><WebAuthSplit /></div>
      </template>,
    )
    const shell = new AuthSplit()
    await shell.read('materials').should.have.length(0)
    await shell.styleOf('brand', 'content', '::before').should.equal('none')
    await a11yAudit()
  })
})

module('Example | web-auth-split | on the Duo', function (hooks) {
  setupRenderingTest(hooks)
  const posture = setupDevicePosture(hooks, POSTURE_INPUTS.closedPortrait)

  test('the page has no controls or actions for the rail, and the rail does no harm', async function () {
    await render(<template><WebAuthSplit /></template>)
    const app = new AuthSplit()
    await app.read('hasShellToolbar').should.be.true()
    await app.shellToolbar.read('controls').should.eql([])
    await app.shellToolbar.read('items').should.eql([])
    // the form stays in place
    await app.textOf('main').should.include('Sign in')
    await a11yAudit()

    posture.set(undefined)
    await settled()
    await app.read('hasShellToolbar').should.be.false()
    await app.textOf('main').should.include('Sign in')
  })
})
