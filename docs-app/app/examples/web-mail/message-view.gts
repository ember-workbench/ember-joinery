import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { Archive, Forward, MailOpen, Reply, ReplyAll, Send, Trash2 } from 'lucide'
import { Avatar, Button, Icon, Textarea, Toolbar } from '@ember-joinery/ember'
import type { Message } from './data.ts'

const initials = (name: string) =>
  name
    .split(' ')
    .map(word => word[0])
    .join('')
    .slice(0, 2)

export interface MessageViewSignature {
  Args: { message: Message }
  Blocks: {
    /** The control before the toolbar: the split view's back button. */
    nav: []
  }
}

/**
 * The third column: a `Toolbar` of actions, the message, and a reply box. The toolbar is one tab
 * stop, and the arrow keys move in it.
 */
export default class MessageView extends Component<MessageViewSignature> {
  /** The id of the message that the user answered last. */
  @tracked repliedTo: string | undefined

  get replied(): boolean {
    return this.repliedTo === this.args.message.id
  }

  reply = (event: SubmitEvent) => {
    event.preventDefault()
    const form = event.currentTarget as HTMLFormElement
    if (!String(new FormData(form).get('reply') ?? '').trim()) return
    form.reset()
    this.repliedTo = this.args.message.id
  }

  <template>
    <div class="sticky top-0 z-10 flex items-center gap-1 border-b border-border bg-background p-2">
      {{yield to="nav"}}
      <Toolbar aria-label="Message actions" class="min-w-0 flex-1" as |t|>
        <t.Group aria-label="Answer">
          <Button
            @variant="ghost"
            @size="icon"
            class="max-md:size-11"
            aria-label="Reply"
            {{t.item}}
          >
            <Icon @icon={{Reply}} class="jn-rtl-flip" />
          </Button>
          <Button
            @variant="ghost"
            @size="icon"
            class="max-md:size-11"
            aria-label="Reply all"
            {{t.item}}
          >
            <Icon @icon={{ReplyAll}} class="jn-rtl-flip" />
          </Button>
          <Button
            @variant="ghost"
            @size="icon"
            class="max-md:size-11"
            aria-label="Forward"
            {{t.item}}
          >
            <Icon @icon={{Forward}} class="jn-rtl-flip" />
          </Button>
        </t.Group>
        <t.Separator />
        <t.Group aria-label="Organize">
          <Button
            @variant="ghost"
            @size="icon"
            class="max-md:size-11"
            aria-label="Archive"
            {{t.item}}
          >
            <Icon @icon={{Archive}} />
          </Button>
          <Button
            @variant="ghost"
            @size="icon"
            class="max-md:size-11"
            aria-label="Delete"
            {{t.item}}
          >
            <Icon @icon={{Trash2}} />
          </Button>
          <Button
            @variant="ghost"
            @size="icon"
            class="max-md:size-11"
            aria-label="Mark as unread"
            {{t.item}}
          >
            <Icon @icon={{MailOpen}} />
          </Button>
        </t.Group>
      </Toolbar>
    </div>
    <article class="flex flex-col gap-4 p-4 text-sm">
      {{! The shell's header holds the h1 (the mailbox). The subject is one level below. }}
      <h2 class="m-0 text-lg font-semibold" data-subject>{{@message.subject}}</h2>
      <div class="flex items-center gap-3">
        <Avatar class="size-9" as |avatar|>
          <avatar.Fallback class="bg-primary text-xs text-primary-foreground">
            {{initials @message.from}}
          </avatar.Fallback>
        </Avatar>
        <span class="grid min-w-0 flex-1 leading-tight">
          <span class="truncate font-medium">{{@message.from}}</span>
          <span class="truncate text-xs text-muted-foreground">{{@message.email}}</span>
        </span>
        <span class="text-xs text-muted-foreground tabular-nums">{{@message.time}}</span>
      </div>
      {{#each @message.body as |paragraph|}}
        <p class="m-0 leading-relaxed">{{paragraph}}</p>
      {{/each}}
    </article>
    <form class="flex flex-col gap-2 border-t border-border p-4" {{on "submit" this.reply}}>
      <Textarea
        @name="reply"
        name="reply"
        aria-label="Reply to {{@message.from}}"
        placeholder="Write a reply"
      />
      <div class="flex items-center gap-3">
        <Button type="submit" @size="sm" class="max-md:h-11">
          <Icon @icon={{Send}} class="jn-rtl-flip" />
          Send
        </Button>
        <span role="status" class="text-sm">
          {{#if this.replied}}Reply sent to {{@message.from}}.{{/if}}
        </span>
      </div>
    </form>
  </template>
}
