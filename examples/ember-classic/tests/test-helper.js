import '@harnessed-ts/should/register'
import Application from 'ember-classic/app'
import config from 'ember-classic/config/environment'
import * as QUnit from 'qunit'
import { setApplication } from '@ember/test-helpers'
import { setup } from 'qunit-dom'
import { install } from '@harnessed-ts/qunit'
import { loadTests } from 'ember-qunit/test-loader'
import { start, setupEmberOnerrorValidation } from 'ember-qunit'

setApplication(Application.create(config.APP))

setup(QUnit.assert)
// Each passed `should` check counts as an assertion, so QUnit fails a test that checks nothing.
install(QUnit)
setupEmberOnerrorValidation()
loadTests()
start()
