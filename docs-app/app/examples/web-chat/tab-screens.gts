import type { TOC } from '@ember/component/template-only'
import { LogOut, Search } from 'lucide'
import { Avatar, Button, Empty, Icon, Input, Item } from '@ember-joinery/ember'
import { MENTIONS, USER } from './data.ts'

const is = (a: string, b: string) => a === b

/** The screens of the phone's other tabs: Mentions, Search and You. */
const TabScreens: TOC<{ Args: { tab: string } }> = <template>
  {{#if (is @tab "mentions")}}
    <ul aria-label="Mentions" class="m-0 flex list-none flex-col gap-2 p-4">
      {{#each MENTIONS as |mention|}}
        <li>
          <Item @variant="outline" @size="sm" as |item|>
            <item.Content>
              <item.Title>{{mention.from}} in {{mention.channel}}</item.Title>
              <item.Description>{{mention.text}}</item.Description>
            </item.Content>
            <item.Actions><span class="text-xs tabular-nums">{{mention.time}}</span></item.Actions>
          </Item>
        </li>
      {{/each}}
    </ul>
  {{else if (is @tab "search")}}
    <div class="flex flex-col gap-4 p-4">
      <Input
        type="search"
        aria-label="Search messages"
        placeholder="Search messages"
        class="h-11"
      />
      <Empty class="border border-dashed" as |e|>
        <e.Header>
          <e.Media @variant="icon"><Icon @icon={{Search}} /></e.Media>
          <e.Title>Search all conversations</e.Title>
          <e.Description>Type a word to find messages, files and people.</e.Description>
        </e.Header>
      </Empty>
    </div>
  {{else}}
    <div class="flex flex-col items-center gap-3 p-6 text-center">
      <Avatar class="size-16" as |avatar|>
        <avatar.Fallback class="bg-primary text-lg text-primary-foreground">
          {{USER.initials}}
        </avatar.Fallback>
      </Avatar>
      <p class="m-0 text-base font-semibold">{{USER.name}}</p>
      <p class="m-0 text-sm text-muted-foreground">{{USER.title}}</p>
      <Button @variant="outline" class="h-11">
        <Icon @icon={{LogOut}} class="jn-rtl-flip" />
        Sign out
      </Button>
    </div>
  {{/if}}
</template>

export default TabScreens
