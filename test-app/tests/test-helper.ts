import '@harnessed-ts/should/register'
import Application from 'test-app/app'
import config from 'test-app/config/environment'
import * as QUnit from 'qunit'
import { setApplication } from '@ember/test-helpers'
import { setup } from 'qunit-dom'
import { install } from '@harnessed-ts/qunit'
import { start as qunitStart, setupEmberOnerrorValidation } from 'ember-qunit'
import { POSTURE_INPUTS, setDefaultDevicePosture } from '@ember-joinery/test-support'

export function start() {
  // A CI runner has no mouse, so its real window is a phone. Each test starts as a desktop.
  setDefaultDevicePosture(POSTURE_INPUTS.desktop)
  setApplication(Application.create(config.APP))
  setup(QUnit.assert)
  // Each passed `should` check counts as an assertion, so QUnit fails a test that checks nothing.
  install(QUnit)
  setupEmberOnerrorValidation()
  qunitStart()
}
