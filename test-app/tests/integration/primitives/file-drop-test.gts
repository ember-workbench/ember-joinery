import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { DocumentFileDrop, FileDrop, accepts, filesFrom } from '@ember-joinery/primitives/file-drop'
import {
  FileDropHarness,
  dragFilesAway,
  dragFilesOver,
  dropFiles,
  tab,
  the,
} from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const video = new File(['video'], 'clip.webm', { type: 'video/webm' })
const movie = new File(['movie'], 'movie.MKV', { type: '' })
const notes = new File(['notes'], 'notes.txt', { type: 'text/plain' })

const names = (files: File[]) => files.map(file => file.name).join(', ')

/** A drag of text, not files: a real DragEvent, so `dataTransfer` is as a browser's. */
function dragText(target: Element, type: string): DragEvent {
  const dataTransfer = new DataTransfer()
  dataTransfer.setData('text/plain', 'hello')
  const event = new DragEvent(type, { bubbles: true, cancelable: true, dataTransfer })
  target.dispatchEvent(event)
  return event
}

module('Integration | primitives | file-drop', function (hooks) {
  setupRenderingTest(hooks)

  test('a label for a visually hidden file input, which keeps its tab stop and its name', async function () {
    const noop = () => {}
    await render(
      <template>
        <FileDrop @name="videos" @accept="video/*" @multiple={{true}} @onFiles={{noop}}>
          Drop a video here
        </FileDrop>
      </template>,
    )
    const zone = new FileDropHarness('videos')
    await zone.tagNameOf().should.equal('label')
    await zone.attributeOf('element', 'for').should.equal(zone.input.id)
    await the(zone.input.type).should.equal('file')
    await zone.read('accept').should.equal('video/*')
    await zone.read('isMultiple').should.be.true()
    // visually hidden
    await zone.styleOf('input', 'position').should.equal('absolute')
    await the(zone.input.offsetWidth).should.equal(1)
    await zone.read('text').should.equal('Drop a video here')
    // its text names the input
    await the<Element | undefined>(zone.input.labels![0]).should.equal(zone.element)
    await tab()
    // Tab reaches its input
    await zone.read('isFocused').should.be.true()
    await a11yAudit()
  })

  test('isDragging stays on while the pointer crosses children', async function () {
    const noop = () => {}
    await render(
      <template>
        <FileDrop @onFiles={{noop}} as |zone|>
          <span data-test-child>{{if zone.isDragging "dragging" "idle"}}</span>
        </FileDrop>
      </template>,
    )
    const zone = new FileDropHarness()
    const child = new FixtureHarness('child')
    // it allows the drop
    await the(await zone.drag([video])).should.be.true()
    await dragFilesOver(child.element, [video])
    await zone.leave()
    // still over the child
    await zone.read('isDragging').should.be.true()
    await child.textOf().should.equal('dragging')
    await dragFilesAway(child.element)
    await zone.read('isDragging').should.be.false()
    await child.textOf().should.equal('idle')
    await a11yAudit()
  })

  test('a drop gives the files that match @accept, only the first without @multiple', async function (assert) {
    const take = (files: File[]) => assert.step(names(files))
    await render(
      <template>
        <FileDrop @name="many" @accept="video/*,.mkv" @multiple={{true}} @onFiles={{take}}>
          Many
        </FileDrop>
        <FileDrop @name="one" @onFiles={{take}}>One</FileDrop>
      </template>,
    )
    await the(await new FileDropHarness('many').drop([video, notes, movie])).should.be.true()
    await new FileDropHarness('many').drop([notes])
    await new FileDropHarness('one').drop([video, movie])
    assert.verifySteps(['clip.webm, movie.MKV', 'clip.webm'], 'nothing for no match')
    // a drop ends the drag
    await the(new FileDropHarness('many').isDragging).should.be.false()
    await a11yAudit()
  })

  test('a drag of text is not a file drag', async function (assert) {
    const take = (files: File[]) => assert.step(names(files))
    await render(
      <template>
        <FileDrop @onFiles={{take}}>Zone</FileDrop>
      </template>,
    )
    const zone = new FileDropHarness()
    dragText(zone.element, 'dragenter')
    const over = dragText(zone.element, 'dragover')
    await settled()
    await zone.read('isDragging').should.be.false()
    // no drop of text
    await the(over.defaultPrevented).should.be.false()
    assert.verifySteps([])
    await a11yAudit()
  })

  test('a pick gives the files, and the same file can be picked again', async function (assert) {
    const take = (files: File[]) => assert.step(names(files))
    await render(
      <template>
        <FileDrop @accept=".mkv" @onFiles={{take}}>Zone</FileDrop>
      </template>,
    )
    const zone = new FileDropHarness()
    await zone.pick([movie])
    // the input is cleared
    await the(zone.input.value).should.equal('')
    await zone.pick([movie])
    assert.verifySteps(['movie.MKV', 'movie.MKV'])
    await a11yAudit()
  })

  test('@disabled takes no files', async function (assert) {
    class State {
      @tracked disabled = true
    }
    const state = new State()
    const take = (files: File[]) => assert.step(names(files))
    await render(
      <template>
        <FileDrop @disabled={{state.disabled}} @onFiles={{take}}>Zone</FileDrop>
      </template>,
    )
    const zone = new FileDropHarness()
    await zone.read('isDisabled').should.be.true()
    await zone.attributeOf('element', 'data-disabled').should.not.be.null()
    // it allows no drop
    await the(await zone.drag([video])).should.be.false()
    await zone.read('isDragging').should.be.false()
    // a drop is still kept from the tab
    await the(await zone.drop([video])).should.be.true()
    assert.verifySteps([])
    state.disabled = false
    await rerender()
    await zone.drop([video])
    assert.verifySteps(['clip.webm'])
    await a11yAudit()
  })

  test('RTL: the hidden input stays inside the zone, and a drop or a pick works the same', async function (assert) {
    const take = (files: File[]) => assert.step(names(files))
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <FileDrop @accept="video/*" @onFiles={{take}} style="display: block; width: 240px">
            أفلت مقطع فيديو هنا
          </FileDrop>
        </DirectionProvider>
      </template>,
    )
    const zone = new FileDropHarness()
    await zone.styleOf('element', 'direction').should.equal('rtl')
    const outer = zone.element.getBoundingClientRect()
    const input = zone.input.getBoundingClientRect()
    // the visually hidden input sits inside the zone, not off its left
    await the(input.left >= outer.left - 1 && input.right <= outer.right + 1).should.be.true()
    // its text still names the input
    await zone.read('text').should.equal('أفلت مقطع فيديو هنا')
    await tab()
    await zone.read('isFocused').should.be.true()
    await zone.drop([video, notes])
    await zone.pick([video])
    assert.verifySteps(['clip.webm', 'clip.webm'])
    await a11yAudit()
  })

  test('accepts() and filesFrom() read an accept list as the file input does', async function () {
    await the(accepts(video, undefined)).should.be.true()
    await the(accepts(video, 'video/*')).should.be.true()
    // extensions match in any case
    await the(accepts(movie, ' .mkv , image/png')).should.be.true()
    await the(accepts(notes, 'video/webm,.mkv')).should.be.false()
    await the(accepts(notes, 'text/plain')).should.be.true()
    await the(filesFrom(null, undefined, true)).should.eql([])
  })

  module('DocumentFileDrop', function () {
    test('a drop anywhere on the page gives the files, and isDragging shows the drag', async function (assert) {
      const take = (files: File[]) => assert.step(names(files))
      await render(
        <template>
          <DocumentFileDrop @accept="video/*" @onFiles={{take}} as |page|>
            <p data-test-state>{{if page.isDragging "dragging" "idle"}}</p>
          </DocumentFileDrop>
        </template>,
      )
      await the(await dragFilesOver(document.body, [video])).should.be.true()
      await new FixtureHarness('state').textOf().should.equal('dragging')
      await dragFilesAway(document.body)
      await new FixtureHarness('state').textOf().should.equal('idle')
      // kept from the tab
      await the(await dropFiles(document.body, [notes, video])).should.be.true()
      // a drop that matches nothing too
      await the(await dropFiles(document.body, [notes])).should.be.true()
      assert.verifySteps(['clip.webm'])
      await a11yAudit()
    })

    test('a drop on a FileDrop goes only to the FileDrop', async function (assert) {
      const page = (files: File[]) => assert.step(`page ${names(files)}`)
      const zone = (files: File[]) => assert.step(`zone ${names(files)}`)
      await render(
        <template>
          <DocumentFileDrop @onFiles={{page}} />
          <FileDrop @onFiles={{zone}}>Zone</FileDrop>
        </template>,
      )
      await new FileDropHarness().drop([video])
      await dropFiles(document.body, [video])
      assert.verifySteps(['zone clip.webm', 'page clip.webm'])
      await a11yAudit()
    })

    test('it stops listening when it leaves the page', async function (assert) {
      class State {
        @tracked shown = true
      }
      const state = new State()
      const take = (files: File[]) => assert.step(names(files))
      await render(
        <template>
          {{#if state.shown}}
            <DocumentFileDrop @onFiles={{take}} />
          {{/if}}
        </template>,
      )
      state.shown = false
      await rerender()
      await the(await dropFiles(document.body, [video])).should.be.false()
      assert.verifySteps([])
      await a11yAudit()
    })
  })
})
