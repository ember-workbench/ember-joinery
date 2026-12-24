import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, NavigationBar, NavigationStack } from '@ember-joinery/ember'

const CONTACTS = ['Ada Lovelace', 'Grace Hopper', 'Katherine Johnson']

export default class NavigationStackDemo extends Component {
  @tracked contact: string | undefined
  @tracked editing = false

  /** In an app, the routes are the stack. Here the depth comes from the component's state. */
  get depth(): number {
    if (!this.contact) return 0
    return this.editing ? 2 : 1
  }

  get title(): string {
    if (!this.contact) return 'Contacts'
    return this.editing ? 'Edit' : this.contact
  }

  get backLabel(): string | undefined {
    return this.editing ? this.contact : 'Contacts'
  }

  open = (contact: string) => (this.contact = contact)
  edit = () => (this.editing = true)

  back = () => {
    if (this.editing) this.editing = false
    else this.contact = undefined
  }

  <template>
    {{! Joinery's own: shadcn/ui has no navigation stack. }}
    <article class="h-80 w-full max-w-sm overflow-hidden rounded-xl border">
      <NavigationStack @name="contacts" @depth={{this.depth}} @onBack={{this.back}} as |stack|>
        <NavigationBar as |bar|>
          <bar.Leading><stack.BackButton @label={{this.backLabel}} /></bar.Leading>
          <bar.Title>{{this.title}}</bar.Title>
          {{#if this.contact}}
            {{#unless this.editing}}
              <bar.Trailing>
                <Button @name="edit" @variant="ghost" @size="sm" {{on "click" this.edit}}>
                  Edit
                </Button>
              </bar.Trailing>
            {{/unless}}
          {{/if}}
        </NavigationBar>
        {{#if this.editing}}
          <p class="p-4 text-sm text-muted-foreground">Change the details of {{this.contact}}.</p>
        {{else if this.contact}}
          <p class="p-4 text-sm text-muted-foreground">{{this.contact}}, at depth
            {{stack.depth}}.</p>
        {{else}}
          <ul class="divide-y px-2">
            {{#each CONTACTS as |contact|}}
              <li>
                <Button
                  @name={{contact}}
                  @variant="ghost"
                  class="w-full justify-start"
                  {{on "click" (fn this.open contact)}}
                >{{contact}}</Button>
              </li>
            {{/each}}
          </ul>
        {{/if}}
      </NavigationStack>
    </article>
  </template>
}
