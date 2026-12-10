import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  Progress,
  defaultProgressLabel,
  progressState,
  resolveProgress,
} from '@ember-joinery/primitives/progress'
import { ProgressHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

function withLabel(value: number, max: number): string {
  return `${value} of ${max} files`
}

module('Integration | primitives | progress', function (hooks) {
  setupRenderingTest(hooks)

  test('it is a progressbar with its value in ARIA and data attributes, and no styles', async function () {
    await render(
      <template>
        <Progress @value={{30}} aria-label="Upload" class="mine" as |p|>
          <p.Indicator class="bar" />
        </Progress>
      </template>,
    )
    const progress = new ProgressHarness()
    await progress.tagNameOf('element').should.equal('div')
    await progress.classesOf('element').should.include('mine')
    await progress.attributeOf('element', 'role').should.equal('progressbar')
    await progress.attributeOf('element', 'aria-valuemin').should.equal('0')
    await progress.attributeOf('element', 'aria-valuemax').should.equal('100')
    await progress.attributeOf('element', 'aria-valuenow').should.equal('30')
    await progress.attributeOf('element', 'aria-valuetext').should.equal('30%')
    await progress.attributeOf('element', 'data-state').should.equal('loading')
    await progress.attributeOf('element', 'data-value').should.equal('30')
    await progress.attributeOf('element', 'data-max').should.equal('100')
    await progress.attributeOf('element', 'data-min').should.equal('0')
    await progress.attributeOf('element', 'data-percent').should.equal('30')
    // no styles, so no slot
    await progress.attributeOf('element', 'data-slot').should.be.null()
    await progress.classesOf('indicator').should.include('bar')
    await progress.attributeOf('indicator', 'data-state').should.equal('loading')
    await progress.attributeOf('indicator', 'data-value').should.equal('30')
    await progress.attributeOf('indicator', 'data-max').should.equal('100')
    await progress.attributeOf('indicator', 'data-percent').should.equal('30')
    await progress.read('value').should.equal(30)
    await progress.read('max').should.equal(100)
    await progress.read('min').should.equal(0)
    await progress.read('valueText').should.equal('30%')
    await progress.read('state').should.equal('loading')
    await progress.read('percent').should.equal(30)
    await progress.read('label').should.equal('Upload')
    await a11yAudit()
  })

  test('without a value it is indeterminate, as Radix: no aria-valuenow or valuetext', async function () {
    await render(
      <template>
        <Progress aria-label="Loading" as |p|><p.Indicator /></Progress>
      </template>,
    )
    const progress = new ProgressHarness()
    await progress.attributeOf('element', 'aria-valuenow').should.be.null()
    await progress.attributeOf('element', 'aria-valuetext').should.be.null()
    await progress.attributeOf('element', 'data-value').should.be.null()
    await progress.attributeOf('element', 'data-percent').should.be.null()
    await progress.attributeOf('element', 'data-state').should.equal('indeterminate')
    await progress.attributeOf('indicator', 'data-state').should.equal('indeterminate')
    await progress.read('isIndeterminate').should.be.true()
    await progress.read('isComplete').should.be.false()
    await progress.read('value').should.equal(null)
    await progress.read('percent').should.equal(null)
    await a11yAudit()
  })

  test('at its max it is complete; @max scales the percent', async function () {
    await render(
      <template>
        <Progress @name="done" @value={{100}} aria-label="Done" />
        <Progress @name="files" @value={{3}} @max={{12}} aria-label="Files" as |p|>
          <p.Indicator />
        </Progress>
      </template>,
    )
    const done = new ProgressHarness('done')
    await done.read('state').should.equal('complete')
    await done.read('isComplete').should.be.true()

    const files = new ProgressHarness('files')
    await files.read('max').should.equal(12)
    await files.read('value').should.equal(3)
    await files.read('valueText').should.equal('25%')
    await files.read('percent').should.equal(25)
    await files.attributeOf('indicator', 'data-max').should.equal('12')
    await a11yAudit()
  })

  test('out-of-range values clamp, as ember-primitives; an invalid @max is 100', async function () {
    await render(
      <template>
        <Progress @name="over" @value={{150}} aria-label="Over" />
        <Progress @name="under" @value={{-5}} aria-label="Under" />
        <Progress @name="nan" @value={{NaN}} aria-label="Not a number" />
        <Progress @name="max" @value={{50}} @max={{0}} aria-label="No max" />
      </template>,
    )
    await new ProgressHarness('over').read('value').should.equal(100)
    await new ProgressHarness('over').read('state').should.equal('complete')
    await new ProgressHarness('under').read('value').should.equal(0)
    await new ProgressHarness('nan').read('value').should.equal(0)
    await new ProgressHarness('max').read('max').should.equal(100)
    await new ProgressHarness('max').read('value').should.equal(50)
    await a11yAudit()
  })

  test('it yields its value, percent and decimal, and @getValueLabel names the value', async function () {
    await render(
      <template>
        <Progress @value={{1}} @max={{3}} @getValueLabel={{withLabel}} aria-label="Files" as |p|>
          <p.Indicator />
          <output
            data-test-yielded
            data-percent={{p.percent}}
            data-decimal={{p.decimal}}
          >{{p.value}}/{{p.max}}
            {{p.state}}</output>
        </Progress>
      </template>,
    )
    const progress = new ProgressHarness()
    await progress.read('valueText').should.equal('1 of 3 files')
    // Not named `output`: a binding by that name would make the template's <output> a call to it.
    const yielded = new FixtureHarness('yielded')
    await yielded.textOf().should.equal('1/3 loading')
    // rounded to two places
    await yielded.attributeOf('element', 'data-percent').should.equal('33.33')
    const decimal = await yielded.attributeOf('element', 'data-decimal')
    await the(Number(decimal).toFixed(4)).should.equal('0.3333')
    await a11yAudit()
  })

  test('it follows its value', async function () {
    class State {
      @tracked value: number | undefined = 10
    }
    const state = new State()
    await render(
      <template>
        <Progress @value={{state.value}} aria-label="Upload" as |p|><p.Indicator /></Progress>
      </template>,
    )
    const progress = new ProgressHarness()
    await progress.read('value').should.equal(10)

    state.value = 90
    await settled()
    await progress.read('value').should.equal(90)
    await progress.read('valueText').should.equal('90%')
    await progress.attributeOf('indicator', 'data-value').should.equal('90')

    state.value = undefined
    await settled()
    await progress.read('isIndeterminate').should.be.true()
    await a11yAudit()
  })

  test('the harness reads its name from aria-labelledby, as assistive technology does', async function (assert) {
    await render(
      <template>
        <span id="caption">Upload</span>
        <span id="detail">progress</span>
        <Progress @name="labelled" @value={{5}} aria-labelledby="caption detail" />
      </template>,
    )
    await new ProgressHarness('labelled').read('label').should.equal('Upload progress')
    assert.throws(() => new ProgressHarness('missing').element, /no progress "missing" found/)
    await a11yAudit()
  })

  test('its functions, for an element of your own', async function () {
    await the(resolveProgress(40, undefined)).should.eql({
      value: 40,
      max: 100,
      percent: 40,
      decimal: 0.4,
      state: 'loading',
    })
    await the(resolveProgress(undefined, 10)).should.eql({
      value: null,
      max: 10,
      percent: 0,
      decimal: 0,
      state: 'indeterminate',
    })
    await the(progressState(10, 10)).should.equal('complete')
    await the(progressState(null, 10)).should.equal('indeterminate')
    await the(defaultProgressLabel(1, 3)).should.equal('33%')
  })
})
