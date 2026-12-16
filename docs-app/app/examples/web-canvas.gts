import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { htmlSafe } from '@ember/template'
import { Share2 } from 'lucide'
import { AppShell, Button, Icon, ShellToolbarItems } from '@ember-joinery/ember'
import { part, type PartModifier } from '@ember-joinery/primitives/part'
import BoardColumn from './web-canvas/board-column.gts'
import ToolRail from './web-canvas/tool-rail.gts'
import ZoomControl from './web-canvas/zoom-control.gts'
import { CARDS, COLUMNS, type BoardCard, type ColumnId, type ToolId } from './web-canvas/data.ts'

/** Tailwind's `md` breakpoint: below it, the layout is the phone's. */
const PHONE = '(max-width: 47.99rem)'

export default class WebCanvas extends Component {
  @tracked cards = CARDS
  @tracked tool: ToolId = 'select'
  @tracked zoom = 100
  @tracked shared = false

  /** Whether the window is a phone's. The toolbar is then a row, so its arrow keys change. */
  @tracked isPhone = false

  /** Watches the window that the shell renders in, which in the guide is the preview's frame. */
  watchWidth: PartModifier = part(() => ({
    element: element => {
      const query = element.ownerDocument.defaultView?.matchMedia(PHONE)
      if (!query) return
      const measure = () => {
        if (!this.isDestroying) this.isPhone = query.matches
      }
      // Not in this render, which read the value already.
      queueMicrotask(measure)
      query.addEventListener('change', measure)
      return () => query.removeEventListener('change', measure)
    },
  }))

  cardsIn = (column: ColumnId): BoardCard[] => this.cards.filter(card => card.column === column)

  /** Moves a card to the end of another column. */
  move = (card: BoardCard, to: ColumnId): void => {
    this.cards = [...this.cards.filter(other => other !== card), { ...card, column: to }]
  }

  setTool = (tool: ToolId): void => {
    this.tool = tool
  }

  zoomBy = (step: number): void => {
    this.zoom = Math.min(150, Math.max(50, this.zoom + step))
  }

  get zoomStyle() {
    return htmlSafe(`zoom: ${this.zoom / 100}`)
  }

  share = (): void => {
    this.shared = true
  }

  <template>
    <AppShell
      @fullscreen={{true}}
      class="[--app-shell-header-height:3rem]"
      {{this.watchWidth}}
      as |shell|
    >
      <shell.Header class="justify-between gap-4 px-4">
        <h1 class="m-0 truncate text-sm font-semibold">Q3 launch board</h1>
        {{! With a rail, the main action goes to it. }}
        <ShellToolbarItems>
          <Button
            @name="share"
            @variant="outline"
            @size="sm"
            class="max-md:h-11"
            {{on "click" this.share}}
          >
            <Icon @icon={{Share2}} />
            {{if this.shared "Link copied" "Share"}}
          </Button>
        </ShellToolbarItems>
      </shell.Header>

      {{!
        The content does not scroll: the board inside it does, under the header and under the
        floating controls. So the content is out of the tab order, and the board is in it.
      }}
      <shell.Main tabindex="-1" class="relative overflow-hidden p-0">
        <ToolRail
          @tool={{this.tool}}
          @onTool={{this.setTool}}
          @horizontal={{this.isPhone}}
          class="absolute z-10 max-md:inset-x-0 max-md:bottom-[calc(var(--jn-safe-bottom)+0.75rem)] max-md:mx-auto max-md:w-fit md:start-3 md:top-[calc(var(--jn-app-shell-top)+0.75rem)]"
        />
        <div
          role="region"
          aria-label="Board"
          tabindex="0"
          class="absolute inset-0 overflow-auto px-4 pt-[calc(var(--jn-app-shell-top)+1rem)] pb-36 outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-inset max-md:snap-x max-md:snap-mandatory max-md:scroll-px-4 md:ps-20 md:pb-20"
        >
          <div class="flex w-max items-start gap-4" style={{this.zoomStyle}}>
            {{#each COLUMNS as |column|}}
              <BoardColumn
                @column={{column}}
                @cards={{this.cardsIn column.id}}
                @onMove={{this.move}}
              />
            {{/each}}
          </div>
        </div>
        <ZoomControl
          @zoom={{this.zoom}}
          @onZoom={{this.zoomBy}}
          class="absolute end-3 z-10 max-md:bottom-[calc(var(--jn-safe-bottom)+4.75rem)] md:bottom-3"
        />
      </shell.Main>
    </AppShell>
  </template>
}
