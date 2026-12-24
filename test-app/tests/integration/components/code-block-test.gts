import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, rerender, settled, waitUntil } from '@ember/test-helpers'
import { on } from '@ember/modifier'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Clipboard, Terminal } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Icon } from '@ember-joinery/ember'
import { ButtonHarness, IconHarness, the } from '@ember-joinery/test-support'
import {
  CodeBlock,
  configureHighlighter,
  highlightCode,
  highlightedCode,
  loadHighlighter,
  plainLines,
  registerLanguage,
  registeredLanguages,
  type CodeBlockLineVariant,
} from '@ember-joinery/code-block'
import { setupClipboard } from '@ember-joinery/code-block/test-support'
import { Block } from 'test-app/tests/helpers/harnesses/components/code-block'

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

const OUTPUT = `$ pnpm add ai @ai-sdk/react zod
Packages: +14
Done in 2.8s using pnpm v10.18.0`

const JSON_CODE = `{
  "name": "chat",
  "private": true
}`

const TWO_LINES = 'a\nb\n'

/** A small grammar of the test's own, as registerLanguage takes Shiki's. */
const TINY = {
  name: 'tiny',
  scopeName: 'source.tiny',
  patterns: [{ match: '\\bfn\\b', name: 'keyword.control.tiny' }],
  repository: {},
}

/** A theme of the test's own, as configureHighlighter takes Shiki's. */
const theme = (name: string, type: 'light' | 'dark', keyword: string) => ({
  name,
  type,
  fg: type === 'light' ? '#000000' : '#ffffff',
  bg: type === 'light' ? '#ffffff' : '#000000',
  tokenColors: [{ scope: ['storage', 'keyword'], settings: { foreground: keyword } }],
})

