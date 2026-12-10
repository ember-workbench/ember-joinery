import { module, test } from 'qunit'
import { flexAlignment, setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Copy } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Avatar, Bubble, Button, Icon, Message, MessageGroup } from '@ember-joinery/ember'
import {
  AvatarHarness,
  BubbleHarness,
  ButtonHarness,
  MessageGroupHarness,
  MessageHarness,
  the,
} from '@ember-joinery/test-support'

// A 1×1 grey PNG, so an avatar renders without the network.
const IMAGE =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg=='

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

module('Integration | components | message', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Message @name="reply" as |m|>
          <m.Avatar>
            <Avatar as |a|>
              <a.Image @src={{IMAGE}} alt="@rabbit" />
              <a.Fallback>R</a.Fallback>
            </Avatar>
          </m.Avatar>
          <m.Content>
            <m.Header>Olivia</m.Header>
            <Bubble @variant="muted" as |b|>
              <b.Content>I already checked the logs.</b.Content>
            </Bubble>
            <m.Footer>Delivered</m.Footer>
          </m.Content>
        </Message>
      </template>,
    )
    const message = new MessageHarness('reply')
    await message.tagNameOf('element').should.equal('div')
    await message.classesOf('element').should.include('jn-message')
    // the marker its parts and bubbles look for
    await message.classesOf('element').should.include('group/message')
    await message.attributeOf('element', 'data-slot').should.equal('message')
    // upstream's default
    await message.attributeOf('element', 'data-align').should.equal('start')
    // a layout, with no role of its own
    await message.attributeOf('element', 'role').should.be.null()
    await message.classesOf('avatar').should.include('jn-message-avatar')
    await message.attributeOf('avatar', 'data-slot').should.equal('message-avatar')
    await message.classesOf('content').should.include('jn-message-content')
    await message.attributeOf('content', 'data-slot').should.equal('message-content')
    await message.classesOf('header').should.include('jn-message-header')
    await message.attributeOf('header', 'data-slot').should.equal('message-header')
    await message.classesOf('footer').should.include('jn-message-footer')
    await message.attributeOf('footer', 'data-slot').should.equal('message-footer')
    await message.read('align').should.equal('start')
    await message.read('headerText').should.equal('Olivia')
    await message.read('footerText').should.equal('Delivered')
    await message.read('hasAvatar').should.be.true()
    await the(message.bubbles.map(bubble => bubble.text)).should.eql([
      'I already checked the logs.',
    ])
    const avatar = message.find(AvatarHarness)
    // the avatar inside it
    await the(avatar.label).should.equal(avatar.isLoaded ? '@rabbit' : 'R')
    await the(
      Boolean(message.text.endsWith('Olivia I already checked the logs. Delivered')),
    ).should.be.true()
    await a11yAudit()
  })

  test('the style sheet lays out the row, its content, header, footer and avatar', async function () {
    await render(
      <template>
        <div style="width: 384px">
          <Message @name="row" as |m|>
            <m.Avatar>
              <Avatar as |a|>
                <a.Image @src={{IMAGE}} alt="@rabbit" />
                <a.Fallback>R</a.Fallback>
              </Avatar>
            </m.Avatar>
            <m.Content>
              <m.Header>Olivia</m.Header>
              <Bubble @variant="muted" as |b|><b.Content>Hi</b.Content></Bubble>
            </m.Content>
          </Message>
        </div>
      </template>,
    )
    const message = new MessageHarness('row')
    const row = getComputedStyle(message.element)
    await the(row.display).should.equal('flex')
    await the(row.flexDirection).should.equal('row')
    // gap-2
    await the(row.columnGap).should.equal('8px')
    // text-sm
    await the(row.fontSize).should.equal('14px')
    await the(row.position).should.equal('relative')
    // w-full
    await the(px(row.width)).should.equal(384)

    const content = getComputedStyle(message.content)
    await the(content.flexDirection).should.equal('column')
    // gap-2.5
    await the(content.rowGap).should.equal('10px')
    // wrap-break-word
    await the(content.overflowWrap).should.equal('break-word')

    const header = getComputedStyle(message.header)
    // text-xs
    await the(header.fontSize).should.equal('12px')
    // font-medium
    await the(header.fontWeight).should.equal('500')
    // px-3, level with the text
    await the(header.paddingInlineStart).should.equal('12px')
    // text-muted-foreground
    await the(header.color).should.not.equal(content.color)

    const avatar = getComputedStyle(message.avatar)
    // min-w-8
    await the(px(avatar.minWidth)).should.equal(32)
    // at the bottom of the row
    await the(flexAlignment(avatar.alignSelf)).should.equal('flex-end')
    await the(avatar.flexShrink).should.equal('0')
    await the(avatar.overflow).should.equal('hidden')
    // without a footer, it stays put
    await the(avatar.translate).should.equal('none')
    await a11yAudit()
  })

  test('beside a footer, the avatar moves up to stay level with the bubble', async function () {
    await render(
      <template>
        <Message @name="footer" as |m|>
          <m.Avatar>
            <Avatar as |a|>
              <a.Image @src={{IMAGE}} alt="@me" />
              <a.Fallback>ME</a.Fallback>
            </Avatar>
          </m.Avatar>
          <m.Content>
            <Bubble as |b|><b.Content>It's a one-line change.</b.Content></Bubble>
            <m.Footer>Delivered</m.Footer>
          </m.Content>
        </Message>
      </template>,
    )
    const message = new MessageHarness('footer')
    // group-has-data-[slot=message-footer]/message:-translate-y-8
    await the(getComputedStyle(message.avatar).translate).should.equal('0px -32px')
    const footer = getComputedStyle(message.footer)
    // text-xs
    await the(footer.fontSize).should.equal('12px')
    await the(footer.display).should.equal('flex')
    // at the start, on a start row
    await the(footer.justifyContent).should.equal('normal')
    await a11yAudit()
  })

  test('@align="end" puts the avatar, the bubble and the footer at the end of the row', async function () {
    class State {
      @tracked align: 'start' | 'end' = 'end'
    }
    const state = new State()
    await render(
      <template>
        <div style="width: 384px">
          <Message @align={{state.align}} @name="mine" as |m|>
            <m.Avatar>
              <Avatar as |a|>
                <a.Image @src={{IMAGE}} alt="@me" />
                <a.Fallback>ME</a.Fallback>
              </Avatar>
            </m.Avatar>
            <m.Content>
              <m.Header>Me</m.Header>
              <Bubble as |b|><b.Content>Deploying to prod real quick.</b.Content></Bubble>
              <m.Footer>Delivered</m.Footer>
            </m.Content>
          </Message>
        </div>
      </template>,
    )
    const message = new MessageHarness('mine')
    await message.read('align').should.equal('end')
    // data-[align=end]:flex-row-reverse
    await the(getComputedStyle(message.element).flexDirection).should.equal('row-reverse')
    const row = message.element.getBoundingClientRect()
    const avatar = message.avatar.getBoundingClientRect()
    // the avatar at the end
    await the(Math.round(avatar.right)).should.equal(Math.round(row.right))
    const [bubble] = message.bubbles
    await the(flexAlignment(getComputedStyle(bubble!.element).alignSelf)).should.equal('flex-end')
    // the bubble beside it, at the end of the content
    await the(
      Boolean(Math.round(bubble!.element.getBoundingClientRect().right) <= Math.round(avatar.left)),
    ).should.be.true()
    // group-data-[align=end]/message:justify-end
    await the(flexAlignment(getComputedStyle(message.footer).justifyContent)).should.equal(
      'flex-end',
    )
    await the(flexAlignment(getComputedStyle(message.footer).alignSelf)).should.equal('flex-end')
    // every part of the content, the header too: *:data-slot:self-end
    await the(flexAlignment(getComputedStyle(message.header).alignSelf)).should.equal('flex-end')

    state.align = 'start'
    await settled()
    // the attribute follows
    await message.read('align').should.equal('start')
    await the(getComputedStyle(message.element).flexDirection).should.equal('row')
    // the avatar back at the start
    await the(Math.round(message.avatar.getBoundingClientRect().left)).should.equal(
      Math.round(row.left),
    )
    await a11yAudit()
  })

  test('beside a ghost bubble, the header and footer lose their inset, and footer actions sit in a row', async function () {
    await render(
      <template>
        <Message @name="ghost" as |m|>
          <m.Content>
            <m.Header>Assistant</m.Header>
            <Bubble @variant="ghost" as |b|><b.Content>Assistant text</b.Content></Bubble>
            <m.Footer>Copied</m.Footer>
          </m.Content>
        </Message>
        <Message @name="actions" as |m|>
          <m.Content>
            <Bubble @variant="muted" as |b|><b.Content>Framed text</b.Content></Bubble>
            <m.Footer>
              <Button @variant="outline" @size="icon" aria-label="Copy">
                <Icon @icon={{Copy}} />
              </Button>
              <Button @variant="outline" @size="icon" aria-label="Retry">
                <Icon @icon={{Copy}} />
              </Button>
            </m.Footer>
          </m.Content>
        </Message>
      </template>,
    )
    const ghost = new MessageHarness('ghost')
    // group-has-data-[variant=ghost]/message:px-0
    await the(getComputedStyle(ghost.footer).paddingInlineStart).should.equal('0px')
    await the(getComputedStyle(ghost.header).paddingInlineStart).should.equal('0px')

    const actions = new MessageHarness('actions')
    // px-3
    await the(getComputedStyle(actions.footer).paddingInlineStart).should.equal('12px')
    await the(getComputedStyle(actions.footer).alignItems).should.equal('center')
    const [copy, retry] = actions.findAll(ButtonHarness)
    await the(copy!.label).should.equal('Copy')
    // in one row
    await the(Math.round(copy!.element.getBoundingClientRect().top)).should.equal(
      Math.round(retry!.element.getBoundingClientRect().top),
    )
    await a11yAudit()
  })

  test('a group stacks messages closer, and an empty avatar slot keeps them in line', async function () {
    await render(
      <template>
        <MessageGroup @name="thread">
          <Message as |m|>
            <m.Avatar />
            <m.Content>
              <Bubble @variant="muted" as |b|><b.Content>I checked the registry addresses.</b.Content></Bubble>
            </m.Content>
          </Message>
          <Message as |m|>
            <m.Avatar>
              <Avatar as |a|>
                <a.Image @src={{IMAGE}} alt="@avatar" />
                <a.Fallback>CN</a.Fallback>
              </Avatar>
            </m.Avatar>
            <m.Content>
              <Bubble @variant="muted" as |b|><b.Content>The JSON now lives under the UI registry.</b.Content></Bubble>
            </m.Content>
          </Message>
        </MessageGroup>
      </template>,
    )
    const group = new MessageGroupHarness('thread')
    await group.classesOf('element').should.include('jn-message-group')
    await group.attributeOf('element', 'data-slot').should.equal('message-group')
    const style = getComputedStyle(group.element)
    await the(style.display).should.equal('flex')
    await the(style.flexDirection).should.equal('column')
    // gap-2
    await the(style.rowGap).should.equal('8px')

    const [first, second] = group.messages
    await the(group.messages.length).should.equal(2)
    // an empty slot
    await the(first!.hasAvatar).should.be.true()
    await first!.textOf('avatar').should.equal('')
    // as wide as an avatar
    await the(px(getComputedStyle(first!.avatar).width)).should.equal(32)
    // both bubbles start at the same place
    await the(Math.round(first!.content.getBoundingClientRect().left)).should.equal(
      Math.round(second!.content.getBoundingClientRect().left),
    )
    await a11yAudit()
  })

  test('every part takes @as, and its modifier makes your own element the part', async function () {
    await render(
      <template>
        <ol>
          <Message @as="li" @name="item" as |m|>
            <m.Content @as="article">
              <h3 {{m.header}}>Olivia</h3>
              <Bubble @variant="muted" as |b|><b.Content>Hi</b.Content></Bubble>
              <p {{m.footer}}>Read</p>
            </m.Content>
          </Message>
        </ol>
        <MessageGroup @as="section" @name="section" aria-label="Thread" />
      </template>,
    )
    const message = new MessageHarness('item')
    await message.tagNameOf('element').should.equal('li')
    await message.classesOf('element').should.include('jn-message')
    await message.tagNameOf('content').should.equal('article')
    await message.classesOf('content').should.include('jn-message-content')
    await message.tagNameOf('header').should.equal('h3')
    await message.classesOf('header').should.include('jn-message-header')
    await message.attributeOf('header', 'data-slot').should.equal('message-header')
    // styled as the part
    await the(getComputedStyle(message.header).fontSize).should.equal('12px')
    await message.tagNameOf('footer').should.equal('p')
    await message.classesOf('footer').should.include('jn-message-footer')
    await message.read('footerText').should.equal('Read')
    await new MessageGroupHarness('section').tagNameOf().should.equal('section')
    await a11yAudit()
  })

  test('RTL: a start row sits on the right, an end row on the left', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 384px">
            <Message @name="theirs" as |m|>
              <m.Avatar>
                <Avatar as |a|>
                  <a.Image @src={{IMAGE}} alt="@rabbit" />
                  <a.Fallback>R</a.Fallback>
                </Avatar>
              </m.Avatar>
              <m.Content>
                <m.Header>أوليفيا</m.Header>
                <Bubble @variant="muted" as |b|><b.Content>لقد راجعت السجلات.</b.Content></Bubble>
              </m.Content>
            </Message>
            <Message @align="end" @name="mine" as |m|>
              <m.Avatar>
                <Avatar as |a|>
                  <a.Image @src={{IMAGE}} alt="@me" />
                  <a.Fallback>ME</a.Fallback>
                </Avatar>
              </m.Avatar>
              <m.Content>
                <Bubble as |b|><b.Content>أرسل التقرير.</b.Content></Bubble>
              </m.Content>
            </Message>
          </div>
        </DirectionProvider>
      </template>,
    )
    const theirs = new MessageHarness('theirs')
    const row = theirs.element.getBoundingClientRect()
    // the avatar at the start, on the right
    await the(Math.round(theirs.avatar.getBoundingClientRect().right)).should.equal(
      Math.round(row.right),
    )
    // the bubble to its left
    await the(
      Boolean(
        theirs.bubbles[0]!.element.getBoundingClientRect().right <=
        theirs.avatar.getBoundingClientRect().left,
      ),
    ).should.be.true()
    // px-3 on the right
    await the(getComputedStyle(theirs.header).paddingRight).should.equal('12px')

    const mine = new MessageHarness('mine')
    // the end is on the left
    await the(Math.round(mine.avatar.getBoundingClientRect().left)).should.equal(
      Math.round(mine.element.getBoundingClientRect().left),
    )
    await a11yAudit()
  })

  test('the harness throws for a missing part, and reads empty text without a header or footer', async function (assert) {
    await render(
      <template>
        <Message @name="bare" as |m|>
          <m.Content>
            <Bubble as |b|><b.Content>Hello</b.Content></Bubble>
          </m.Content>
        </Message>
      </template>,
    )
    const bare = new MessageHarness('bare')
    await bare.read('hasAvatar').should.be.false()
    await bare.read('headerText').should.equal('')
    await bare.read('footerText').should.equal('')
    assert.throws(() => bare.avatar, /no "avatar" part found in message "bare"/)
    assert.throws(() => bare.header, /no "header" part found/)
    assert.throws(() => bare.footer, /no "footer" part found/)
    await the(bare.find(BubbleHarness).text).should.equal('Hello')
    assert.throws(
      () => new BubbleHarness('bare').element,
      /the component named "bare" is a "message"/,
      'a harness checks it is pointed at the right component',
    )
    await a11yAudit()
  })
})
