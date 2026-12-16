import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import type { RovingFocus } from '@ember-joinery/primitives/roving-focus'
import { Archive, Folder, Forward, ListFilter, Reply, SquarePen, Trash2 } from 'lucide'
import { Button, Icon, Input, ShellToolbarItems, Toolbar } from '@ember-joinery/ember'

export interface BottomBarSignature {
  Args: {
    /** Whether a message shows: the toolbar then has the actions of the message. */
    reading: boolean
    query: string
    unreadOnly: boolean
    onQuery: (query: string) => void
    onToggleUnread: () => void
    /** Takes the message that shows out of the inbox: Archive and Delete call it. */
    onRemove: () => void
    /** Whether the app has a shell rail: New message then goes to it. */
    rail?: boolean
  }
}

/**
 * The actions of a message. In the footer's toolbar, `@item` makes each one a toolbar item, and
 * the block (a spacer) goes between the two groups. In the rail, there is no `@item`.
 */
export const MessageActions: TOC<{
  Args: { onRemove: () => void; item?: RovingFocus['item'] }
  Blocks: { default: [] }
}> = <template>
  <Button
    @variant="ghost"
    @size="icon"
    class="size-11"
    aria-label="Archive"
    {{@item}}
    {{on "click" @onRemove}}
  >
    <Icon @icon={{Archive}} />
  </Button>
  <Button
    @variant="ghost"
    @size="icon"
    class="size-11"
    aria-label="Delete"
    {{@item}}
    {{on "click" @onRemove}}
  >
    <Icon @icon={{Trash2}} />
  </Button>
  <Button @variant="ghost" @size="icon" class="size-11" aria-label="Move to a folder" {{@item}}>
    <Icon @icon={{Folder}} />
  </Button>
  {{yield}}
  <Button @variant="ghost" @size="icon" class="size-11" aria-label="Reply" {{@item}}>
    <Icon @icon={{Reply}} class="jn-rtl-flip" />
  </Button>
  <Button @variant="ghost" @size="icon" class="size-11" aria-label="Forward" {{@item}}>
    <Icon @icon={{Forward}} class="jn-rtl-flip" />
  </Button>
</template>

/**
 * The content of the shell's footer: a toolbar. With the list, it has a filter, a button for a
 * new message, and the search field. With a message, it has the actions of that message. The
 * footer is the material, so the toolbar itself has no surface.
 */
const BottomBar: TOC<BottomBarSignature> = <template>
  {{#if @reading}}
    <Toolbar aria-label="Message" class="w-full px-2" as |tools|>
      <MessageActions @onRemove={{@onRemove}} @item={{tools.item}}><tools.Spacer /></MessageActions>
    </Toolbar>
  {{else}}
    {{! The field is the last control: it uses the arrow keys itself. }}
    <Toolbar aria-label="Mailbox" class="w-full px-2" as |tools|>
      <Button
        @variant="ghost"
        @size="icon"
        class="size-11"
        aria-label="Unread only"
        aria-pressed={{if @unreadOnly "true" "false"}}
        {{tools.item}}
        {{on "click" @onToggleUnread}}
      >
        <Icon @icon={{ListFilter}} />
      </Button>
      {{! On the Duo outer screen, the action goes to the shell's rail, out of the toolbar. }}
      <ShellToolbarItems>
        <Button
          @variant="ghost"
          @size="icon"
          class="size-11"
          aria-label="New message"
          {{(unless @rail tools.item)}}
        >
          <Icon @icon={{SquarePen}} />
        </Button>
      </ShellToolbarItems>
      <Input
        type="search"
        class="h-11 min-w-0 flex-1"
        aria-label="Search mail"
        placeholder="Search"
        @value={{@query}}
        @onValueChange={{@onQuery}}
        {{tools.item}}
      />
    </Toolbar>
  {{/if}}
</template>

export default BottomBar
