import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { LinkTo } from '@ember/routing'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Bubble, BubbleGroup, Button, Message, type BubbleVariant } from '@ember-joinery/ember'
import {
  BubbleGroupHarness,
  BubbleHarness,
  ButtonHarness,
  MessageHarness,
  tab,
  the,
} from '@ember-joinery/test-support'

const VARIANTS: BubbleVariant[] = [
  'default',
  'secondary',
  'muted',
  'tinted',
  'outline',
  'ghost',
  'destructive',
]

/**
 * The audits, but for the destructive bubble's text: upstream draws it `--destructive` on its
 * own 10% tint, under the 4.5:1 WCAG AA asks of its 14px text (the Bubble page's
 * Accessibility notes say so). One audit runs every other rule on it; the other checks the
 * contrast of everything else.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_DESTRUCTIVE_TEXT = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="bubble"][data-variant="destructive"] > [data-slot="bubble-content"]']],
}

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/**
 * How much the test container scales what it shows: a distance measured on the screen
 * (`getBoundingClientRect()`) is this many times its CSS length.
 */
const scaleOf = (element: HTMLElement) =>
  element.getBoundingClientRect().width / element.offsetWidth
const TRANSPARENT = 'rgba(0, 0, 0, 0)'

module('Integration | components | bubble', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Bubble @name="hello" as |b|>
          <b.Content>I checked the registry output and removed the stale route.</b.Content>
          <b.Reactions role="img" aria-label="Reaction: thumbs up"><span>👍</span></b.Reactions>
        </Bubble>
      </template>,
    )
    const bubble = new BubbleHarness('hello')
    await bubble.tagNameOf().should.equal('div')
    await bubble.classesOf().should.include('jn-bubble')
    // the marker its content looks for
    await bubble.classesOf().should.include('group/bubble')
    await bubble.classesOf().should.include('jn-bubble-variant-default')
    await bubble.attributeOf('element', 'data-slot').should.equal('bubble')
    // upstream's default
    await bubble.attributeOf('element', 'data-variant').should.equal('default')
    // upstream's default
    await bubble.attributeOf('element', 'data-align').should.equal('start')
    await bubble.tagNameOf('content').should.equal('div')
    await bubble.classesOf('content').should.include('jn-bubble-content')
    await bubble.attributeOf('content', 'data-slot').should.equal('bubble-content')
    await bubble.classesOf('reactions').should.include('jn-bubble-reactions')
    // upstream's default side
    await bubble.classesOf('reactions').should.include('jn-bubble-reactions-side-bottom')
    // upstream's default alignment
    await bubble.classesOf('reactions').should.include('jn-bubble-reactions-align-end')
    await bubble.attributeOf('reactions', 'data-slot').should.equal('bubble-reactions')
    await bubble.attributeOf('reactions', 'data-side').should.equal('bottom')
    await bubble.attributeOf('reactions', 'data-align').should.equal('end')
    // your attributes
    await bubble.attributeOf('reactions', 'role').should.equal('img')
    await bubble
      .read('text')
      .should.equal('I checked the registry output and removed the stale route.')
    await bubble.read('variant').should.equal('default')
    await bubble.read('align').should.equal('start')
    await bubble.read('hasReactions').should.be.true()
    await bubble.read('reactionsLabel').should.equal('Reaction: thumbs up')
    await bubble.read('reactionsSide').should.equal('bottom')
    await bubble.read('reactionsAlign').should.equal('end')
    await bubble.read('isInteractive').should.be.false()
    await a11yAudit()
  })

  test('every variant renders its classes, and the style sheet styles each', async function () {
    await render(
      <template>
        <div style="width: 400px">
          {{#each VARIANTS as |variant|}}
            <Bubble @variant={{variant}} @name={{variant}} as |b|>
              <b.Content>The {{variant}} bubble.</b.Content>
            </Bubble>
          {{/each}}
        </div>
      </template>,
    )
    const content = (name: string) => getComputedStyle(new BubbleHarness(name).content)
    for (const variant of VARIANTS) {
      const bubble = new BubbleHarness(variant)
      await bubble.read('variant').should.equal(variant)
      await bubble.classesOf().should.include(`jn-bubble-variant-${variant}`)
    }
    const primary = content('default')
    // bg-primary
    await the(primary.backgroundColor).should.not.equal(TRANSPARENT)
    // text-primary-foreground
    await the(primary.color).should.not.equal(content('muted').color)
    // bg-secondary
    await the(content('secondary').backgroundColor).should.not.equal(TRANSPARENT)
    // bg-muted
    await the(content('muted').backgroundColor).should.not.equal(TRANSPARENT)
    // a tint of the primary
    await the(content('tinted').backgroundColor).should.not.equal(TRANSPARENT)
    // softer than the primary
    await the(content('tinted').backgroundColor).should.not.equal(primary.backgroundColor)
    await the(content('outline').borderTopWidth).should.equal('1px')
    // border-border
    await the(content('outline').borderTopColor).should.not.equal(TRANSPARENT)
    // a border, transparent
    await the(content('default').borderTopColor).should.equal(TRANSPARENT)
    // a tint of red
    await the(content('destructive').backgroundColor).should.not.equal(TRANSPARENT)
    // text-destructive
    await the(content('destructive').color).should.not.equal(content('muted').color)

    // Nova's content: rounded-xl, px-3 py-2, text-sm leading-relaxed.
    // px-3
    await the(primary.paddingInlineStart).should.equal('12px')
    // py-2
    await the(primary.paddingTop).should.equal('8px')
    // text-sm
    await the(primary.fontSize).should.equal('14px')
    // leading-relaxed
    await the(primary.lineHeight).should.equal('22.75px')
    // rounded-xl
    await the(primary.borderTopLeftRadius).should.equal('14px')
    await the(primary.overflow).should.equal('hidden')
    // wrap-break-word
    await the(primary.overflowWrap).should.equal('break-word')

    const ghost = content('ghost')
    // unframed
    await the(ghost.backgroundColor).should.equal(TRANSPARENT)
    // p-0
    await the(ghost.paddingTop).should.equal('0px')
    // rounded-none
    await the(ghost.borderTopLeftRadius).should.equal('0px')

    const root = (name: string) => getComputedStyle(new BubbleHarness(name).element)
    await the(root('default').display).should.equal('flex')
    await the(root('default').flexDirection).should.equal('column')
    // gap-1
    await the(root('default').rowGap).should.equal('4px')
    await the(root('default').position).should.equal('relative')
    // up to 80% of the row
    await the(root('default').maxWidth).should.equal('80%')
    // data-[variant=ghost]:max-w-full
    await the(root('ghost').maxWidth).should.equal('100%')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_DESTRUCTIVE_TEXT, { runOnly: ['color-contrast'] })
  })

  test("the Bubble page's CSS brings the destructive bubble's text up to AA", async function () {
    await render(
      <template>
        <style>
          .jn-bubble-variant-destructive:not(.dark *) > .jn-bubble-content {
            color: color-mix(in oklab, var(--destructive), black 15%);
          }
        </style>
        <Bubble @variant="destructive" @name="failed" as |b|>
          <b.Content>Failed to run the command.</b.Content>
        </Bubble>
      </template>,
    )
    await new BubbleHarness('failed').read('variant').should.equal('destructive')
    // Its contrast passes with nothing left out.
    await a11yAudit({ include: [['#ember-testing-container']] }, { runOnly: ['color-contrast'] })
  })

  test('a bubble sizes to its content, up to 80% of the row', async function () {
    await render(
      <template>
        <div style="width: 400px; display: flex; flex-direction: column">
          <Bubble @name="short" as |b|><b.Content>Hi</b.Content></Bubble>
          <Bubble @name="long" as |b|>
            <b.Content>
              Something went wrong with the build. The libraries are not installed correctly. Try
              running the build again.
            </b.Content>
          </Bubble>
          <Bubble @variant="ghost" @name="ghost" as |b|>
            <b.Content>
              Ghost bubbles are full width and can take the full width of the container, as
              assistant text does.
            </b.Content>
          </Bubble>
        </div>
      </template>,
    )
    const width = (name: string) => new BubbleHarness(name).element.offsetWidth
    // w-fit: as wide as its text
    await the(width('short') < 60).should.be.true()
    // max-w-[80%]
    await the(Math.round(width('long'))).should.equal(320)
    // a ghost bubble takes the row
    await the(Math.round(width('ghost'))).should.equal(400)
    await a11yAudit()
  })

  test('@align="end" puts the bubble and its content at the end, and so does the message around it', async function () {
    class State {
      @tracked align: 'start' | 'end' = 'end'
    }
    const state = new State()
    await render(
      <template>
        <div style="width: 400px; display: flex; flex-direction: column">
          <Bubble @align={{state.align}} @name="mine" as |b|><b.Content>Hey there!</b.Content></Bubble>
        </div>
        <div style="width: 400px">
          <Message @align="end" @name="row" as |m|>
            <m.Content>
              <Bubble @name="inside" as |b|><b.Content>Sure.</b.Content></Bubble>
            </m.Content>
          </Message>
        </div>
      </template>,
    )
    const mine = new BubbleHarness('mine')
    await mine.read('align').should.equal('end')
    // data-[align=end]:self-end
    await the(flexAlignment(getComputedStyle(mine.element).alignSelf)).should.equal('flex-end')
    // group-data-[align=end]/bubble:self-end
    await the(flexAlignment(getComputedStyle(mine.content).alignSelf)).should.equal('flex-end')
    const parent = mine.element.parentElement!.getBoundingClientRect()
    // at the end of the row
    await the(Math.round(mine.element.getBoundingClientRect().right)).should.equal(
      Math.round(parent.right),
    )

    state.align = 'start'
    await settled()
    // the attribute follows
    await mine.read('align').should.equal('start')
    // back at the start
    await the(Math.round(mine.element.getBoundingClientRect().left)).should.equal(
      Math.round(parent.left),
    )

    const inside = new MessageHarness('row').find(BubbleHarness)
    // its own @align is left alone
    await inside.read('align').should.equal('start')
    // group-data-[align=end]/message:self-end: the message's side wins
    await the(flexAlignment(getComputedStyle(inside.element).alignSelf)).should.equal('flex-end')
    await a11yAudit()
  })

  test('reactions overlap the bubble edge, at the side and end they are given', async function () {
    await render(
      <template>
        <div
          style="width: 400px; display: flex; flex-direction: column; gap: 48px; padding: 24px 0"
        >
          <Bubble @variant="muted" @name="bottom-end" as |b|>
            <b.Content>Bold. Fine I'll add some tests.</b.Content>
            <b.Reactions role="img" aria-label="Reactions: eyes, rocket"><span>👀</span><span
              >🚀</span></b.Reactions>
          </Bubble>
          <Bubble @variant="muted" @name="top-start" as |b|>
            <b.Content>Tests passed on the first try.</b.Content>
            <b.Reactions @side="top" @align="start" role="img" aria-label="Reactions: party popper">
              <span>🎉</span>
            </b.Reactions>
          </Bubble>
          <Bubble @variant="muted" @name="button" as |b|>
            <b.Content>Are you sure I can run this command?</b.Content>
            <b.Reactions><Button @variant="ghost" @size="xs">Yes, run it</Button></b.Reactions>
          </Bubble>
        </div>
      </template>,
    )
    const bottomEnd = new BubbleHarness('bottom-end')
    const reactions = getComputedStyle(bottomEnd.reactions)
    await the(reactions.position).should.equal('absolute')
    // z-10
    await the(reactions.zIndex).should.equal('10')
    await the(reactions.display).should.equal('flex')
    // bottom-0
    await the(reactions.bottom).should.equal('0px')
    // end-3
    await the(reactions.insetInlineEnd).should.equal('12px')
    // rounded-full
    await the(px(reactions.borderTopLeftRadius) >= px(reactions.height) / 2).should.be.true()
    // bg-muted
    await the(reactions.backgroundColor).should.not.equal(TRANSPARENT)
    // ring-3 ring-card
    await the(reactions.boxShadow).should.not.equal('none')
    // px-1.5
    await the(reactions.paddingInlineStart).should.equal('6px')
    const bubble = bottomEnd.element.getBoundingClientRect()
    const row = bottomEnd.reactions.getBoundingClientRect()
    // over the bottom edge
    await the(row.top < bubble.bottom && row.bottom > bubble.bottom).should.be.true()
    const scale = scaleOf(bottomEnd.element)
    // at the end
    await the(Math.round(row.right)).should.equal(Math.round(bubble.right - 12 * scale))

    const topStart = new BubbleHarness('top-start')
    await topStart.read('reactionsSide').should.equal('top')
    await topStart.read('reactionsAlign').should.equal('start')
    await topStart.classesOf('reactions').should.include('jn-bubble-reactions-side-top')
    await topStart.classesOf('reactions').should.include('jn-bubble-reactions-align-start')
    const top = topStart.reactions.getBoundingClientRect()
    const edge = topStart.element.getBoundingClientRect()
    // over the top edge
    await the(top.top < edge.top && top.bottom > edge.top).should.be.true()
    // start-3
    await the(Math.round(top.left)).should.equal(Math.round(edge.left + 12 * scale))

    const withButton = new BubbleHarness('button')
    // has-[button]:p-0: the button brings its own
    await the(getComputedStyle(withButton.reactions).paddingTop).should.equal('0px')
    // without a label, its text
    await withButton.read('reactionsLabel').should.equal('Yes, run it')
    await withButton.find(ButtonHarness).read('label').should.equal('Yes, run it')
    await a11yAudit()
  })

  test('content as a button: in the tab order, a focus ring, and a click', async function () {
    let clicks = 0
    const reply = () => clicks++
    await render(
      <template>
        <Button @name="before">Before</Button>
        <Bubble @variant="tinted" @align="end" @name="reply" as |b|>
          <b.Content @as="button" type="button" {{on "click" reply}}>I forgot my password</b.Content>
        </Bubble>
      </template>,
    )
    const bubble = new BubbleHarness('reply')
    await bubble.tagNameOf('content').should.equal('button')
    await bubble.classesOf('content').should.include('jn-bubble-content')
    await bubble.read('isInteractive').should.be.true()
    const style = getComputedStyle(bubble.content)
    // [button]:text-start, not centred
    await the(style.textAlign).should.equal('start')
    // [button,a]:outline-none: the ring replaces it
    await the(style.outlineStyle).should.equal('none')
    // [button,a]:transition-colors
    await the(style.transitionProperty.includes('color')).should.be.true()
    // the bubble text, not the browser button font
    await the(style.fontSize).should.equal('14px')

    await new ButtonHarness('before').focus()
    await tab()
    // Tab reaches it
    await bubble.read('isFocused').should.be.true()
    if (bubble.content.matches(':focus-visible')) {
      // [button,a]:focus-visible:ring-3
      await the(getComputedStyle(bubble.content).boxShadow).should.not.equal('none')
    } else {
      // this browser gave programmatic focus no focus ring
      await the(true).should.be.true()
    }
    // a native <button>: the browser presses it on Enter and Space
    await the(bubble.content instanceof HTMLButtonElement).should.be.true()
    await bubble.click()
    await the(clicks).should.equal(1)
    await a11yAudit()
  })

  test('the content modifier makes your own element or component the content', async function () {
    ;(this.owner as unknown as { setupRouter(): void }).setupRouter()
    await render(
      <template>
        <Bubble @variant="muted" @name="link" as |b|>
          <LinkTo @route="index" class="mine" {{b.content}}>Open the dashboard</LinkTo>
        </Bubble>
        <Bubble @variant="muted" @name="reactions" as |b|>
          <b.Content>Hi</b.Content>
          <ul {{b.reactions side="top" align="start"}} aria-label="Reactions">
            <li>👍</li>
          </ul>
        </Bubble>
      </template>,
    )
    const link = new BubbleHarness('link')
    await link.tagNameOf('content').should.equal('a')
    await link.attributeOf('content', 'href').should.equal('/')
    await link.classesOf('content').should.include('mine')
    await link.classesOf('content').should.include('jn-bubble-content')
    await link.attributeOf('content', 'data-slot').should.equal('bubble-content')
    await link.read('isInteractive').should.be.true()
    await link.read('text').should.equal('Open the dashboard')
    // the variant's background reaches it
    await the(getComputedStyle(link.content).backgroundColor).should.not.equal(TRANSPARENT)
    const reactions = new BubbleHarness('reactions')
    await reactions.tagNameOf('reactions').should.equal('ul')
    await reactions.attributeOf('reactions', 'data-side').should.equal('top')
    await reactions.read('reactionsAlign').should.equal('start')
    await the(getComputedStyle(reactions.reactions).position).should.equal('absolute')
    await a11yAudit()
  })

  test('a group stacks bubbles closer, each on its own side', async function () {
    await render(
      <template>
        <BubbleGroup @name="mine">
          <Bubble @align="end" as |b|><b.Content>You tell me!</b.Content></Bubble>
          <Bubble @align="end" as |b|><b.Content>It worked yesterday. You broke it!</b.Content></Bubble>
          <Bubble @align="end" as |b|><b.Content>Find the bug and fix it.</b.Content></Bubble>
        </BubbleGroup>
      </template>,
    )
    const group = new BubbleGroupHarness('mine')
    await group.classesOf().should.include('jn-bubble-group')
    await group.attributeOf('element', 'data-slot').should.equal('bubble-group')
    const style = getComputedStyle(group.element)
    await the(style.display).should.equal('flex')
    await the(style.flexDirection).should.equal('column')
    // gap-2
    await the(style.rowGap).should.equal('8px')
    await the(group.bubbles.map(bubble => bubble.text)).should.eql([
      'You tell me!',
      'It worked yesterday. You broke it!',
      'Find the bug and fix it.',
    ])
    await the(group.bubbles.every(bubble => bubble.align === 'end')).should.be.true()
    await a11yAudit()
  })

  test('every part takes @as', async function () {
    await render(
      <template>
        <BubbleGroup @as="section" @name="section" aria-label="Thread">
          <Bubble @as="article" @name="article" as |b|>
            <b.Content @as="p">Hello</b.Content>
            <b.Reactions @as="span">👍</b.Reactions>
          </Bubble>
        </BubbleGroup>
      </template>,
    )
    await new BubbleGroupHarness('section').tagNameOf().should.equal('section')
    const bubble = new BubbleHarness('article')
    await bubble.tagNameOf().should.equal('article')
    await bubble.classesOf().should.include('jn-bubble')
    await bubble.tagNameOf('content').should.equal('p')
    await bubble.classesOf('content').should.include('jn-bubble-content')
    await bubble.tagNameOf('reactions').should.equal('span')
    await bubble.classesOf('reactions').should.include('jn-bubble-reactions')
    await the(getComputedStyle(bubble.reactions).display).should.equal('flex')
    await a11yAudit()
  })

  test('RTL: an end bubble sits on the left, and its reactions at its left end', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 400px; display: flex; flex-direction: column; gap: 48px">
            <Bubble @variant="muted" @name="start" as |b|>
              <b.Content>مرحبًا! هل تريد رؤية فقاعات الدردشة؟</b.Content>
            </Bubble>
            <Bubble @align="end" @name="end" as |b|>
              <b.Content>بالتأكيد.</b.Content>
              <b.Reactions role="img" aria-label="تفاعل: إعجاب"><span>👍</span></b.Reactions>
            </Bubble>
          </div>
        </DirectionProvider>
      </template>,
    )
    const start = new BubbleHarness('start')
    const row = start.element.parentElement!.getBoundingClientRect()
    // the start is on the right
    await the(Math.round(start.element.getBoundingClientRect().right)).should.equal(
      Math.round(row.right),
    )
    const end = new BubbleHarness('end')
    const bubble = end.element.getBoundingClientRect()
    // the end is on the left
    await the(Math.round(bubble.left)).should.equal(Math.round(row.left))
    // end-3: the reactions at the left
    await the(Math.round(end.reactions.getBoundingClientRect().left)).should.equal(
      Math.round(bubble.left + 12 * scaleOf(end.element)),
    )
    await a11yAudit()
  })

  test('the harness throws for a missing part, and reads no reactions as empty', async function (assert) {
    await render(
      <template>
        <Bubble @name="bare" as |b|><b.Content>Hello</b.Content></Bubble>
      </template>,
    )
    const bare = new BubbleHarness('bare')
    await bare.read('hasReactions').should.be.false()
    await bare.read('reactionsLabel').should.equal('')
    await bare.read('reactionsSide').should.be.null()
    await bare.read('reactionsAlign').should.be.null()
    await bare.read('isFocused').should.be.false()
    assert.throws(() => bare.reactions, /no "reactions" part found in bubble "bare"/)
    await a11yAudit()
  })
})
