import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { rendering } from 'test-app/tests/helpers/rendering'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileText, RefreshCw, X } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import {
  Attachment,
  AttachmentGroup,
  Dialog,
  Icon,
  Spinner,
  type AttachmentOrientation,
  type AttachmentSize,
  type AttachmentState,
} from '@ember-joinery/ember'
import {
  AttachmentGroupHarness,
  AttachmentHarness,
  ButtonHarness,
  DialogHarness,
  tab,
  the,
} from '@ember-joinery/test-support'
import { IconAttachmentHarness } from 'test-app/tests/helpers/harnesses/components/attachment'

// A 1×1 grey PNG, so an image renders without the network.
const IMAGE =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg=='

const STATES: AttachmentState[] = ['idle', 'uploading', 'processing', 'error', 'done']
const SIZES: AttachmentSize[] = ['default', 'sm', 'xs']

/**
 * The audits, but for an errored attachment's text: upstream draws its description
 * `--destructive` at 80%, and its media's icon `--destructive` on its own 10% tint, under the
 * 4.5:1 WCAG AA asks of small text (the Attachment page's Accessibility notes say so). One audit
 * runs every other rule on them; the other checks the contrast of everything else.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_ERROR_TEXT = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="attachment"][data-state="error"] [data-slot="attachment-description"]']],
}

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** How much the test container scales what it shows: on-screen lengths are this times CSS ones. */
const scaleOf = (element: HTMLElement) =>
  element.getBoundingClientRect().width / element.offsetWidth

/** The element on screen at the middle of `element`, as a pointer there would hit. */
function hitAt(element: Element): Element | null {
  const box = element.getBoundingClientRect()
  return document.elementFromPoint(box.left + box.width / 2, box.top + box.height / 2)
}

