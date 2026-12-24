import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Progress } from '@ember-joinery/ember'
import { ProgressHarness, the } from '@ember-joinery/test-support'

/** The colour a token resolves to here, as the browser computes it. */
function background(name: string): string {
  const probe = document.createElement('span')
  probe.style.backgroundColor = `var(${name})`
  getRootElement().append(probe)
  const value = getComputedStyle(probe).backgroundColor
  probe.remove()
  return value
}

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/**
 * How much of the track the indicator fills, from 0 to 1, and from which side, once its
 * transition (`transition-all`) has run.
 */
function fill(progress: ProgressHarness): { amount: number; from: 'left' | 'right' | 'none' } {
  for (const animation of progress.indicator.getAnimations()) animation.finish()
  const track = progress.element.getBoundingClientRect()
  const bar = progress.indicator.getBoundingClientRect()
  const left = Math.max(bar.left, track.left)
  const right = Math.min(bar.right, track.right)
  const amount = Math.max(0, right - left) / track.width
  if (amount === 0) return { amount, from: 'none' }
  return { amount, from: Math.abs(left - track.left) < 1 ? 'left' : 'right' }
}

const round = (value: number) => Math.round(value * 100) / 100

module('Integration | components | progress', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream anatomy, with the value in its ARIA', async function () {
    await render(<template><Progress @value={{66}} aria-label="Upload" class="mine" /></template>)
    const progress = new ProgressHarness()
    await progress.tagNameOf('element').should.equal('div')
    await progress.classesOf('element').should.include('jn-progress')
    await progress.classesOf('element').should.include('mine')
    await progress.attributeOf('element', 'data-slot').should.equal('progress')
    await progress.attributeOf('element', 'role').should.equal('progressbar')
    await progress.classesOf('indicator').should.include('jn-progress-indicator')
    await progress.attributeOf('indicator', 'data-slot').should.equal('progress-indicator')
    // upstream's transform
    await progress.attributeOf('indicator', 'style').should.equal('transform: translateX(-34%)')
    await progress.attributeOf('indicator', 'data-state').should.equal('loading')
    // Upstream's leaves its value off the Radix root, which then always reads as indeterminate;
    // Joinery's announces it.
    await progress.read('value').should.equal(66)
    await progress.read('valueText').should.equal('66%')
    await progress.read('state').should.equal('loading')
    await progress.read('label').should.equal('Upload')
    await a11yAudit()
  })

  test('its style sheet draws a thin track and fills it, without Tailwind', async function () {
    await render(
      <template>
        <div style="width: 300px">
          <Progress @value={{66}} aria-label="Upload" />
        </div>
      </template>,
    )
    const progress = new ProgressHarness()
    const track = getComputedStyle(progress.element)
    // h-1
    await the(track.height).should.equal('4px')
    // w-full
    await the(track.width).should.equal('300px')
    await the(track.display).should.equal('flex')
    await the(track.position).should.equal('relative')
    // overflow-x-hidden: the rest of the bar is clipped
    await the(track.overflowX).should.equal('hidden')
    // rounded-full: an infinite radius
    await the(px(track.borderTopLeftRadius)).should.be.above(1e6)
    // bg-muted
    await the(track.backgroundColor).should.equal(background('--muted'))

    const bar = getComputedStyle(progress.indicator)
    // bg-primary
    await the(bar.backgroundColor).should.equal(background('--primary'))
    // size-full
    await the(bar.height).should.equal('4px')
    await the(bar.width).should.equal('300px')
    // transition-all
    await the(bar.transitionProperty).should.equal('all')

    const { amount, from } = fill(progress)
    // it fills two thirds
    await the(round(amount)).should.equal(0.66)
    await the(from).should.equal('left')
    await a11yAudit()
  })

  test('it follows its value, and @max scales it', async function () {
    class State {
      @tracked value: number | null = 13
    }
    const state = new State()
    await render(
      <template>
        <Progress @name="upload" @value={{state.value}} aria-label="Upload" />
        <Progress @name="files" @value={{3}} @max={{12}} aria-label="Files" />
      </template>,
    )
    const upload = new ProgressHarness('upload')
    await upload.attributeOf('indicator', 'style').should.equal('transform: translateX(-87%)')

    state.value = 66
    await settled()
    await upload.read('value').should.equal(66)
    await upload.attributeOf('indicator', 'style').should.equal('transform: translateX(-34%)')

    state.value = null
    await settled()
    await upload.read('isIndeterminate').should.be.true()
    // it shows empty
    await upload.attributeOf('indicator', 'style').should.equal('transform: translateX(-100%)')
    await the(fill(upload).from).should.equal('none')

    const files = new ProgressHarness('files')
    await files.read('valueText').should.equal('25%')
    // a quarter of the way
    await files.attributeOf('indicator', 'style').should.equal('transform: translateX(-75%)')
    await the(round(fill(files).amount)).should.equal(0.25)
    await a11yAudit()
  })

  test('it is complete at its max, and full', async function () {
    await render(<template><Progress @value={{100}} aria-label="Done" /></template>)
    const progress = new ProgressHarness()
    await progress.read('isComplete').should.be.true()
    await progress.read('state').should.equal('complete')
    await the(round(fill(progress).amount)).should.equal(1)
    await a11yAudit()
  })

  test('RTL: as upstream’s, it fills from the left; rotated, it mirrors', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Progress @name="plain" @value={{25}} aria-label="تقدم الرفع" />
          <Progress @name="mirrored" @value={{25}} aria-label="تقدم الرفع" style="rotate: 180deg" />
        </DirectionProvider>
      </template>,
    )
    // Upstream's right-to-left copy of the component moves the bar the same way (its transform
    // isn't a class its build can mirror), and its example adds rtl:rotate-180.
    const plain = fill(new ProgressHarness('plain'))
    await the(round(plain.amount)).should.equal(0.25)
    await the(plain.from).should.equal('left')
    const mirrored = fill(new ProgressHarness('mirrored'))
    await the(round(mirrored.amount)).should.equal(0.25)
    await the(mirrored.from).should.equal('right')
    await a11yAudit()
  })
})
