import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Upload } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { DocumentFileDrop, FileDrop, Icon } from '@ember-joinery/ember'
import {
  DocumentFileDropHarness,
  FileDropHarness,
  IconHarness,
  dropFiles,
  tab,
  the,
} from '@ember-joinery/test-support'

/** A colour as the browser resolves it, for comparing with a token. */
function resolved(color: string): string {
  const probe = document.createElement('span')
  probe.style.color = color
  getRootElement().append(probe)
  const value = getComputedStyle(probe).color
  probe.remove()
  return value
}

/** Waits for the zone's colour transitions (`transition-colors`) to end. */
async function transitioned(element: Element): Promise<void> {
  await Promise.all(element.getAnimations().map(animation => animation.finished))
}

const photo = new File(['photo'], 'photo.png', { type: 'image/png' })
const names = (files: File[]) => files.map(file => file.name).join(', ')

module('Integration | components | file-drop', function (hooks) {
  setupRenderingTest(hooks)

  test('a dashed drop zone, which turns --primary while files are dragged over it', async function (assert) {
    const take = (files: File[]) => assert.step(names(files))
    await render(
      <template>
        <FileDrop @name="photos" @accept="image/*" @onFiles={{take}} as |zone|>
          {{if zone.isDragging "Drop to upload" "Drag a photo here, or click to choose"}}
        </FileDrop>
      </template>,
    )
    const zone = new FileDropHarness('photos')
    await zone.tagNameOf().should.equal('label')
    await zone.classesOf().should.include('jn-file-drop')
    await zone.attributeOf('element', 'data-slot').should.equal('file-drop')
    const idle = getComputedStyle(zone.element)
    await the(idle.borderTopStyle).should.equal('dashed')
    await the(idle.borderTopWidth).should.equal('1px')
    await the(idle.borderTopColor).should.equal(resolved('var(--input)'))
    // rounded-lg
    await the(idle.borderTopLeftRadius).should.equal('10px')
    // p-6
    await the(idle.paddingTop).should.equal('24px')
    await the(idle.color).should.equal(resolved('var(--muted-foreground)'))
    await the(idle.cursor).should.equal('pointer')
    await zone.read('text').should.equal('Drag a photo here, or click to choose')

    await zone.drag([photo])
    await zone.read('isDragging').should.be.true()
    await zone.read('text').should.equal('Drop to upload')
    await transitioned(zone.element)
    await zone.styleOf('element', 'border-top-color').should.equal(resolved('var(--primary)'))
    await zone.drop([photo])
    await zone.read('isDragging').should.be.false()
    assert.verifySteps(['photo.png'])
    await a11yAudit()
  })

  test('Tab reaches its input, which shows the ring on the zone; a disabled zone dims', async function () {
    const noop = () => {}
    await render(
      <template>
        <FileDrop @name="on" @onFiles={{noop}}>Choose a file</FileDrop>
        <FileDrop @name="off" @disabled={{true}} @onFiles={{noop}}>Choose a file</FileDrop>
      </template>,
    )
    const on = new FileDropHarness('on')
    await tab()
    await on.read('isFocused').should.be.true()
    await transitioned(on.element)
    const focused = getComputedStyle(on.element)
    // has-[:focus-visible]:ring-3
    await the(focused.boxShadow).should.not.equal('none')
    await the(focused.borderTopColor).should.equal(resolved('var(--ring)'))
    const off = new FileDropHarness('off')
    await off.read('isDisabled').should.be.true()
    await off.styleOf('element', 'opacity').should.equal('0.5')
    await a11yAudit()
  })

  test('RTL: the zone and the overlay keep their content centred, right to left', async function () {
    const noop = () => {}
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 320px">
            <FileDrop @onFiles={{noop}}>
              <Icon @icon={{Upload}} />
              اسحب صورة إلى هنا، أو انقر للاختيار
            </FileDrop>
          </div>
          <DocumentFileDrop @onFiles={{noop}}>
            <Icon @icon={{Upload}} />
            أفلت الملفات في أي مكان
          </DocumentFileDrop>
        </DirectionProvider>
      </template>,
    )
    const zone = new FileDropHarness()
    await zone.styleOf('element', 'direction').should.equal('rtl')
    const box = zone.element.getBoundingClientRect()
    const icon = zone.find(IconHarness).element.getBoundingClientRect()
    // the icon is centred
    await the(
      Math.abs(icon.left + icon.width / 2 - (box.left + box.width / 2)) < 1,
    ).should.be.true()
    // nothing overflows it
    await the(zone.element.scrollWidth <= zone.element.clientWidth).should.be.true()
    const input = zone.input.getBoundingClientRect()
    // its input stays inside it
    await the(input.left >= box.left && input.right <= box.right).should.be.true()

    const overlay = new DocumentFileDropHarness()
    await overlay.drag([photo])
    await overlay.read('isShown').should.be.true()
    await overlay.read('text').should.equal('أفلت الملفات في أي مكان')
    const cover = getComputedStyle(overlay.element)
    await the(cover.position).should.equal('fixed')
    // inset-0 covers the page from either side
    await the([cover.left, cover.right, cover.top, cover.bottom]).should.eql([
      '0px',
      '0px',
      '0px',
      '0px',
    ])
    // its content centred
    await the(cover.justifyContent).should.equal('center')
    await a11yAudit()
    await overlay.leave()
  })

  test('DocumentFileDrop covers the page while files are dragged over it', async function (assert) {
    const page = (files: File[]) => assert.step(`page ${names(files)}`)
    const zone = (files: File[]) => assert.step(`zone ${names(files)}`)
    await render(
      <template>
        <DocumentFileDrop @onFiles={{page}} />
        <DocumentFileDrop @name="custom" @accept="image/*" @onFiles={{page}}>
          <span>Drop your photos</span>
        </DocumentFileDrop>
        <FileDrop @onFiles={{zone}}>Zone</FileDrop>
      </template>,
    )
    const overlay = new DocumentFileDropHarness()
    await overlay.read('isShown').should.be.false()
    await overlay.drag([photo])
    await overlay.read('isShown').should.be.true()
    await overlay.read('text').should.equal('Drop files anywhere')
    await the(new DocumentFileDropHarness('custom').text).should.equal('Drop your photos')
    const style = getComputedStyle(overlay.element)
    await the(style.position).should.equal('fixed')
    // the pointer goes through to the page
    await the(style.pointerEvents).should.equal('none')
    await a11yAudit()

    await overlay.leave()
    await overlay.read('isShown').should.be.false()
    await new FileDropHarness().drop([photo])
    await the(await dropFiles(document.body, [photo])).should.be.true()
    assert.verifySteps(
      ['zone photo.png', 'page photo.png'],
      'the first DocumentFileDrop takes a page drop, and the next leaves it',
    )
    await a11yAudit()
  })
})
