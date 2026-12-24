import Component from '@glimmer/component'
import { on } from '@ember/modifier'
import { ArrowUp } from 'lucide'
import {
  Avatar,
  Bubble,
  Icon,
  InputGroup,
  Inspector,
  Message,
  MessageScrollerProvider,
} from '@ember-joinery/ember'
import { initials, type Channel, type ChatMessage } from './data.ts'

const isChannel = (channel: Channel) => channel.kind === 'channel'

export interface ConversationSignature {
  Args: {
    channel: Channel
    messages: ChatMessage[]
    /** Called with the text of each message that the user sends. */
    onSend: (text: string) => void
  }
  Blocks: {
    /** The control before the title: the back button of a phone's stack. */
    leading: []
  }
}

/**
 * One conversation: a bar with its name, the messages, the composer, and an `Inspector` with the
 * details. The messages scroll under the bar, which is a material. The list of messages is a
 * log, so assistive technology announces each new message politely.
 */
export default class Conversation extends Component<ConversationSignature> {
  send = (event: SubmitEvent) => {
    event.preventDefault()
    const form = event.currentTarget as HTMLFormElement
    const text = String(new FormData(form).get('message') ?? '').trim()
    if (!text) return
    form.reset()
    this.args.onSend(text)
  }

  <template>
    <Inspector @name="details" @cookieName={{false}} @compactBreakpoint={{640}} as |inspector|>
      <inspector.Content class="relative flex flex-col overflow-hidden">
        <header
          class="jn-material absolute inset-x-0 top-0 z-10 flex h-[calc(3rem+var(--jn-safe-top))] items-center gap-2 border-b border-border px-3 pt-(--jn-safe-top)"
          data-material="bar"
          data-conversation-bar
        >
          {{yield to="leading"}}
          <h1 class="m-0 min-w-0 flex-1 truncate text-sm font-semibold">
            {{#if (isChannel @channel)}}<span aria-hidden="true"># </span>{{/if}}{{@channel.name}}
          </h1>
          {{! With a rail, the trigger is in it. }}
          <inspector.Toolbar><inspector.Trigger @label="Toggle the details" /></inspector.Toolbar>
          {{#unless inspector.hasToolbar}}
            <inspector.Trigger @label="Toggle the details" class="max-md:size-11" />
          {{/unless}}
        </header>
        <MessageScrollerProvider @autoScroll={{true}} as |s|>
          <s.Root class="min-h-0 flex-1">
            <s.Viewport @label="Messages in {{@channel.name}}">
              {{! The top padding keeps the first message clear of the bar. }}
              <s.Content class="gap-4 px-4 pt-[calc(4rem+var(--jn-safe-top))] pb-4">
                {{#each @messages key="id" as |message|}}
                  <s.Item @messageId={{message.id}}>
                    <Message @align={{if message.mine "end" "start"}} as |m|>
                      {{#unless message.mine}}
                        <m.Avatar>
                          <Avatar as |avatar|>
                            <avatar.Fallback class="bg-primary text-xs text-primary-foreground">
                              {{initials message.from}}
                            </avatar.Fallback>
                          </Avatar>
                        </m.Avatar>
                      {{/unless}}
                      <m.Content>
                        <m.Header>
                          {{if message.mine "You" message.from}},
                          {{message.time}}
                        </m.Header>
                        <Bubble @variant={{if message.mine "default" "muted"}} as |b|>
                          <b.Content>{{message.text}}</b.Content>
                        </Bubble>
                      </m.Content>
                    </Message>
                  </s.Item>
                {{/each}}
              </s.Content>
            </s.Viewport>
            <s.Button />
          </s.Root>
        </MessageScrollerProvider>
        <form
          class="border-t border-border p-3 md:pb-[calc(0.75rem+var(--jn-safe-bottom))]"
          {{on "submit" this.send}}
        >
          <InputGroup class="max-md:h-11" as |g|>
            <g.Input
              name="message"
              autocomplete="off"
              aria-label="Message {{@channel.name}}"
              placeholder="Message {{@channel.name}}"
            />
            <g.Addon @align="inline-end">
              <g.Button type="submit" @variant="default" @size="icon-xs" aria-label="Send">
                <Icon @icon={{ArrowUp}} />
              </g.Button>
            </g.Addon>
          </InputGroup>
        </form>
      </inspector.Content>
      <inspector.Pane @label="Conversation details" @material={{true}} as |pane|>
        <pane.Header><pane.Title>Details</pane.Title></pane.Header>
        <pane.Body class="flex flex-col gap-4 text-sm">
          <p class="m-0">{{@channel.topic}}</p>
          <section aria-labelledby="conversation-members">
            <h3 id="conversation-members" class="m-0 mb-2 text-xs font-medium">
              Members ({{@channel.members.length}})
            </h3>
            <ul class="m-0 flex list-none flex-col gap-2 p-0">
              {{#each @channel.members as |member|}}
                <li class="flex items-center gap-2">
                  <Avatar class="size-6" as |avatar|>
                    <avatar.Fallback class="bg-primary text-[0.625rem] text-primary-foreground">
                      {{initials member}}
                    </avatar.Fallback>
                  </Avatar>
                  {{member}}
                </li>
              {{/each}}
            </ul>
          </section>
        </pane.Body>
      </inspector.Pane>
    </Inspector>
  </template>
}
