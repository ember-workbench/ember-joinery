import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ChevronDown, ChevronUp, List, X } from 'lucide'
import { Button, Drawer, Icon, Item, type SnapPoint } from '@ember-joinery/ember'
import { PLACES, type Place } from './data.ts'

/** The detents: half of the screen, and all of it. */
const MEDIUM: SnapPoint = 0.5
const LARGE: SnapPoint = 1
const DETENTS: SnapPoint[] = [MEDIUM, LARGE]

const is = (a: Place, b: Place): boolean => a === b

export interface PlacesSheetSignature {
  Args: {
    selected: Place
    onSelect: (place: Place) => void
  }
}

/**
 * The button that opens the sheet, and the sheet: a drawer from the bottom with two detents.
 * It is not modal, so the map behind it stays in use. The sheet is a material.
 */
export default class PlacesSheet extends Component<PlacesSheetSignature> {
  @tracked detent: SnapPoint | null = MEDIUM

  get isLarge(): boolean {
    return this.detent === LARGE
  }

  setDetent = (detent: SnapPoint | null): void => {
    this.detent = detent
  }

  /** The button does what a drag of the handle does, for a user who cannot drag. */
  toggleDetent = (): void => {
    this.detent = this.isLarge ? MEDIUM : LARGE
  }

  /** It opens at the medium detent each time. */
  opened = (open: boolean): void => {
    if (open) this.detent = MEDIUM
  }

  <template>
    <Drawer
      @modal={{false}}
      @snapPoints={{DETENTS}}
      @activeSnapPoint={{this.detent}}
      @onActiveSnapPointChange={{this.setDetent}}
      @onOpenChange={{this.opened}}
      as |drawer|
    >
      <Button
        class="sticky bottom-[calc(1rem+var(--jn-safe-bottom))] z-10 mx-auto mb-4 h-11 w-fit rounded-full px-5 shadow-lg"
        {{drawer.trigger}}
      >
        <Icon @icon={{List}} />
        Show places
      </Button>
      {{! `fixed` again, because the class of a material sets a position. }}
      <drawer.Content
        class="jn-material fixed mx-auto h-full max-h-[97%] max-w-[30rem]"
        data-material="sheet"
      >
        <div class="flex items-start gap-1 ps-4 pe-2 pt-2">
          <div class="min-w-0 flex-1 py-1 text-start">
            <drawer.Title>Places nearby</drawer.Title>
            <drawer.Description class="text-foreground">
              {{PLACES.length}}
              places within 1 km
            </drawer.Description>
          </div>
          <Button
            @variant="ghost"
            @size="icon"
            class="size-11"
            aria-label={{if this.isLarge "Make the sheet smaller" "Make the sheet larger"}}
            {{on "click" this.toggleDetent}}
          >
            <Icon @icon={{if this.isLarge ChevronDown ChevronUp}} />
          </Button>
          <Button @variant="ghost" @size="icon" class="size-11" aria-label="Close" {{drawer.close}}>
            <Icon @icon={{X}} />
          </Button>
        </div>
        <ul
          class="m-0 min-h-0 flex-1 list-none overflow-y-auto p-0 pr-[var(--jn-safe-right)] pb-[var(--jn-safe-bottom)] pl-[var(--jn-safe-left)]"
        >
          {{#each PLACES as |place|}}
            <li class="border-t border-border">
              <Item
                @as="button"
                type="button"
                class="min-h-11 w-full rounded-none text-start aria-pressed:bg-accent"
                aria-pressed={{if (is place @selected) "true" "false"}}
                {{on "click" (fn @onSelect place)}}
                as |item|
              >
                <item.Content>
                  <item.Title>{{place.name}}</item.Title>
                  <item.Description class="text-foreground">
                    {{place.kind}}
                    ·
                    {{place.address}}
                  </item.Description>
                </item.Content>
                <item.Actions class="text-sm">{{place.distance}}</item.Actions>
              </Item>
            </li>
          {{/each}}
        </ul>
      </drawer.Content>
    </Drawer>
  </template>
}