module('Integration | components | attachment', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Attachment @name="report" as |at|>
          <at.Media><Icon @icon={{FileText}} /></at.Media>
          <at.Content>
            <at.Title>sales-dashboard.pdf</at.Title>
            <at.Description>PDF · 2.4 MB</at.Description>
          </at.Content>
          <at.Actions>
            <at.Action aria-label="Remove sales-dashboard.pdf"><Icon @icon={{X}} /></at.Action>
          </at.Actions>
          <at.Trigger aria-label="Open sales-dashboard.pdf" />
        </Attachment>
      </template>,
    )
    const attachment = new AttachmentHarness('report')
    await attachment.tagNameOf().should.equal('div')
    await attachment.classesOf().should.include('jn-attachment')
    // the marker its parts look for
    await attachment.classesOf().should.include('group/attachment')
    await attachment.classesOf().should.include('jn-attachment-size-default')
    await attachment.classesOf().should.include('jn-attachment-orientation-horizontal')
    await attachment.attributeOf('element', 'data-slot').should.equal('attachment')
    // upstream's default
    await attachment.attributeOf('element', 'data-state').should.equal('done')
    await attachment.attributeOf('element', 'data-size').should.equal('default')
    await attachment.attributeOf('element', 'data-orientation').should.equal('horizontal')
    // a layout, with no role of its own
    await attachment.attributeOf('element', 'role').should.be.null()
    await attachment.tagNameOf('media').should.equal('div')
    await attachment.classesOf('media').should.include('jn-attachment-media')
    await attachment.classesOf('media').should.include('jn-attachment-media-variant-icon')
    await attachment.attributeOf('media', 'data-slot').should.equal('attachment-media')
    await attachment.attributeOf('media', 'data-variant').should.equal('icon')
    await attachment.classesOf('content').should.include('jn-attachment-content')
    await attachment.attributeOf('content', 'data-slot').should.equal('attachment-content')
    await attachment.tagNameOf('titleElement').should.equal('span')
    await attachment.classesOf('titleElement').should.include('jn-attachment-title')
    await attachment.attributeOf('titleElement', 'data-slot').should.equal('attachment-title')
    await attachment.tagNameOf('descriptionElement').should.equal('span')
    await attachment.classesOf('descriptionElement').should.include('jn-attachment-description')
    await attachment
      .attributeOf('descriptionElement', 'data-slot')
      .should.equal('attachment-description')
    await attachment.classesOf('actionsElement').should.include('jn-attachment-actions')
    await attachment.attributeOf('actionsElement', 'data-slot').should.equal('attachment-actions')
    const [remove] = attachment.actions
    await remove!.tagNameOf().should.equal('button')
    await remove!.classesOf().should.include('jn-button')
    await remove!.classesOf().should.include('jn-attachment-action')
    // upstream's default variant
    await remove!.classesOf().should.include('jn-button-variant-ghost')
    // upstream's default size
    await remove!.classesOf().should.include('jn-button-size-icon-xs')
    await remove!.attributeOf('element', 'data-slot').should.equal('attachment-action')
    await remove!.attributeOf('element', 'data-variant').should.equal('ghost')
    await remove!.attributeOf('element', 'data-size').should.equal('icon-xs')
    // as upstream, and Button: it sets none
    await remove!.attributeOf('element', 'type').should.be.null()
    await attachment.tagNameOf('trigger').should.equal('button')
    await attachment.classesOf('trigger').should.include('jn-attachment-trigger')
    await attachment.attributeOf('trigger', 'data-slot').should.equal('attachment-trigger')
    await attachment.attributeOf('trigger', 'type').should.equal('button')
    await attachment.read('title').should.equal('sales-dashboard.pdf')
    await attachment.read('description').should.equal('PDF · 2.4 MB')
    await attachment.read('mediaVariant').should.equal('icon')
    await attachment.read('actionLabels').should.eql(['Remove sales-dashboard.pdf'])
    await attachment.read('triggerLabel').should.equal('Open sales-dashboard.pdf')
    await attachment.read('hasTrigger').should.be.true()
    await attachment.read('isBusy').should.be.false()
    await a11yAudit()
  })

  test('every size renders its classes, and the style sheet sizes each', async function () {
    await render(
      <template>
        <div style="width: 384px; display: flex; flex-direction: column; gap: 12px">
          {{#each SIZES as |size|}}
            <Attachment @size={{size}} @name={{size}} style="width: 100%" as |at|>
              <at.Media><Icon @icon={{FileText}} /></at.Media>
              <at.Content>
                <at.Title>The {{size}} attachment</at.Title>
                <at.Description>PDF · 2.4 MB</at.Description>
              </at.Content>
            </Attachment>
          {{/each}}
        </div>
      </template>,
    )
    const styles = (size: string) => {
      const attachment = new IconAttachmentHarness(size)
      return {
        root: getComputedStyle(attachment.element),
        media: getComputedStyle(attachment.media),
        icon: getComputedStyle(attachment.mediaIcon),
      }
    }
    for (const size of SIZES) {
      const attachment = new AttachmentHarness(size)
      await attachment.read('size').should.equal(size)
      await attachment.classesOf().should.include(`jn-attachment-size-${size}`)
    }
    // Nova: rounded-xl, w-10 media with a size-4 icon, gap-2 and p-2, text-sm.
    const standard = styles('default')
    await the(standard.root.display).should.equal('flex')
    // horizontal: items-center
    await the(standard.root.alignItems).should.equal('center')
    // border
    await the(standard.root.borderTopWidth).should.equal('1px')
    // done: a solid border
    await the(standard.root.borderTopStyle).should.equal('solid')
    // rounded-xl
    await the(standard.root.borderTopLeftRadius).should.equal('14px')
    // gap-2
    await the(standard.root.columnGap).should.equal('8px')
    // has media: p-2
    await the(standard.root.paddingTop).should.equal('8px')
    // text-sm
    await the(standard.root.fontSize).should.equal('14px')
    // w-10
    await the(standard.media.width).should.equal('40px')
    // aspect-square
    await the(standard.media.height).should.equal('40px')
    // rounded-lg
    await the(standard.media.borderTopLeftRadius).should.equal('10px')
    // size-4
    await the(standard.icon.width).should.equal('16px')
    // w-8
    await the(styles('sm').media.width).should.equal('32px')
    // text-xs
    await the(styles('sm').root.fontSize).should.equal('12px')
    // gap-2.5
    await the(styles('sm').root.columnGap).should.equal('10px')
    // w-7
    await the(styles('xs').media.width).should.equal('28px')
    // rounded-md
    await the(styles('xs').media.borderTopLeftRadius).should.equal('8px')
    // size-3.5
    await the(styles('xs').icon.width).should.equal('14px')
    // rounded-lg
    await the(styles('xs').root.borderTopLeftRadius).should.equal('10px')

    const title = getComputedStyle(new AttachmentHarness('default').titleElement)
    // font-medium
    await the(title.fontWeight).should.equal('500')
    // truncate
    await the(title.textOverflow).should.equal('ellipsis')
    await the(title.whiteSpace).should.equal('nowrap')
    const description = getComputedStyle(new AttachmentHarness('default').descriptionElement)
    // text-xs
    await the(description.fontSize).should.equal('12px')
    // mt-0.5
    await the(description.marginTop).should.equal('2px')
    // text-muted-foreground
    await the(description.color).should.not.equal(title.color)
    await a11yAudit()
  })

  test('a vertical attachment stacks its media on top, and its actions over the corner', async function () {
    await render(
      <template>
        <Attachment @orientation="vertical" @name="image" as |at|>
          <at.Media @variant="image"><img src={{IMAGE}} alt="Workspace" /></at.Media>
          <at.Content>
            <at.Title>workspace.png</at.Title>
            <at.Description>PNG · 820 KB</at.Description>
          </at.Content>
          <at.Actions>
            <at.Action aria-label="Remove workspace.png"><Icon @icon={{X}} /></at.Action>
          </at.Actions>
        </Attachment>
        <Attachment @orientation="vertical" @name="bare" as |at|>
          <at.Media @variant="image"><img src={{IMAGE}} alt="Desk" /></at.Media>
        </Attachment>
      </template>,
    )
    const image = new AttachmentHarness('image')
    await image.read('orientation').should.equal('vertical')
    await image.read('mediaVariant').should.equal('image')
    await image.read('imageAlt').should.equal('Workspace')
    const root = getComputedStyle(image.element)
    // flex-col
    await the(root.flexDirection).should.equal('column')
    // with content: w-30
    await the(root.width).should.equal('120px')
    // media alone: w-24
    await the(getComputedStyle(new AttachmentHarness('bare').element).width).should.equal('96px')
    const media = image.media.getBoundingClientRect()
    const content = image.content.getBoundingClientRect()
    // the media is above the content
    await the(media.bottom <= content.top + 1).should.be.true()
    const photo = getComputedStyle(image.image!)
    // object-cover
    await the(photo.objectFit).should.equal('cover')
    // aspect-square
    await the(px(photo.width)).should.equal(px(photo.height))

    const actions = getComputedStyle(image.actionsElement)
    await the(actions.position).should.equal('absolute')
    // top-3
    await the(actions.top).should.equal('12px')
    // end-3
    await the(actions.insetInlineEnd).should.equal('12px')
    // above a trigger
    await the(actions.zIndex).should.equal('20')
    await a11yAudit()
  })

  test('each state renders, and the style sheet shows it', async function () {
    await render(
      <template>
        <div style="width: 384px; display: flex; flex-direction: column; gap: 8px">
          {{#each STATES as |state|}}
            <Attachment @state={{state}} @name={{state}} style="width: 100%" as |at|>
              <at.Media><Icon @icon={{FileText}} /></at.Media>
              <at.Content>
                <at.Title>{{state}}.pdf</at.Title>
                <at.Description>The {{state}} state</at.Description>
              </at.Content>
            </Attachment>
          {{/each}}
          <Attachment @state="uploading" @orientation="vertical" @name="image-uploading" as |at|>
            <at.Media @variant="image"><img src={{IMAGE}} alt="Uploading" /></at.Media>
          </Attachment>
          <Attachment @orientation="vertical" @name="image-done" as |at|>
            <at.Media @variant="image"><img src={{IMAGE}} alt="Done" /></at.Media>
          </Attachment>
        </div>
      </template>,
    )
    const root = (name: string) => getComputedStyle(new AttachmentHarness(name).element)
    const title = (name: string) => getComputedStyle(new AttachmentHarness(name).titleElement)
    for (const state of STATES) {
      await new AttachmentHarness(state).read('state').should.equal(state)
    }
    // idle: border-dashed
    await the(root('idle').borderTopStyle).should.equal('dashed')
    await the(root('done').borderTopStyle).should.equal('solid')
    // error: border-destructive/30
    await the(root('error').borderTopColor).should.not.equal(root('done').borderTopColor)
    const errorMedia = getComputedStyle(new AttachmentHarness('error').media)
    const doneMedia = getComputedStyle(new AttachmentHarness('done').media)
    // bg-destructive/10
    await the(errorMedia.backgroundColor).should.not.equal(doneMedia.backgroundColor)
    // text-destructive
    await the(errorMedia.color).should.not.equal(doneMedia.color)
    // text-destructive/80
    await the(
      getComputedStyle(new AttachmentHarness('error').descriptionElement).color,
    ).should.not.equal(getComputedStyle(new AttachmentHarness('done').descriptionElement).color)
    for (const busy of ['uploading', 'processing']) {
      await new AttachmentHarness(busy).read('isBusy').should.be.true()
      // ${busy}: the title shimmers
      await the(title(busy).animationName).should.equal('tw-shimmer')
    }
    for (const still of ['idle', 'error', 'done']) {
      await new AttachmentHarness(still).read('isBusy').should.be.false()
      // ${still}: no shimmer
      await the(title(still).animationName).should.equal('none')
    }
    await new AttachmentHarness('error').read('isError').should.be.true()
    const opacity = (name: string) => getComputedStyle(new AttachmentHarness(name).media).opacity
    // an uploading image is dimmed
    await the(opacity('image-uploading')).should.equal('0.6')
    await the(opacity('image-done')).should.equal('1')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_ERROR_TEXT, { runOnly: ['color-contrast'] })
  })

  test('@state, @size and @orientation update in place', async function () {
    class State {
      @tracked state: AttachmentState = 'uploading'
      @tracked size: AttachmentSize = 'default'
      @tracked orientation: AttachmentOrientation = 'horizontal'
    }
    const current = new State()
    await render(
      <template>
        <Attachment
          @state={{current.state}}
          @size={{current.size}}
          @orientation={{current.orientation}}
          as |at|
        >
          <at.Media><Spinner /></at.Media>
          <at.Content><at.Title>design-system.zip</at.Title></at.Content>
        </Attachment>
      </template>,
    )
    const attachment = new AttachmentHarness()
    await attachment.read('state').should.equal('uploading')
    current.state = 'done'
    current.size = 'xs'
    current.orientation = 'vertical'
    await settled()
    await attachment.read('state').should.equal('done')
    await attachment.read('size').should.equal('xs')
    await attachment.read('orientation').should.equal('vertical')
    await attachment.classesOf().should.include('jn-attachment-size-xs')
    await attachment.classesOf().should.include('jn-attachment-orientation-vertical')
    await attachment.classesOf().should.not.include('jn-attachment-size-default')
    await a11yAudit()
  })

  test('actions are Buttons: they take a variant and size, and a click', async function (assert) {
    let retried = 0
    const retry = () => retried++
    await render(
      <template>
        <Attachment @state="error" as |at|>
          <at.Media><Icon @icon={{FileText}} /></at.Media>
          <at.Content>
            <at.Title>financial-model.xlsx</at.Title>
            <at.Description>Upload failed. Try again.</at.Description>
          </at.Content>
          <at.Actions>
            <at.Action aria-label="Retry upload" {{on "click" retry}}>
              <Icon @icon={{RefreshCw}} />
            </at.Action>
            <at.Action
              @variant="secondary"
              @size="icon-sm"
              @name="remove"
              type="button"
              aria-label="Remove financial-model.xlsx"
            ><Icon @icon={{X}} /></at.Action>
          </at.Actions>
        </Attachment>
      </template>,
    )
    const attachment = new AttachmentHarness()
    await attachment
      .read('actionLabels')
      .should.eql(['Retry upload', 'Remove financial-model.xlsx'])
    await attachment.action('Retry upload').click()
    await the(retried).should.equal(1)
    const remove = new ButtonHarness('remove')
    await remove.read('variant').should.equal('secondary')
    await remove.read('size').should.equal('icon-sm')
    await remove.attributeOf('element', 'type').should.equal('button')
    // icon-sm: size-7
    await the(getComputedStyle(remove.element).width).should.equal('28px')
    // icon-xs: size-6
    await the(getComputedStyle(attachment.action('Retry upload').element).width).should.equal(
      '24px',
    )
    assert.throws(() => attachment.action('Download'), /no action "Download"/)
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_ERROR_TEXT, { runOnly: ['color-contrast'] })
  })

  test('the trigger covers the card, below its actions: both stay clickable', async function () {
    let opened = 0
    let removed = 0
    const open = () => opened++
    const remove = () => removed++
    await render(
      <template>
        <div style="width: 384px">
          <Attachment style="width: 100%" as |at|>
            <at.Media><Icon @icon={{FileText}} /></at.Media>
            <at.Content>
              <at.Title>research-summary.pdf</at.Title>
              <at.Description>Open preview dialog</at.Description>
            </at.Content>
            <at.Actions>
              <at.Action aria-label="Remove research-summary.pdf" {{on "click" remove}}>
                <Icon @icon={{X}} />
              </at.Action>
            </at.Actions>
            <at.Trigger aria-label="Preview research-summary.pdf" {{on "click" open}} />
          </Attachment>
        </div>
      </template>,
    )
    const attachment = new AttachmentHarness()
    const trigger = getComputedStyle(attachment.trigger)
    // absolute inset-0
    await the(trigger.position).should.equal('absolute')
    // z-10, below the actions
    await the(trigger.zIndex).should.equal('10')
    // it fills the card across
    await the(attachment.trigger.offsetWidth).should.equal(attachment.element.clientWidth)
    // and down
    await the(attachment.trigger.offsetHeight).should.equal(attachment.element.clientHeight)
    // a press on the title opens it
    await the(hitAt(attachment.titleElement)).should.equal(attachment.trigger)
    const action = attachment.action('Remove research-summary.pdf').element
    // a press on an action hits the action
    await the(action.contains(hitAt(action))).should.be.true()

    await attachment.open()
    await the(opened).should.equal(1)
    await attachment.action('Remove research-summary.pdf').click()
    await the(removed).should.equal(1)
    // the action does not open it
    await the(opened).should.equal(1)
    await a11yAudit()
  })

  test('keyboard: Tab reaches each action, then the trigger, and Enter presses it', async function () {
    let opened = 0
    const open = () => opened++
    await render(
      <template>
        <Attachment as |at|>
          <at.Media><Icon @icon={{FileText}} /></at.Media>
          <at.Content><at.Title>research-summary.pdf</at.Title></at.Content>
          <at.Actions>
            <at.Action aria-label="Copy link"><Icon @icon={{FileText}} /></at.Action>
            <at.Action aria-label="Remove research-summary.pdf"><Icon @icon={{X}} /></at.Action>
          </at.Actions>
          <at.Trigger aria-label="Preview research-summary.pdf" {{on "click" open}} />
        </Attachment>
      </template>,
    )
    const attachment = new AttachmentHarness()
    const [copy, remove] = attachment.actions
    await tab()
    await copy!.isFocusedAt().should.be.true()
    await tab()
    await remove!.isFocusedAt().should.be.true()
    await tab()
    // the trigger, last
    await attachment.isFocusedAt('trigger').should.be.true()
    // focus-within: the card shows a ring
    await the(getComputedStyle(attachment.element).boxShadow).should.not.equal('none')
    // A native <button>: the browser presses it on Enter and Space, which a test can't send.
    await attachment.tagNameOf('trigger').should.equal('button')
    await attachment.open()
    await the(opened).should.equal(1)
    await a11yAudit()
  })

  test('the trigger as a link, and as a dialog trigger', async function () {
    await render(
      <template>
        <Attachment @orientation="vertical" @name="link" as |at|>
          <at.Media @variant="image"><img src={{IMAGE}} alt="Workspace" /></at.Media>
          <at.Trigger
            @as="a"
            href="#workspace"
            target="_blank"
            rel="noreferrer"
            aria-label="Open workspace.png"
          />
        </Attachment>
        <Dialog @name="preview" as |d|>
          <Attachment @name="dialog" as |at|>
            <at.Media><Icon @icon={{FileText}} /></at.Media>
            <at.Content><at.Title>research-summary.pdf</at.Title></at.Content>
            <at.Trigger aria-label="Preview research-summary.pdf" {{d.trigger}} />
          </Attachment>
          <d.Content>
            <d.Header>
              <d.Title>research-summary.pdf</d.Title>
              <d.Description>A preview of the file.</d.Description>
            </d.Header>
          </d.Content>
        </Dialog>
      </template>,
    )
    const link = new AttachmentHarness('link')
    await link.tagNameOf('trigger').should.equal('a')
    await link.attributeOf('trigger', 'type').should.be.null()
    await link.read('href').should.equal('#workspace')
    await link.read('triggerLabel').should.equal('Open workspace.png')

    const withDialog = new AttachmentHarness('dialog')
    const dialog = new DialogHarness('preview')
    await withDialog.attributeOf('trigger', 'aria-haspopup').should.equal('dialog')
    await dialog.read('isOpen').should.be.false()
    await withDialog.open()
    // the trigger opens the dialog
    await dialog.read('isOpen').should.be.true()
    await dialog.close()
    // focus goes back to the card
    await withDialog.isFocusedAt('trigger').should.be.true()
    await a11yAudit()
  })

  test('the modifiers render what the components do', async function () {
    await render(
      <template>
        <Attachment @name="components" as |at|>
          <at.Media @variant="image"><img src={{IMAGE}} alt="Workspace" /></at.Media>
          <at.Content><at.Title>a</at.Title><at.Description>b</at.Description></at.Content>
          <at.Actions><at.Action aria-label="Remove">x</at.Action></at.Actions>
          <at.Trigger aria-label="Open" />
        </Attachment>
        <Attachment @name="modifiers" as |at|>
          <figure {{at.media variant="image"}}><img src={{IMAGE}} alt="Workspace" /></figure>
          <div {{at.content}}><b {{at.title}}>a</b><i {{at.description}}>b</i></div>
          <div {{at.actions}}><button
              type="button"
              {{at.action}}
              aria-label="Remove"
            >x</button></div>
          <a href="#open" {{at.trigger}} aria-label="Open"></a>
        </Attachment>
      </template>,
    )
    const components = new AttachmentHarness('components')
    const modifiers = new AttachmentHarness('modifiers')
    // Before 7.1, Ember gives a part rendered through `As` `ember-view` too; rendering() leaves
    // that out.
    const describe = (element: HTMLElement) => ({
      classes: rendering(element).classes,
      slot: element.getAttribute('data-slot'),
      part: element.getAttribute('data-test-jn-part'),
      variant: element.getAttribute('data-variant'),
      size: element.getAttribute('data-size'),
    })
    for (const read of [
      (h: AttachmentHarness) => h.media,
      (h: AttachmentHarness) => h.content,
      (h: AttachmentHarness) => h.titleElement,
      (h: AttachmentHarness) => h.descriptionElement,
      (h: AttachmentHarness) => h.actionsElement,
      (h: AttachmentHarness) => h.actions[0]!.element,
      (h: AttachmentHarness) => h.trigger,
    ]) {
      await the(describe(read(modifiers))).should.eql(describe(read(components)))
    }
    await modifiers.read('title').should.equal('a')
    await modifiers.read('actionLabels').should.eql(['Remove'])
    await a11yAudit()
  })

  test('every part takes @as', async function () {
    await render(
      <template>
        <ul>
          <Attachment @as="li" as |at|>
            <at.Media @as="figure"><Icon @icon={{FileText}} /></at.Media>
            <at.Content @as="section">
              <at.Title @as="strong">notes.txt</at.Title>
              <at.Description @as="small">TXT · 1 KB</at.Description>
            </at.Content>
            <at.Actions @as="span">
              <at.Action @as="a" href="#download" aria-label="Download">d</at.Action>
            </at.Actions>
          </Attachment>
        </ul>
      </template>,
    )
    const attachment = new AttachmentHarness()
    await attachment.tagNameOf().should.equal('li')
    await attachment.tagNameOf('media').should.equal('figure')
    await attachment.tagNameOf('content').should.equal('section')
    await attachment.tagNameOf('titleElement').should.equal('strong')
    await attachment.tagNameOf('descriptionElement').should.equal('small')
    await attachment.tagNameOf('actionsElement').should.equal('span')
    await attachment.actions[0]!.tagNameOf().should.equal('a')
    await attachment.actions[0]!.attributeOf('element', 'href').should.equal('#download')
    await a11yAudit()
  })

  test('a group lays attachments out in a row that scrolls across and snaps', async function () {
    const NAMES = ['briefing-notes.pdf', 'workspace.png', 'customers.csv', 'renderer.tsx']
    await render(
      <template>
        <div style="width: 384px">
          <AttachmentGroup style="width: 100%">
            {{#each NAMES as |name|}}
              <Attachment style="width: 256px" as |at|>
                <at.Media><Icon @icon={{FileText}} /></at.Media>
                <at.Content><at.Title>{{name}}</at.Title></at.Content>
                <at.Actions>
                  <at.Action aria-label="Remove {{name}}"><Icon @icon={{X}} /></at.Action>
                </at.Actions>
              </Attachment>
            {{/each}}
          </AttachmentGroup>
        </div>
      </template>,
    )
    const group = new AttachmentGroupHarness()
    await group.classesOf().should.include('jn-attachment-group')
    await group.attributeOf('element', 'data-slot').should.equal('attachment-group')
    await group.read('titles').should.eql(NAMES)
    const style = getComputedStyle(group.element)
    await the(style.display).should.equal('flex')
    // overflow-x-auto
    await the(style.overflowX).should.equal('auto')
    // snap-x snap-mandatory
    await the(style.scrollSnapType).should.equal('x mandatory')
    // scrollbar-none
    await the(style.scrollbarWidth).should.equal('none')
    await the(style.overscrollBehaviorX).should.equal('contain')
    // gap-3
    await the(style.columnGap).should.equal('12px')
    const [first] = group.attachments
    const item = getComputedStyle(first!.element)
    // flex-none
    await the(item.flexShrink).should.equal('0')
    // snap-start
    await the(item.scrollSnapAlign).should.equal('start')
    // its own width: it does not shrink
    await the(item.width).should.equal('256px')
    await group.read('isScrollable').should.be.true()
    await group.read('scrollOffset').should.equal(0)

    // Tabbing to an attachment out of sight scrolls the row to it.
    const last = group.attachments.at(-1)!
    await last.actions[0]!.focus()
    await settled()
    // the row scrolled to the focused action
    await the(group.scrollOffset > 0).should.be.true()
    await a11yAudit()
  })

  test('RTL: the media sits on the right, and a vertical card has its actions at the top left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 384px; display: flex; flex-direction: column; gap: 12px">
            <Attachment @name="row" style="width: 100%" as |at|>
              <at.Media><Icon @icon={{FileText}} /></at.Media>
              <at.Content><at.Title>تقرير-المبيعات.pdf</at.Title></at.Content>
              <at.Actions>
                <at.Action aria-label="إزالة"><Icon @icon={{X}} /></at.Action>
              </at.Actions>
            </Attachment>
            <Attachment @orientation="vertical" @name="card" as |at|>
              <at.Media @variant="image"><img src={{IMAGE}} alt="مساحة العمل" /></at.Media>
              <at.Actions>
                <at.Action aria-label="إزالة الصورة"><Icon @icon={{X}} /></at.Action>
              </at.Actions>
            </Attachment>
          </div>
        </DirectionProvider>
      </template>,
    )
    const row = new AttachmentHarness('row')
    const media = row.media.getBoundingClientRect()
    const content = row.content.getBoundingClientRect()
    const actions = row.actionsElement.getBoundingClientRect()
    // the media is right of the content
    await the(media.left > content.right - 1).should.be.true()
    // the actions are left of the content
    await the(actions.right < content.left + 1).should.be.true()

    const card = new AttachmentHarness('card')
    const box = card.element.getBoundingClientRect()
    const corner = card.actionsElement.getBoundingClientRect()
    // end-3 from the padding box, inside its 1px border.
    // end-3: the actions at the top left
    await the(Math.abs(corner.left - box.left - 13 * scaleOf(card.element)) < 0.6).should.be.true()
    await a11yAudit()
  })

  test('the harness throws for a missing part, and reads what is absent as empty', async function (assert) {
    await render(
      <template>
        <Attachment @name="bare" as |at|>
          <at.Content><at.Title>bare.txt</at.Title></at.Content>
        </Attachment>
      </template>,
    )
    const bare = new AttachmentHarness('bare')
    await bare.read('description').should.equal('')
    await bare.read('mediaVariant').should.be.null()
    await bare.read('image').should.be.null()
    await bare.read('hasTrigger').should.be.false()
    await bare.read('triggerLabel').should.equal('')
    await bare.read('href').should.be.null()
    assert.throws(() => bare.media, /no "media" part/)
    assert.throws(() => bare.trigger, /no "trigger" part/)
    assert.throws(() => new AttachmentGroupHarness().element, /no attachment-group found/)
    await a11yAudit()
  })
})
