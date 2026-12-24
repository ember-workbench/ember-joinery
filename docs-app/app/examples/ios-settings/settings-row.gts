import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { ChevronRight } from 'lucide'
import { Icon, Item } from '@ember-joinery/ember'

export interface SettingsRowSignature {
  Args: {
    title: string
    /** A second line below the title. */
    description?: string
    /** The current value, at the end of the row. */
    value?: string
    /** With it, the row is a link with a chevron that pushes a screen. It gets the click. */
    onPush?: (event: Event) => void
  }
  Blocks: {
    /** A control at the end of the row, such as a `Switch`. The row is then its label. */
    default: []
  }
}

// A row is 44px high or more, and has a line below it, but not the last row of a group.
const ROW =
  'min-h-11 rounded-none border-0 border-b border-border py-2 text-foreground no-underline last:border-b-0'

/**
 * A row of a `SettingsGroup`. It has one of three forms: a link that pushes a screen
 * (`@onPush`), the label of a control (a block), or a title with a value.
 */
const SettingsRow: TOC<SettingsRowSignature> = <template>
  {{#if @onPush}}
    <Item @as="a" @size="sm" href="#" class={{ROW}} {{on "click" @onPush}} as |item|>
      <item.Content>
        <item.Title>{{@title}}</item.Title>
        {{#if @description}}<item.Description>{{@description}}</item.Description>{{/if}}
      </item.Content>
      <item.Actions>
        <span class="text-sm text-muted-foreground">{{@value}}</span>
        <Icon @icon={{ChevronRight}} class="jn-rtl-flip size-4 text-muted-foreground" />
      </item.Actions>
    </Item>
  {{else if (has-block)}}
    <Item @as="label" @size="sm" class={{ROW}} as |item|>
      <item.Content>
        <item.Title>{{@title}}</item.Title>
        {{#if @description}}<item.Description>{{@description}}</item.Description>{{/if}}
      </item.Content>
      <item.Actions>{{yield}}</item.Actions>
    </Item>
  {{else}}
    <Item @size="sm" class={{ROW}} as |item|>
      <item.Content>
        <item.Title>{{@title}}</item.Title>
        {{#if @description}}<item.Description>{{@description}}</item.Description>{{/if}}
      </item.Content>
      <item.Actions>
        <span class="text-sm text-muted-foreground">{{@value}}</span>
      </item.Actions>
    </Item>
  {{/if}}
</template>

export default SettingsRow
