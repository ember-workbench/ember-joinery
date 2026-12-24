import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { ArrowRightLeft } from 'lucide'
import { Badge, Button, Card, DropdownMenu, Icon } from '@ember-joinery/ember'
import { COLUMNS, type BoardCard, type ColumnId } from './data.ts'

type Column = (typeof COLUMNS)[number]

const others = (column: Column) => COLUMNS.filter(other => other.id !== column.id)

/**
 * One column of the board: its name, its count and its cards. A card has no drag and drop. Its
 * "Move to" menu moves it, so the keyboard and a pointer do the same thing.
 */
const BoardColumn: TOC<{
  Args: {
    column: Column
    cards: BoardCard[]
    onMove: (card: BoardCard, to: ColumnId) => void
  }
  Element: HTMLElement
}> = <template>
  <section
    class="flex w-72 shrink-0 snap-start flex-col gap-3 rounded-xl bg-muted p-3 max-md:w-[calc(100vw-3rem)]"
    aria-labelledby="canvas-column-{{@column.id}}"
    data-canvas-column
    ...attributes
  >
    <h2
      id="canvas-column-{{@column.id}}"
      class="m-0 flex items-center justify-between px-1 text-sm font-medium"
    >
      <span>{{@column.name}}</span>
      <span class="tabular-nums">{{@cards.length}}</span>
    </h2>
    <ul class="m-0 flex list-none flex-col gap-2 p-0">
      {{#each @cards key="id" as |card|}}
        <li data-canvas-card>
          <Card @size="sm" as |c|>
            <c.Header>
              <c.Title @as="h3">{{card.title}}</c.Title>
              <c.Description>{{card.owner}}</c.Description>
              <c.Action>
                <DropdownMenu as |menu|>
                  <Button
                    @variant="ghost"
                    @size="icon-sm"
                    class="max-md:size-11"
                    aria-label="Move “{{card.title}}” to another column"
                    {{menu.trigger}}
                  >
                    <Icon @icon={{ArrowRightLeft}} />
                  </Button>
                  <menu.Content @align="end">
                    <menu.Group>
                      <menu.Label>Move to</menu.Label>
                      {{#each (others @column) as |other|}}
                        <menu.Item @onSelect={{fn @onMove card other.id}}>
                          {{other.name}}
                        </menu.Item>
                      {{/each}}
                    </menu.Group>
                  </menu.Content>
                </DropdownMenu>
              </c.Action>
            </c.Header>
            <c.Content>
              <Badge @variant="outline">{{card.tag}}</Badge>
            </c.Content>
          </Card>
        </li>
      {{/each}}
    </ul>
  </section>
</template>

export default BoardColumn
