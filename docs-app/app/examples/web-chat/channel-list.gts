import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { AtSign, Hash } from 'lucide'
import { Icon } from '@ember-joinery/ember'
import { CHANNELS, type Channel } from './data.ts'

const current = (id: string, channel: string | undefined) => (id === channel ? 'page' : undefined)
const ofKind = (kind: Channel['kind']) => CHANNELS.filter(channel => channel.kind === kind)
const isChannel = (channel: Channel) => channel.kind === 'channel'

export interface ChannelListSignature {
  Args: {
    /** The id of the conversation that shows. A phone's list has no current conversation. */
    current?: string
    /** Shows a conversation. It gets the click, to stop the link. */
    onChannel: (id: string, event?: Event) => void
  }
}

const Links: TOC<{
  Args: ChannelListSignature['Args'] & { kind: Channel['kind']; label: string }
}> = <template>
  <div>
    <h2 class="m-0 px-3 pb-1 text-xs font-medium">{{@label}}</h2>
    <ul aria-label={{@label}} class="m-0 flex list-none flex-col gap-1 p-0">
      {{#each (ofKind @kind) as |channel|}}
        <li>
          <a
            href="#"
            aria-current={{current channel.id @current}}
            class="flex min-h-9 items-center gap-2 rounded-md px-3 text-sm text-foreground no-underline hover:bg-accent aria-[current=page]:bg-accent aria-[current=page]:font-medium max-md:min-h-11"
            {{on "click" (fn @onChannel channel.id)}}
          >
            <Icon @icon={{if (isChannel channel) Hash AtSign}} class="size-4" />
            <span class="flex-1 truncate" data-name>{{channel.name}}</span>
            {{#if channel.unread}}
              <span class="text-xs font-semibold tabular-nums">
                {{channel.unread}}
                <span class="sr-only">unread</span>
              </span>
            {{/if}}
          </a>
        </li>
      {{/each}}
    </ul>
  </div>
</template>

/**
 * The conversations: the channels, then the direct messages. The desktop layout shows the list
 * in the sidebar. The phone layout shows it as the first screen of the Chats tab.
 */
const ChannelList: TOC<ChannelListSignature> = <template>
  <div class="flex flex-col gap-4 p-2">
    <Links @kind="channel" @label="Channels" @current={{@current}} @onChannel={{@onChannel}} />
    <Links @kind="dm" @label="Direct messages" @current={{@current}} @onChannel={{@onChannel}} />
  </div>
</template>

export default ChannelList
