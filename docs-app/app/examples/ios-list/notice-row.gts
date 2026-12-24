import { fn } from '@ember/helper'
import type { TOC } from '@ember/component/template-only'
import { Ellipsis } from 'lucide'
import { Button, ContextMenu, DropdownMenu, Icon, Item } from '@ember-joinery/ember'
import type { Notice } from './data.ts'

export interface NoticeRowSignature {
  Args: {
    notice: Notice
    onToggleRead: (notice: Notice) => void
    onDelete: (notice: Notice) => void
  }
}

/**
 * A row with its actions in two menus of the same items, and no swipe: the More button, which
 * each user can see and press, and the menu of a right click or a long press.
 */
const NoticeRow: TOC<NoticeRowSignature> = <template>
  <ContextMenu as |context|>
    <context.Trigger class="block">
      <Item class="min-h-11 items-start rounded-none py-2 pe-1" as |item|>
        <item.Media class="mt-1.5 w-2">
          {{#if @notice.unread}}
            <span class="size-2 rounded-full bg-primary"></span>
            <span class="sr-only">Unread</span>
          {{/if}}
        </item.Media>
        <item.Content>
          <item.Title class={{if @notice.unread "font-semibold"}}>{{@notice.title}}</item.Title>
          <item.Description>{{@notice.text}}</item.Description>
        </item.Content>
        <item.Actions class="gap-0 self-center">
          <span class="text-xs text-muted-foreground">{{@notice.time}}</span>
          <DropdownMenu as |more|>
            <Button
              @variant="ghost"
              @size="icon"
              class="size-11"
              aria-label="More actions: {{@notice.title}}"
              {{more.trigger}}
            >
              <Icon @icon={{Ellipsis}} />
            </Button>
            <more.Content @align="end" class="min-w-44">
              <more.Item @onSelect={{fn @onToggleRead @notice}}>
                {{if @notice.unread "Mark as read" "Mark as unread"}}
              </more.Item>
              <more.Item @variant="destructive" @onSelect={{fn @onDelete @notice}}>
                Delete
              </more.Item>
            </more.Content>
          </DropdownMenu>
        </item.Actions>
      </Item>
    </context.Trigger>
    <context.Content class="min-w-44">
      <context.Item @onSelect={{fn @onToggleRead @notice}}>
        {{if @notice.unread "Mark as read" "Mark as unread"}}
      </context.Item>
      <context.Item @variant="destructive" @onSelect={{fn @onDelete @notice}}>
        Delete
      </context.Item>
    </context.Content>
  </ContextMenu>
</template>

export default NoticeRow