module('Integration | components | code-block', function (hooks) {
  setupRenderingTest(hooks)
  const clipboard = setupClipboard(hooks)

  hooks.afterEach(function () {
    configureHighlighter()
  })

  test('it renders upstream markup: classes, slots and data attributes on every part', async function () {
    await render(
      <template>
        <CodeBlock @name="terminal" as |b|>
          <b.Header>
            <b.Title>Terminal</b.Title>
            <b.Actions><b.CopyButton @value={{OUTPUT}} /></b.Actions>
          </b.Header>
          <b.Content @code={{OUTPUT}} />
          <b.Footer>Footer</b.Footer>
        </CodeBlock>
      </template>,
    )
    const block = new Block('terminal')

    await block.tagNameOf('element').should.equal('div')
    await block.classesOf('element').should.include('jn-code-block')
    await block.classesOf('element').should.include('group/code-block')
    await block.classesOf('element').should.include('jn-code-block-variant-default')
    await block.attributeOf('element', 'data-slot').should.equal('code-block')
    await block.attributeOf('element', 'data-variant').should.equal('default')
    await block.attributeOf('element', 'data-size').should.equal('default')
    await block.attributeOf('element', 'data-test-jn').should.equal('code-block')
    await block.attributeOf('element', 'data-test-jn-name').should.equal('terminal')
    await block.classesOf('header').should.include('jn-code-block-header')
    await block.attributeOf('header', 'data-slot').should.equal('code-block-header')
    await block.classesOf(block.part('title')).should.include('jn-code-block-title')
    await block.attributeOf(block.part('title'), 'data-slot').should.equal('code-block-title')
    await block.classesOf('actions').should.include('jn-code-block-actions')
    await block.attributeOf('actions', 'data-slot').should.equal('code-block-actions')
    await block.classesOf('footer').should.include('jn-code-block-footer')
    await block.attributeOf('footer', 'data-slot').should.equal('code-block-footer')
    await block.tagNameOf('content').should.equal('pre')
    await block.classesOf('content').should.include('jn-code-block-content')
    await block.attributeOf('content', 'data-slot').should.equal('code-block-content')
    // code always reads left to right
    await block.attributeOf('content', 'dir').should.equal('ltr')
    // a keyboard can reach it to scroll it
    await block.attributeOf('content', 'tabindex').should.equal('0')
    await block.attributeOf('content', 'data-wrap').should.be.null()
    await block.attributeOf('content', 'data-numbered').should.be.null()
    await block.classesOf('codeElement').should.include('jn-code-block-code')
    await block.attributeOf('codeElement', 'data-slot').should.equal('code-block-code')
    // a @code string is one text node, so it stays cheap while it streams
    await the([...block.codeElement!.childNodes]).should.have.length(1)
    await block.tagNameOf('copyButton').should.equal('button')
    await block.classesOf('copyButton').should.include('jn-button')
    await block.classesOf('copyButton').should.include('jn-button-variant-ghost')
    await block.classesOf('copyButton').should.include('jn-button-size-icon-xs')
    await block.classesOf('copyButton').should.include('jn-code-block-copy-button')
    // upstream's slot replaces the Button's
    await block.attributeOf('copyButton', 'data-slot').should.equal('code-block-copy-button')

    await block.read('variant').should.equal('default')
    await block.read('size').should.equal('default')
    await block.read('title').should.equal('Terminal')
    await block.read('code').should.equal(OUTPUT)
    await block.read('hasFloatingActions').should.be.false()
    await block.read('isHighlighted').should.be.false()
    await a11yAudit()
  })

  test('its style sheet lays it out and sizes it, without Tailwind', async function () {
    await render(
      <template>
        <div style="width: 400px">
          <CodeBlock @name="plain" as |b|><b.Content @code="plain" /></CodeBlock>
          <CodeBlock @name="header" as |b|>
            <b.Header><b.Title><Icon @icon={{Terminal}} />Terminal</b.Title></b.Header>
            <b.Content @code="with a header" />
          </CodeBlock>
          <CodeBlock @name="sm" @size="sm" as |b|>
            <b.Header><b.Title>Small</b.Title></b.Header>
            <b.Content @code="small" />
          </CodeBlock>
        </div>
      </template>,
    )
    const plain = new Block('plain')
    const header = new Block('header')
    const sm = new Block('sm')

    // flex flex-col
    await plain.styleOf('element', 'display').should.equal('flex')
    await plain.styleOf('element', 'flex-direction').should.equal('column')
    await plain.styleOf('element', 'overflow').should.equal('hidden')
    // rounded-lg: the theme's --radius
    await plain.styleOf('element', 'border-top-left-radius').should.equal('10px')
    // Nova's border
    await plain.styleOf('element', 'border-top-width').should.equal('1px')
    // text-sm
    await plain.styleOf('element', 'font-size').should.equal('14px')
    // p-3
    await the(px(await plain.styleOf('content', 'padding-top'))).should.equal(12)
    await the(px(await plain.styleOf('content', 'padding-left'))).should.equal(12)
    // long lines scroll
    await plain.styleOf('content', 'white-space').should.equal('pre')
    await plain.styleOf('content', 'overflow-x').should.equal('auto')
    await plain.styleOf('content', 'text-align').should.equal('start')
    // font-mono
    await plain.styleOf('content', 'font-family').should.match(/mono/i)
    // the code element too, not the browser's own monospace
    await plain
      .styleOf('codeElement', 'font-family')
      .should.equal(await plain.styleOf('content', 'font-family'))
    // leading-relaxed
    await the(px(await plain.styleOf('content', 'line-height'))).should.equal(14 * 1.625)

    // under a header, pt-2
    await the(px(await header.styleOf('content', 'padding-top'))).should.equal(8)
    // the header's pt-3
    await the(px(await header.styleOf('header', 'padding-top'))).should.equal(12)
    await header.styleOf(header.part('title'), 'font-weight').should.equal('500')
    // a long title truncates
    await header.styleOf(header.part('title'), 'text-overflow').should.equal('ellipsis')
    const icon = header.find(IconHarness)
    // the title's icon is size-3.5
    await icon.styleOf('element', 'width').should.equal('14px')
    // me-1.5
    await the(px(await icon.styleOf('element', 'margin-inline-end'))).should.equal(6)

    // sm: text-xs
    await sm.styleOf('element', 'font-size').should.equal('12px')
    // sm: px-2.5
    await the(px(await sm.styleOf('content', 'padding-left'))).should.equal(10)
    // sm under a header: pt-1.5
    await the(px(await sm.styleOf('content', 'padding-top'))).should.equal(6)
    await sm.styleOf(sm.part('title'), 'font-size').should.equal('12px')
    await a11yAudit()
  })

  test("the code takes the theme's --font-mono, as a shadcn app's does", async function () {
    await render(
      <template>
        <div style="--font-mono: 'Courier New', monospace">
          <CodeBlock as |b|>
            <b.Header><b.Title>Title</b.Title></b.Header>
            <b.Content @code="code" />
          </CodeBlock>
        </div>
      </template>,
    )
    const block = new Block()
    await block.styleOf('content', 'font-family').should.equal('"Courier New", monospace')
    await block.styleOf('codeElement', 'font-family').should.equal('"Courier New", monospace')
    await a11yAudit()
  })

  test('@variant="destructive" tones the block, its header and its title', async function () {
    await render(
      <template>
        <CodeBlock @name="default" as |b|><b.Content @code="ok" /></CodeBlock>
        <CodeBlock @name="error" @variant="destructive" as |b|>
          <b.Header><b.Title>Error</b.Title></b.Header>
          <b.Content @code="TypeError" @wrap={{true}} />
        </CodeBlock>
      </template>,
    )
    const ok = new Block('default')
    const error = new Block('error')
    await error.read('variant').should.equal('destructive')
    await error.classesOf('element').should.include('jn-code-block-variant-destructive')
    const color = await error.styleOf('element', 'color')
    // the text is destructive
    await the(color).should.not.equal(await ok.styleOf('element', 'color'))
    // and so is the title
    await error.styleOf(error.part('title'), 'color').should.equal(color)
    await error
      .styleOf('element', 'border-top-color')
      .should.not.equal(await ok.styleOf('element', 'border-top-color'))
    await a11yAudit()
  })

  test('@lineNumbers splits a @code string into numbered lines, from @startLine', async function () {
    await render(
      <template>
        <CodeBlock @name="one" as |b|><b.Content
            @code={{JSON_CODE}}
            @lineNumbers={{true}}
          /></CodeBlock>
        <CodeBlock @name="later" as |b|>
          <b.Content @code={{TWO_LINES}} @lineNumbers={{true}} @startLine={{995}} />
        </CodeBlock>
      </template>,
    )
    const one = new Block('one')
    await one.read('isNumbered').should.be.true()
    await one.attributeOf('content', 'data-numbered').should.equal('true')
    await the(one.lines.map(line => line.text)).should.eql(JSON_CODE.split('\n'))
    await the(one.lines.map(line => line.number)).should.eql([1, 2, 3, 4])
    await one.styleOf('content', 'counter-reset').should.equal('line 0')

    const line = one.parts('line')[0]!
    await one.tagNameOf(line).should.equal('span')
    await one.classesOf(line).should.include('jn-code-block-line')
    await one.classesOf(line).should.include('jn-code-block-line-variant-default')
    await one.attributeOf(line, 'data-slot').should.equal('code-block-line')
    await one.attributeOf(line, 'data-variant').should.equal('default')
    await one.classesOf(one.lineContent(line)).should.include('jn-code-block-line-content')
    const before = await one.styleOf(line, 'content', '::before')
    // the number is a CSS counter, which a selection leaves out
    await the(before.startsWith('counter(line')).should.be.true()
    // with empty alt text, so screen readers skip it
    await the(before).should.match(/""|''/)
    // a numbered line is a subgrid row
    await one.styleOf(line, 'display').should.equal('grid')

    const later = new Block('later')
    await later.read('startLine').should.equal(995)
    await later.styleOf('content', 'counter-reset').should.equal('line 994')
    // a trailing newline adds no line
    await the(later.lines.map(l => [l.number, l.text])).should.eql([
      [995, 'a'],
      [996, 'b'],
    ])
    await a11yAudit()
  })

  test('@wrap wraps long lines instead of scrolling', async function () {
    const long = 'Error: '.padEnd(400, 'x ')
    await render(
      <template>
        <div style="width: 300px">
          <CodeBlock @name="scrolls" as |b|><b.Content @code={{long}} /></CodeBlock>
          <CodeBlock @name="wraps" as |b|><b.Content @code={{long}} @wrap={{true}} /></CodeBlock>
        </div>
      </template>,
    )
    const scrolls = new Block('scrolls')
    const wraps = new Block('wraps')
    await scrolls.read('isWrapped').should.be.false()
    await wraps.read('isWrapped').should.be.true()
    await wraps.attributeOf('content', 'data-wrap').should.equal('true')
    // it scrolls
    await the(scrolls.content.scrollWidth).should.be.above(scrolls.content.clientWidth)
    await wraps.styleOf('content', 'white-space').should.equal('pre-wrap')
    // it wraps
    await the(wraps.content.scrollWidth).should.equal(wraps.content.clientWidth)
    await a11yAudit()
  })

  test('lines take a variant: highlighted, and a diff marked with + and −', async function () {
    const lines: { code: string; variant: CodeBlockLineVariant }[] = [
      { code: 'same', variant: 'default' },
      { code: 'gone', variant: 'removed' },
      { code: 'new', variant: 'added' },
      { code: '', variant: 'default' },
      { code: 'look', variant: 'highlighted' },
    ]
    await render(
      <template>
        <CodeBlock as |b|>
          <b.Content>
            {{#each lines as |line|}}<b.Line
                @code={{line.code}}
                @variant={{line.variant}}
              />{{/each}}
          </b.Content>
        </CodeBlock>
      </template>,
    )
    const block = new Block()
    await block.read('removedLines').should.eql([1])
    await block.read('addedLines').should.eql([2])
    await block.read('highlightedLines').should.eql([4])
    await the(block.lines.map(line => line.variant)).should.eql(lines.map(line => line.variant))
    await block.read('code').should.equal('same\ngone\nnew\n\nlook')

    const [same, gone, added, empty, look] = block.parts('line')
    await block.classesOf(gone!).should.include('jn-code-block-line-variant-removed')
    await block.attributeOf(gone!, 'data-variant').should.equal('removed')
    await block.styleOf(added!, 'content', '::after').should.equal('"+"')
    await block.styleOf(gone!, 'content', '::after').should.equal('"−"')
    // no marker
    await block.styleOf(same!, 'content', '::after').should.equal('""')
    const sameBackground = await block.styleOf(same!, 'background-color')
    // a highlighted line is tinted
    await block.styleOf(look!, 'background-color').should.not.equal(sameBackground)
    await block.styleOf(gone!, 'background-color').should.not.equal(sameBackground)
    // an empty line holds a newline, so a copied selection keeps it
    await the(block.lineContent(empty!)!.textContent).should.equal('\n')
    await the(px(await block.styleOf(empty!, 'height'))).should.equal(
      px(await block.styleOf(same!, 'height')),
    )
    await a11yAudit()
  })

  test('the copy button copies its value, says so for two seconds, and announces it', async function () {
    let clicks = 0
    const count = () => clicks++
    await render(
      <template>
        <CodeBlock as |b|>
          <b.Header>
            <b.Title>Terminal</b.Title>
            <b.Actions><b.CopyButton
                @value="pnpm add ai"
                @name="copy"
                {{on "click" count}}
              /></b.Actions>
          </b.Header>
          <b.Content @code="$ pnpm add ai" />
        </CodeBlock>
      </template>,
    )
    const block = new Block()
    await block.read('copyLabel').should.equal('Copy')
    await block.read('isCopied').should.be.false()
    await block.read('status').should.equal('')
    await block.read('canCopy').should.be.true()
    // it is a Button, named by @name
    await new ButtonHarness('copy').read('label').should.equal('Copy')
    await new ButtonHarness('copy').find(IconHarness).read('isDecorative').should.be.true()

    await block.copy()
    // it copied @value, not the shown text
    await the(clipboard.text).should.equal('pnpm add ai')
    // a listener of your own runs too
    await the(clicks).should.equal(1)
    await block.read('isCopied').should.be.true()
    await block.read('copyLabel').should.equal('Copied')
    // the live region announces it
    await block.read('status').should.equal('Copied')
    await block.attributeOf(block.part('copy-status'), 'aria-live').should.equal('polite')
    await block.attributeOf('copyButton', 'data-copied').should.equal('true')
    await a11yAudit()

    await waitUntil(() => !block.isCopied, { timeout: 3000 })
    // two seconds later, it can copy again
    await block.read('copyLabel').should.equal('Copy')
    await block.read('status').should.equal('')
  })

  test('a refused copy leaves the button as it was; a disabled one does nothing', async function () {
    await render(
      <template>
        <CodeBlock @name="refused" as |b|>
          <b.Actions><b.CopyButton @value="one" /></b.Actions>
          <b.Content @code="one" />
        </CodeBlock>
        <CodeBlock @name="off" as |b|>
          <b.Actions><b.CopyButton @value="two" disabled={{true}} /></b.Actions>
          <b.Content @code="two" />
        </CodeBlock>
      </template>,
    )
    clipboard.refuse()
    const refused = new Block('refused')
    await refused.copy()
    await refused.read('isCopied').should.be.false()
    await refused.read('copyLabel').should.equal('Copy')
    clipboard.allow()

    const off = new Block('off')
    await off.read('canCopy').should.be.false()
    await off.copy().catch(() => undefined)
    // nothing was copied
    await the(clipboard.writes).should.eql([])
    await a11yAudit()
  })

  test('the copy button takes its labels, icons and look as arguments', async function () {
    await render(
      <template>
        <CodeBlock as |b|>
          <b.Actions>
            <b.CopyButton
              @value="x"
              @copyLabel="Copier"
              @copiedLabel="Copié"
              @copyIcon={{Clipboard}}
              @variant="outline"
              @size="icon-sm"
            />
          </b.Actions>
          <b.Content @code="x" />
        </CodeBlock>
      </template>,
    )
    const block = new Block()
    await block.read('copyLabel').should.equal('Copier')
    await block.classesOf('copyButton').should.include('jn-button-variant-outline')
    await block.classesOf('copyButton').should.include('jn-button-size-icon-sm')
    const before = block.copyIcon!.innerHTML
    await block.copy()
    await block.read('copyLabel').should.equal('Copié')
    await block.read('status').should.equal('Copié')
    // the icon changes
    await the(block.copyIcon!.innerHTML).should.not.equal(before)
    await a11yAudit()
  })

  test('floating actions: hidden until the block has focus, and reachable by keyboard', async function () {
    await render(
      <template>
        <CodeBlock as |b|>
          <b.Actions><b.CopyButton @value={{OUTPUT}} /></b.Actions>
          <b.Content @code={{OUTPUT}} />
        </CodeBlock>
      </template>,
    )
    const block = new Block()
    const actions = block.actions!
    await block.read('hasFloatingActions').should.be.true()
    // they float at the top end
    await block.styleOf('actions', 'position').should.equal('absolute')
    // top-2
    await the(px(await block.styleOf('actions', 'top'))).should.equal(8)
    const touch = matchMedia('(pointer: coarse)').matches
    if (!touch) {
      // hidden until hovered or focused
      await block.styleOf('actions', 'opacity').should.equal('0')
    }

    await block.focusContent()
    // the content takes focus, so a keyboard scrolls it
    await block.isFocusedAt('content').should.be.true()
    await waitUntil(() => getComputedStyle(actions).opacity === '1', { timeout: 1000 })
    // focus inside shows them
    await block.styleOf('actions', 'opacity').should.equal('1')

    await block.locate('copyButton').focus()
    // the button is in the tab order
    await block.isFocusedAt('copyButton').should.be.true()
    await a11yAudit()
  })

  test('keyboard: the content is a tab stop, unless you take it out', async function () {
    await render(
      <template>
        <CodeBlock @name="stop" as |b|><b.Content @code="a" /></CodeBlock>
        <CodeBlock @name="skip" as |b|><b.Content @code="b" tabindex="-1" /></CodeBlock>
      </template>,
    )
    const stop = new Block('stop')
    const skip = new Block('skip')
    await the(stop.content.tabIndex).should.equal(0)
    // tabindex="-1" removes the tab stop
    await the(skip.content.tabIndex).should.equal(-1)
    await stop.focusContent()
    if (stop.content.matches(':focus-visible')) {
      // the block shows a focus ring while its content has keyboard focus
      await stop.styleOf('element', 'box-shadow').should.not.equal('none')
    } else {
      // this browser gave programmatic focus no focus ring
      await the(true).should.be.true()
    }
    // the ring is on the block
    await stop.styleOf('content', 'outline-style').should.equal('none')
    await a11yAudit()
  })

  test('RTL: the header follows the page, and the code still reads left to right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div style="width: 400px">
            <CodeBlock as |b|>
              <b.Header>
                <b.Title>الطرفية</b.Title>
                <b.Actions><b.CopyButton @value="pnpm dev" /></b.Actions>
              </b.Header>
              <b.Content @code="pnpm dev" @lineNumbers={{true}} />
            </CodeBlock>
          </div>
        </DirectionProvider>
      </template>,
    )
    const block = new Block()
    const box = await block.boxOf()
    const title = await block.boxOf(block.part('title'))
    const actions = await block.boxOf('actions')
    // the title starts on the right, the actions end on the left
    await the(title.right).should.be.above(actions.right)
    // the actions sit at the left, the inline end
    await the(actions.left - box.left).should.be.below(20)
    await block.styleOf('content', 'direction').should.equal('ltr')
    // The code's own text, measured: it starts on the left, after the line number.
    const range = document.createRange()
    range.selectNodeContents(block.lineContent(block.parts('line')[0]!)!)
    const text = range.getBoundingClientRect()
    const content = await block.boxOf('content')
    // the code starts on the left
    await the(text.left - content.left).should.be.below(content.right - text.right)
    await a11yAudit()
  })

  test('@as and the part modifiers render the parts on other tags and your own elements', async function () {
    await render(
      <template>
        <CodeBlock @as="figure" as |b|>
          <b.Header @as="section">
            <a href="/files/route.ts" {{b.title}}>app/api/chat/route.ts</a>
          </b.Header>
          <b.Content @code="x" />
          <footer {{b.footer}}>end</footer>
        </CodeBlock>
      </template>,
    )
    const block = new Block()
    await block.tagNameOf('element').should.equal('figure')
    await block.tagNameOf('header').should.equal('section')
    await block.classesOf('header').should.include('jn-code-block-header')
    const title = block.part('title')
    await block.tagNameOf(title).should.equal('a')
    await block.attributeOf(title, 'href').should.equal('/files/route.ts')
    await block.classesOf(title).should.include('jn-code-block-title')
    await block.attributeOf(title, 'data-slot').should.equal('code-block-title')
    await block.read('title').should.equal('app/api/chat/route.ts')
    await block.tagNameOf('footer').should.equal('footer')
    await block.classesOf('footer').should.include('jn-code-block-footer')
    await a11yAudit()
  })

  test('highlightedCode highlights with Shiki, light and dark', async function () {
    const code = 'const answer = 42 // the answer'
    await render(
      <template>
        <CodeBlock @name="light" as |b|>
          <b.Content>{{#each (highlightedCode code "ts") as |line|}}<b.Line
                @code={{line}}
              />{{/each}}</b.Content>
        </CodeBlock>
        <div class="dark" style="background: var(--background); color: var(--foreground)">
          <CodeBlock @name="dark" as |b|>
            <b.Content>{{#each (highlightedCode code "typescript") as |line|}}<b.Line
                  @code={{line}}
                />{{/each}}</b.Content>
          </CodeBlock>
        </div>
      </template>,
    )
    const light = new Block('light')
    const dark = new Block('dark')
    // render waits for Shiki and the language
    await light.read('isHighlighted').should.be.true()
    // the text is unchanged
    await light.read('code').should.equal(code)
    const tokens = light.tokens(0)
    await the(tokens.map(token => token.text).join('')).should.eql(code)
    const keyword = tokens.find(token => token.text === 'const')!
    // GitHub light high contrast's keyword
    await the(keyword.color).should.equal('rgb(160, 17, 31)')
    const darkKeyword = dark.tokens(0).find(token => token.text === 'const')!
    // and its dark theme under .dark
    await the(darkKeyword.color).should.equal('rgb(255, 148, 146)')
    await light.attributeOf('token', 'style').should.match(/--shiki-light:#A0111F/)
    await a11yAudit()
  })

  test('a language that is not listed shows plain text; ansi renders terminal colours', async function () {
    const ansi = '\x1b[32m✓\x1b[39m passed\n\x1b[31m✗\x1b[39m failed'
    await render(
      <template>
        <CodeBlock @name="text" as |b|>
          <b.Content>{{#each (highlightedCode "plain words" "text") as |line|}}<b.Line
                @code={{line}}
              />{{/each}}</b.Content>
        </CodeBlock>
        <CodeBlock @name="ansi" as |b|>
          <b.Content>{{#each (highlightedCode ansi "ansi") as |line|}}<b.Line
                @code={{line}}
              />{{/each}}</b.Content>
        </CodeBlock>
      </template>,
    )
    const text = new Block('text')
    await text.read('isHighlighted').should.be.false()
    await text.read('code').should.equal('plain words')

    const terminal = new Block('ansi')
    await terminal.read('isHighlighted').should.be.true()
    // the escape codes are gone
    await terminal.read('code').should.equal('✓ passed\n✗ failed')
    const [tick] = terminal.tokens(0)
    const [cross] = terminal.tokens(1)
    await the(tick!.text).should.equal('✓')
    // green and red
    await the(tick!.color).should.not.equal(cross!.color)
    await a11yAudit()
  })

  test('while code streams in, finished lines keep their elements', async function () {
    class Stream {
      @tracked code = 'const a = 1\nconst b'
    }
    const stream = new Stream()
    await render(
      <template>
        <CodeBlock as |b|>
          <b.Content @lineNumbers={{true}}>
            {{#each (highlightedCode stream.code "ts") as |line|}}<b.Line @code={{line}} />{{/each}}
          </b.Content>
        </CodeBlock>
      </template>,
    )
    const block = new Block()
    await block.read('code').should.equal('const a = 1\nconst b')
    const first = block.parts('line')[0]

    stream.code = 'const a = 1\nconst b = 2\nconst c = "'
    await settled()
    await block.read('code').should.equal('const a = 1\nconst b = 2\nconst c = "')
    // the first line was not rendered again
    await the(block.parts('line')[0]).should.equal(first)
    await block.read('isHighlighted').should.be.true()
    await the(block.lines.map(line => line.number)).should.eql([1, 2, 3])

    stream.code = 'let x'
    await settled()
    // new code that does not continue the old starts over
    await block.read('code').should.equal('let x')
    await rerender()
    await a11yAudit()
  })

  test('highlightCode, plainLines, registerLanguage and configureHighlighter', async function () {
    const lines = await highlightCode('{"a": 1}\n', 'json')
    // a trailing newline is ignored
    await the(lines?.length).should.equal(1)
    await the(lines![0]!.every(token => token.style?.includes('--shiki-light'))).should.be.true()
    // not in the list
    await the(await highlightCode('x', 'cobol')).should.be.null()
    await the(await loadHighlighter('klingon')).should.be.null()
    await the(plainLines('a\n\nb')).should.eql([[{ content: 'a' }], [], [{ content: 'b' }]])

    await the(registeredLanguages()).should.include('ts')
    await the(registeredLanguages()).should.not.include('rs')
    registerLanguage('tiny', () => Promise.resolve({ default: [TINY] }), { aliases: ['tn'] })
    await the(registeredLanguages()).should.include('tn')
    const tiny = await highlightCode('fn main', 'TN')
    // a language of your own, by its alias, in any case
    await the(
      Boolean(tiny?.[0]?.some(token => token.content === 'fn' && token.style)),
    ).should.be.true()

    configureHighlighter({
      themes: {
        light: theme('mine-light', 'light', '#123456'),
        dark: () => Promise.resolve({ default: theme('mine-dark', 'dark', '#abcdef') }),
      },
    })
    const mine = await highlightCode('const a = 1', 'ts')
    const style = mine![0]!.find(token => token.content === 'const')!.style!
    // your themes, when you give them
    await the(style).should.include('--shiki-light:#123456')
    // as themes or loaders for them
    await the(style.toLowerCase()).should.include('--shiki-dark:#abcdef')
    configureHighlighter()
    const again = await highlightCode('const a = 1', 'ts')
    await the(again![0]!.find(token => token.content === 'const')!.style!).should.include('#A0111F')

    await render(
      <template>
        <CodeBlock as |b|>
          <b.Content>{{#each lines as |line|}}<b.Line @code={{line}} />{{/each}}</b.Content>
        </CodeBlock>
      </template>,
    )
    // lines highlighted ahead of time render too
    await new Block().read('isHighlighted').should.be.true()
    await a11yAudit()
  })

  test('the harness reads lines from a block of text, and fails clearly', async function (assert) {
    await render(
      <template>
        <CodeBlock @name="text" as |b|><b.Content @code={{TWO_LINES}} /></CodeBlock>
        <CodeBlock @name="bare" as |b|><b.Content><b.Line>yielded</b.Line></b.Content></CodeBlock>
      </template>,
    )
    const text = new Block('text')
    await text.read('lines').should.eql([
      { text: 'a', variant: 'default', number: null },
      { text: 'b', variant: 'default', number: null },
      { text: '', variant: 'default', number: null },
    ])
    // no title
    await text.read('title').should.be.null()
    await text.read('header').should.be.null()
    await text.read('copyButton').should.be.null()
    assert.throws(() => text.copyLabel, /no "copy-button" part found in code-block "text"/)
    // a line with a block
    await new Block('bare').read('code').should.equal('yielded')
    assert.throws(() => new Block('missing').element, /no code-block "missing" found/)
    await a11yAudit()
  })
})
