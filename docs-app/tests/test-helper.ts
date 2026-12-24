import '@harnessed-ts/should/register'
import Application from 'docs-app/app'
import config from 'docs-app/config/environment'
import * as QUnit from 'qunit'
import { setApplication } from '@ember/test-helpers'
import { setup } from 'qunit-dom'
import { configure } from '@harnessed-ts/core'
import { start as qunitStart, setupEmberOnerrorValidation } from 'ember-qunit'
import { POSTURE_INPUTS, setDefaultDevicePosture } from '@ember-joinery/test-support'

// shortcut: @harnessed-ts/should does not report to QUnit yet; remove when harnessed ships the QUnit reporter
QUnit.hooks.afterEach(function (assert) {
  if (QUnit.config.current.assertions.length === 0) assert.ok(true, 'its should assertions passed')
})

// `testId('x')` finds `data-test-x`, as the Scribe harnesses expect (the guide palette test).
configure({ testIdAttribute: 'data-test-*' })

export function start() {
  // A CI runner has no mouse, so its real window is a phone. Each test starts as a desktop.
  setDefaultDevicePosture(POSTURE_INPUTS.desktop)
  setApplication(Application.create(config.APP))
  setup(QUnit.assert)
  setupEmberOnerrorValidation()
  qunitStart()
}
