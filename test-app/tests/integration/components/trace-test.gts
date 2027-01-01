import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'
import { render, settled } from '@ember/test-helpers'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ArrowUpRight, ChevronRight, ChevronsDown, FileText, Search, Terminal } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { VisuallyHidden } from '@ember-joinery/primitives/visually-hidden'
import {
  Dialog,
  Drawer,
  Icon,
  Popover,
  Sheet,
  Tooltip,
  TooltipProvider,
  Trace,
  TraceCollapsible,
  TraceDescription,
  TraceIcon,
  TraceLine,
  TraceTitle,
  type TraceLineStatus,
} from '@ember-joinery/ember'
import {
  TraceCollapsibleHarness,
  TraceHarness,
  TraceLineHarness,
  tab,
  the,
} from '@ember-joinery/test-support'
import { Line, Row } from 'test-app/tests/helpers/harnesses/components/trace'

const STATUSES: TraceLineStatus[] = ['error', 'running', 'pending']

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** The colour of the test's own body text, `[data-test-text]`. */
const bodyColor = () => new FixtureHarness('text').styleOf('element', 'color')

module('Integration | components | trace', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Trace @name="steps">
          <TraceLine @name="search" as |l|>
            <l.Icon><Icon @icon={{Search}} /></l.Icon>
            <l.Title>Searched for useChat</l.Title>
            <l.Description>8 results</l.Description>
          </TraceLine>
        </Trace>
      </template>,
    )
    const trace = new TraceHarness('steps')
    await trace.tagNameOf().should.equal('div')
    await trace.classesOf().should.include('jn-trace')
    await trace.attributeOf('element', 'data-slot').should.equal('trace')
    // it adds no role: each line takes its semantics from its wrapper
    await trace.attributeOf('element', 'role').should.be.null()
    const line = new TraceLineHarness('search')
    // a span: not a button, not a tab stop
    await line.tagNameOf().should.equal('span')
    await line.classesOf().should.include('jn-trace-line')
    await line.attributeOf('element', 'data-slot').should.equal('trace-line')
    // none for work that is done
    await line.attributeOf('element', 'data-status').should.be.null()
    await line.attributeOf('element', 'tabindex').should.be.null()
    const [icon] = line.icons
    await line.tagNameOf(icon!).should.equal('span')
    await line.classesOf(icon!).should.include('jn-trace-icon')
    await line.attributeOf(icon!, 'data-slot').should.equal('trace-icon')
    // decoration: the title is the name
    await line.attributeOf(icon!, 'aria-hidden').should.equal('true')
    await line.tagNameOf('titleElement').should.equal('span')
    await line.classesOf('titleElement').should.include('jn-trace-title')
    await line.attributeOf('titleElement', 'data-slot').should.equal('trace-title')
    const description = line.part('description')
    await line.tagNameOf(description).should.equal('span')
    await line.classesOf(description).should.include('jn-trace-description')
    await line.attributeOf(description, 'data-slot').should.equal('trace-description')
    await line.read('title').should.equal('Searched for useChat')
    await line.read('description').should.equal('8 results')
    await line.read('hasDescription').should.be.true()
    await line.read('text').should.equal('Searched for useChat 8 results')
    await line.read('status').should.be.null()
    // a line on its own reads as text
    await line.read('control').should.be.null()
    await trace.read('titles').should.eql(['Searched for useChat'])
    await a11yAudit()
  })

  test('the style sheet styles it: a muted row, its icon at 16px, a title that truncates', async function () {
    await render(
      <template>
        <p data-test-text>Body text</p>
        <div style="width: 240px">
          <Trace>
            <TraceLine @name="edit" as |l|>
              <l.Icon><Icon @icon={{FileText}} /></l.Icon>
              <l.Title>Edited components/settings/notification-preferences-form.tsx</l.Title>
              <l.Description>+48 −12</l.Description>
            </TraceLine>
          </Trace>
        </div>
      </template>,
    )
    const trace = new TraceHarness()
    await trace.styleOf('element', 'display').should.equal('flex')
    await trace.styleOf('element', 'flex-direction').should.equal('column')
    // gap-2
    await trace.styleOf('element', 'row-gap').should.equal('8px')

    const line = new Line('edit')
    await line.styleOf('element', 'display').should.equal('flex')
    await line.styleOf('element', 'align-items').should.equal('center')
    // gap-2
    await line.styleOf('element', 'column-gap').should.equal('8px')
    // text-sm
    await line.styleOf('element', 'font-size').should.equal('14px')
    // text-muted-foreground
    await line.styleOf('element', 'color').should.not.equal(await bodyColor())
    const icon = line.icons[0]!
    // size-4
    await the(px(await line.styleOf(icon, 'width'))).should.equal(16)
    await line.styleOf(icon, 'flex-shrink').should.equal('0')
    await line.styleOf('iconSvg', 'width').should.equal('16px')

    // truncate
    await line.styleOf('titleElement', 'overflow').should.equal('hidden')
    await line.styleOf('titleElement', 'text-overflow').should.equal('ellipsis')
    await line.styleOf('titleElement', 'white-space').should.equal('nowrap')
    // a long title is cut off
    await the(line.titleElement.scrollWidth).should.be.above(line.titleElement.clientWidth)
    const description = line.part('description')
    // the description doesn't truncate
    await line.styleOf(description, 'flex-shrink').should.equal('0')
    await line.styleOf(description, 'font-variant-numeric').should.equal('tabular-nums')
    // the line fits its container (max-w-full)
    await the((await line.boxOf()).width).should.not.be.above(240)
    await a11yAudit()
  })

  test('each status colours or dims the line, and a running title shimmers', async function () {
    await render(
      <template>
        <Trace>
          <TraceLine @name="done" as |l|><l.Title>Ran pnpm install</l.Title></TraceLine>
          {{#each STATUSES as |status|}}
            <TraceLine @status={{status}} @name={{status}} as |l|>
              <l.Title>A {{status}} step</l.Title>
            </TraceLine>
          {{/each}}
        </Trace>
      </template>,
    )
    const done = new TraceLineHarness('done')
    const error = new TraceLineHarness('error')
    const running = new TraceLineHarness('running')
    const pending = new TraceLineHarness('pending')
    await error.read('isError').should.be.true()
    await running.read('isRunning').should.be.true()
    await pending.read('isPending').should.be.true()
    await error.attributeOf('element', 'data-status').should.equal('error')

    // error: text-destructive
    await error.styleOf('element', 'color').should.not.equal(await done.styleOf('element', 'color'))
    // pending: opacity-60
    await pending.styleOf('element', 'opacity').should.equal('0.6')
    await done.styleOf('element', 'opacity').should.equal('1')

    // running: the title shimmers
    await running.styleOf('titleElement', 'background-image').should.not.equal('none')
    await running.styleOf('titleElement', 'background-clip').should.equal('text')
    await done.styleOf('titleElement', 'background-image').should.equal('none')
    await a11yAudit()
  })

  test('the parts render alone, and as modifiers on your own elements', async function () {
    await render(
      <template>
        <TraceLine @name="own" as |l|>
          <TraceIcon><Icon @icon={{Search}} /></TraceIcon>
          <TraceTitle>Searched for minimumReleaseAge</TraceTitle>
          <TraceDescription>2 results</TraceDescription>
          <em {{l.title}}>emphasised</em>
        </TraceLine>
      </template>,
    )
    const line = new TraceLineHarness('own')
    await the(line.parts('title')).should.have.length(2)
    const own = line.parts('title')[1]!
    await line.tagNameOf(own).should.equal('em')
    await line.classesOf(own).should.include('jn-trace-title')
    await line.attributeOf(own, 'data-slot').should.equal('trace-title')
    await line.read('description').should.equal('2 results')
    await line.attributeOf(line.icons[0]!, 'aria-hidden').should.equal('true')
    await a11yAudit()
  })

  test('a link or a trigger around a line is styled by the trace, and is the tab stop', async function () {
    await render(
      <template>
        <Trace>
          <a href="#docs">
            <TraceLine @name="docs" as |l|>
              <l.Icon><Icon @icon={{FileText}} /></l.Icon>
              <l.Title>Read apps/v4/lib/docs.ts</l.Title>
              <l.Icon><Icon @icon={{ChevronRight}} /></l.Icon>
            </TraceLine>
          </a>
          <a href="https://docs.astro.build" target="_blank" rel="noopener noreferrer">
            <TraceLine @name="astro" as |l|>
              <l.Title>
                Install Astro
                <VisuallyHidden>(opens in a new tab)</VisuallyHidden>
              </l.Title>
              <l.Icon><Icon @icon={{ArrowUpRight}} /></l.Icon>
            </TraceLine>
          </a>
        </Trace>
      </template>,
    )
    const docs = new TraceLineHarness('docs')
    const astro = new TraceLineHarness('astro')
    await docs.read('isLink').should.be.true()
    await docs.read('href').should.equal('#docs')
    await docs.read('opensInNewTab').should.be.false()
    await astro.read('opensInNewTab').should.be.true()
    await astro.read('title').should.equal('Install Astro (opens in a new tab)')

    // the trace lays out what wraps a line
    await docs.styleOf('control', 'display').should.equal('flex')
    // rounded-md, for the focus ring
    await docs.styleOf('control', 'border-radius').should.equal('8px')
    // no underline, as under preflight
    await docs.styleOf('control', 'text-decoration-line').should.equal('none')
    // w-fit: as wide as its line
    await the((await docs.boxOf('control')).width).should.be.below(300)
    // in a link: a pointer
    await docs.styleOf('element', 'cursor').should.equal('pointer')

    const indicator = docs.icons[1]!
    // an icon after the title sits closer: -ms-1
    await the(px(await docs.styleOf(indicator, 'margin-inline-start'))).should.equal(-4)

    await tab()
    // Tab reaches the link, not the line
    await docs.isFocusedAt('control').should.be.true()
    // with a focus ring (focus-visible:ring-3)
    await docs.styleOf('control', 'box-shadow').should.not.equal('none')
    await a11yAudit()
  })

  test("an overlay's trigger around a line is styled by the trace, through the overlay's root", async function () {
    // Radix's roots render no element, so upstream's trigger is the trace's own child. Joinery's
    // are an element with display: contents in between, which trace.css looks through.
    await render(
      <template>
        <Trace class="w-96">
          <Dialog as |d|>
            <d.Trigger>
              <TraceLine @name="dialog" as |l|>
                <l.Icon><Icon @icon={{Search}} /></l.Icon>
                <l.Title>Searched the web for cache keys</l.Title>
                <l.Icon><Icon @icon={{ChevronRight}} /></l.Icon>
              </TraceLine>
            </d.Trigger>
            <d.Content>
              <d.Title>Searched the web for cache keys</d.Title>
            </d.Content>
          </Dialog>
          <Sheet as |s|>
            <s.Trigger>
              <TraceLine @name="sheet" as |l|>
                <l.Icon><Icon @icon={{FileText}} /></l.Icon>
                <l.Title>Edited README.md</l.Title>
              </TraceLine>
            </s.Trigger>
            <s.Content>
              <s.Title>README.md</s.Title>
            </s.Content>
          </Sheet>
          <Drawer as |d|>
            <d.Trigger>
              <TraceLine @name="drawer" as |l|>
                <l.Icon><Icon @icon={{Terminal}} /></l.Icon>
                <l.Title>Ran pnpm build</l.Title>
              </TraceLine>
            </d.Trigger>
            <d.Content>
              <d.Title>pnpm build</d.Title>
            </d.Content>
          </Drawer>
          <Popover as |p|>
            <p.Trigger>
              <TraceLine @name="popover" as |l|>
                <l.Title>Read 3 sources</l.Title>
              </TraceLine>
            </p.Trigger>
            <p.Content>Three sources.</p.Content>
          </Popover>
          <TooltipProvider>
            <Tooltip as |t|>
              <t.Trigger>
                <TraceLine @name="tooltip" as |l|>
                  <l.Title>Thought for 4s</l.Title>
                </TraceLine>
              </t.Trigger>
              <t.Content>Four seconds</t.Content>
            </Tooltip>
          </TooltipProvider>
          <div>
            <button type="button">
              <TraceLine @name="nested" as |l|>
                <l.Title>Not the trace's: in a box of its own</l.Title>
              </TraceLine>
            </button>
          </div>
        </Trace>
      </template>,
    )
    for (const name of ['dialog', 'sheet', 'drawer', 'popover', 'tooltip']) {
      const line = new TraceLineHarness(name)
      // its trigger wraps the line
      await line.tagNameOf('control').should.equal('button')
      // flex, as the trace's own child is
      await line.styleOf('control', 'display').should.equal('flex')
      // w-fit, as wide as its line, not the trace
      await the((await line.boxOf('control')).width).should.equal((await line.boxOf()).width)
      // rounded-md, for the focus ring
      await line.styleOf('control', 'border-radius').should.equal('8px')
      // text-start
      await line.styleOf('control', 'text-align').should.equal('start')

      await tab()
      // Tab reaches its trigger
      await line.isFocusedAt('control').should.be.true()
      // no browser outline
      await line.styleOf('control', 'outline-style').should.equal('none')
      // the trace's focus ring (focus-visible:ring-3) instead
      await line.styleOf('control', 'box-shadow').should.not.equal('none')
    }

    // a trigger in a box of its own is not the trace’s to style
    await new TraceLineHarness('nested').styleOf('control', 'display').should.not.equal('flex')
    await a11yAudit()
  })

  test('a collapsible row: closed by default, opened and closed by its trigger', async function () {
    await render(
      <template>
        <TraceCollapsible @name="node" as |c|>
          <c.Trigger>
            <TraceLine as |l|>
              <l.Icon><Icon @icon={{Terminal}} /></l.Icon>
              <l.Title>Ran node --version</l.Title>
            </TraceLine>
          </c.Trigger>
          <c.Content>v24.18.0</c.Content>
        </TraceCollapsible>
      </template>,
    )
    const row = new Row('node')
    await row.classesOf().should.include('jn-trace-collapsible')
    await row.attributeOf('element', 'data-slot').should.equal('trace-collapsible')
    await row.attributeOf('element', 'data-state').should.equal('closed')
    await row.tagNameOf('trigger').should.equal('button')
    await row.attributeOf('trigger', 'type').should.equal('button')
    await row.classesOf('trigger').should.include('jn-trace-collapsible-trigger')
    await row.classesOf('trigger').should.include('group/trace-collapsible-trigger')
    await row.attributeOf('trigger', 'data-slot').should.equal('trace-collapsible-trigger')
    await row.attributeOf('trigger', 'aria-expanded').should.equal('false')
    await row.classesOf('indicator').should.include('jn-trace-icon')
    await row.attributeOf('indicator', 'data-slot').should.equal('trace-icon')
    await row.attributeOf('indicator', 'aria-hidden').should.equal('true')
    await row.classesOf('content').should.include('jn-trace-collapsible-content')
    await row.attributeOf('content', 'hidden').should.not.be.null()
    await row.attributeOf('content', 'data-slot').should.equal('trace-collapsible-content')
    await row.read('controlsContent').should.be.true()
    // named by its line
    await row.read('label').should.equal('Ran node --version')
    await row.line.read('title').should.equal('Ran node --version')
    await row.read('text').should.equal('')
    await row.read('isOpen').should.be.false()

    await row.open()
    await row.read('isOpen').should.be.true()
    await row.read('text').should.equal('v24.18.0')
    await row.attributeOf('element', 'data-state').should.equal('open')
    await row.classesOf('inner').should.include('jn-trace-collapsible-content-inner')
    // the line's control is the trigger
    await the(row.line.control === row.trigger).should.be.true()

    await row.close()
    await row.read('isOpen').should.be.false()
    await settled()
    // hidden again once its exit is done
    await row.read('isShown').should.be.false()
    await a11yAudit()
  })

  test('the row follows the disclosure pattern from the keyboard', async function () {
    // The trigger is a native <button>: Tab reaches it, and Enter and Space press it, as the
    // browser does for any button (a test presses it with a click, which is what they send).
    await render(
      <template>
        <TraceCollapsible @name="node" as |c|>
          <c.Trigger>
            <TraceLine as |l|><l.Title>Ran node --version</l.Title></TraceLine>
          </c.Trigger>
          <c.Content>v24.18.0</c.Content>
        </TraceCollapsible>
      </template>,
    )
    const row = new TraceCollapsibleHarness('node')
    await tab()
    // Tab reaches the trigger
    await row.isFocusedAt('trigger').should.be.true()
    // a native button
    await row.tagNameOf('trigger').should.equal('button')
    await row.toggle()
    // pressing it opens the row
    await row.read('isOpen').should.be.true()
    // focus stays on the trigger
    await row.isFocusedAt('trigger').should.be.true()
    await row.toggle()
    // and pressing it again closes it
    await row.read('isOpen').should.be.false()
    await tab()
    // the closed content holds no tab stop
    await row.isFocusedAt('trigger').should.be.false()
    await a11yAudit()
  })

  test('the style sheet styles the row: a muted trigger, a turning chevron, indented content', async function () {
    await render(
      <template>
        <p data-test-text>Body text</p>
        <TraceCollapsible @name="node" @defaultOpen={{true}} as |c|>
          <c.Trigger>
            <TraceLine as |l|><l.Title>Ran node --version</l.Title></TraceLine>
          </c.Trigger>
          <c.Content>v24.18.0</c.Content>
        </TraceCollapsible>
      </template>,
    )
    const row = new TraceCollapsibleHarness('node')
    // The chevron turns with a transition; read where it ends up.
    row.indicator.style.transitionDuration = '0s'
    await row.styleOf('trigger', 'display').should.equal('flex')
    // gap-1
    await row.styleOf('trigger', 'column-gap').should.equal('4px')
    // rounded-md
    await row.styleOf('trigger', 'border-radius').should.equal('8px')
    await row.styleOf('trigger', 'cursor').should.equal('pointer')
    // no button background
    await row.styleOf('trigger', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    // no button border
    await row.styleOf('trigger', 'border-top-width').should.equal('0px')
    // no button padding
    await row.styleOf('trigger', 'padding-top').should.equal('0px')
    // text-muted-foreground
    await row.styleOf('trigger', 'color').should.not.equal(await bodyColor())
    // @defaultOpen starts it open
    await row.read('isOpen').should.be.true()
    // the chevron turns a quarter while open
    await row.styleOf('indicator', 'rotate').should.equal('90deg')
    const inner = row.content.firstElementChild
    // border-s
    await row.styleOf(inner, 'border-inline-start-width').should.equal('1px')
    // ps-4
    await row.styleOf(inner, 'padding-inline-start').should.equal('16px')
    // ms-[calc(--spacing(2)-1px)]
    await row.styleOf(inner, 'margin-inline-start').should.equal('7px')
    // mt-2
    await row.styleOf(inner, 'margin-top').should.equal('8px')
    await row.styleOf('content', 'overflow').should.equal('hidden')

    await row.close()
    await settled()
    // and back
    await row.styleOf('indicator', 'rotate').should.equal('none')
    await a11yAudit()
  })

  test('controlled: @open and @onOpenChange, and a row that errors colours its trigger', async function () {
    class State {
      @tracked open = false
      changes: boolean[] = []
      onOpenChange = (open: boolean) => {
        this.changes.push(open)
        this.open = open
      }
    }
    const state = new State()
    await render(
      <template>
        <TraceCollapsible
          @name="lint"
          @open={{state.open}}
          @onOpenChange={{state.onOpenChange}}
          as |c|
        >
          <c.Trigger>
            <TraceLine @status="error" as |l|><l.Title>Failed to run pnpm lint</l.Title></TraceLine>
          </c.Trigger>
          <c.Content>2 problems</c.Content>
        </TraceCollapsible>
        <p data-test-text>Body text</p>
      </template>,
    )
    const row = new TraceCollapsibleHarness('lint')
    await row.read('isOpen').should.be.false()
    state.open = true
    await settled()
    // the caller opens it
    await row.read('isOpen').should.be.true()
    await row.toggle()
    // the trigger asks to close it
    await the(state.changes).should.eql([false])
    await row.read('isOpen').should.be.false()
    await row.line.read('isError').should.be.true()
    // has-[[data-status=error]]:text-destructive
    await row.styleOf('trigger', 'color').should.not.equal(await bodyColor())
    await a11yAudit()
  })

  test('the chevron can be replaced', async function () {
    await render(
      <template>
        <TraceCollapsible @name="row" as |c|>
          <c.Trigger @icon={{ChevronsDown}}>
            <TraceLine as |l|><l.Title>Thought</l.Title></TraceLine>
          </c.Trigger>
          <c.Content>Checked the lockfile.</c.Content>
        </TraceCollapsible>
      </template>,
    )
    const row = new Row('row')
    await row.classesOf('chevron').should.include('lucide')
    // chevrons-down
    await row.read('chevronPaths').should.equal(2)
    await a11yAudit()
  })

  test('nested rows: the harness finds every line and row, in order', async function () {
    await render(
      <template>
        <TraceCollapsible @name="turn" @defaultOpen={{true}} as |c|>
          <c.Trigger>
            <TraceLine @status="running" as |l|><l.Title>Looking into the slow deploy</l.Title></TraceLine>
          </c.Trigger>
          <c.Content>
            <Trace @name="steps">
              <TraceCollapsible @name="search" as |s|>
                <s.Trigger>
                  <TraceLine as |l|><l.Title>Searched for the build log</l.Title></TraceLine>
                </s.Trigger>
                <s.Content>vercel.com</s.Content>
              </TraceCollapsible>
              <a href="#deploys">
                <TraceLine as |l|><l.Title>Read the last twelve deploys</l.Title></TraceLine>
              </a>
            </Trace>
          </c.Content>
        </TraceCollapsible>
      </template>,
    )
    const steps = new TraceHarness('steps')
    await steps
      .read('titles')
      .should.eql(['Searched for the build log', 'Read the last twelve deploys'])
    await steps.read('collapsibles').should.have.length(1)
    await steps.collapsible('search').line.read('title').should.equal('Searched for the build log')
    await steps.line({ index: 1 }).read('isLink').should.be.true()
    const turn = new TraceCollapsibleHarness('turn')
    await turn.line.read('isRunning').should.be.true()
    // its own line, not a nested one
    await turn.line.read('title').should.equal('Looking into the slow deploy')
    await steps.collapsible('search').open()
    await steps.collapsible('search').read('text').should.equal('vercel.com')
    await a11yAudit()
  })

  test('right to left, the content indents from the right', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <div dir="rtl" style="width: 320px">
            <TraceCollapsible @name="row" @defaultOpen={{true}} as |c|>
              <c.Trigger>
                <TraceLine as |l|>
                  <l.Icon><Icon @icon={{Terminal}} /></l.Icon>
                  <l.Title>شغّل node --version</l.Title>
                </TraceLine>
              </c.Trigger>
              <c.Content>v24.18.0</c.Content>
            </TraceCollapsible>
          </div>
        </DirectionProvider>
      </template>,
    )
    const row = new TraceCollapsibleHarness('row')
    const inner = row.content.firstElementChild
    // the border on the right
    await row.styleOf(inner, 'border-right-width').should.equal('1px')
    await row.styleOf(inner, 'border-left-width').should.equal('0px')
    await row.styleOf(inner, 'padding-right').should.equal('16px')
    const icon = await row.line.boxOf(row.line.icons[0]!)
    const title = await row.line.boxOf('titleElement')
    // the icon starts the line, on the right
    await the(icon.left).should.be.above(title.left)
    await row.styleOf('trigger', 'text-align').should.equal('start')
    await a11yAudit()
  })

  test('a running title stays still when the reader prefers less motion', async function () {
    // `motion-reduce:shimmer-none` can't be toggled from a test, so check the rule is there.
    await render(
      <template>
        <TraceLine @status="running" @name="build" as |l|><l.Title>Running pnpm build</l.Title></TraceLine>
      </template>,
    )
    const line = new TraceLineHarness('build')
    const reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches
    const animation = await line.styleOf('titleElement', 'animation-name')
    // it animates unless motion is reduced
    await the(animation === 'none').should.equal(reduce)
    // the title still says what is happening
    await line.read('title').should.equal('Running pnpm build')
    await a11yAudit()
  })
})
