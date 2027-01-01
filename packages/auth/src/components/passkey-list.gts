import Component from '@glimmer/component'
import type Owner from '@ember/owner'
import { tracked } from '@glimmer/tracking'
import type { TOC } from '@ember/component/template-only'
import { on } from '@ember/modifier'
import { fn } from '@ember/helper'
import { waitForPromise } from '@ember/test-waiters'
import Alert from '@ember-joinery/ember/components/alert'
import Badge from '@ember-joinery/ember/components/badge'
import Button from '@ember-joinery/ember/components/button'
import Card from '@ember-joinery/ember/components/card'
import Item, { ItemGroup } from '@ember-joinery/ember/components/item'
import Spinner from '@ember-joinery/ember/components/spinner'
import { t, translate } from '@ember-joinery/primitives/i18n'
import { AuthError } from '../adapter.ts'
import type { CookieAdapter, Passkey } from '../cookie.ts'
import { messages } from '../messages.ts'
import { session } from '../session.ts'

export interface PasskeyListSignature {
  Args: {
    /** The list's name, for its harness (`data-test-jn-name`). */
    name?: string
  }
  Element: HTMLDivElement
}

/**
 * Lists, adds and removes the passkeys of the signed-in user. It needs a cookie adapter with
 * passkeys on, and renders nothing without one.
 *
 *   <PasskeyList />
 */
export default class PasskeyList extends Component<PasskeyListSignature> {
  @tracked passkeys: Passkey[] = []
  @tracked loaded = false
  @tracked adding = false
  @tracked cancelled = false
  @tracked failed: string | undefined
  /** The id of the passkey that is being removed. */
  @tracked removing: string | undefined
  /** The id of the passkey that this list added, for its "New" badge. */
  @tracked newId: string | undefined

  constructor(owner: Owner, args: PasskeyListSignature['Args']) {
    super(owner, args)
    void this.load()
  }

  get adapter(): CookieAdapter | undefined {
    const adapter = session(this).adapter as CookieAdapter | undefined
    return adapter?.transport === 'cookie' && adapter.passkeys ? adapter : undefined
  }

  get empty(): boolean {
    return this.loaded && this.passkeys.length === 0
  }

  load = async () => {
    // On the server there is no session cookie, so the list waits for the browser.
    if (!this.adapter || session(this).isServer) return
    try {
      this.passkeys = await waitForPromise(this.adapter.listPasskeys())
    } catch (e) {
      this.failed = (e as Error).message
    }
    if (!this.isDestroying) this.loaded = true
  }

  add = async () => {
    if (!this.adapter || this.adding) return
    this.adding = true
    this.cancelled = false
    this.failed = undefined
    try {
      const passkey = await waitForPromise(this.adapter.addPasskey())
      this.newId = passkey.id
      this.passkeys = [...this.passkeys, passkey]
    } catch (e) {
      if (e instanceof AuthError && e.code === 'cancelled') this.cancelled = true
      else this.failed = (e as Error).message
    } finally {
      if (!this.isDestroying) this.adding = false
    }
  }

  remove = async (passkey: Passkey) => {
    if (!this.adapter || this.removing) return
    this.removing = passkey.id
    this.failed = undefined
    try {
      await waitForPromise(this.adapter.removePasskey(passkey.id))
      this.passkeys = this.passkeys.filter(p => p.id !== passkey.id)
    } catch (e) {
      this.failed = (e as Error).message
    } finally {
      if (!this.isDestroying) this.removing = undefined
    }
  }

  removeLabel = (passkey: Passkey) =>
    translate(this, messages.removeNamedPasskey, { name: passkey.name })

  detail = (passkey: Passkey) => {
    const added = translate(this, messages.passkeyAdded, { date: passkey.createdAt })
    const used = passkey.lastUsedAt
      ? translate(this, messages.passkeyLastUsed, { date: passkey.lastUsedAt })
      : translate(this, messages.passkeyNotUsed)
    return `${added} · ${used}`
  }

  isNew = (passkey: Passkey) => passkey.id === this.newId

  <template>
    {{#if this.adapter}}
      <div data-test-jn="passkey-list" data-test-jn-name={{@name}} ...attributes>
        <Card as |c|>
          <c.Header>
            <c.Title>{{t messages.passkeysTitle}}</c.Title>
            <c.Description>{{t messages.passkeysDescription}}</c.Description>
          </c.Header>
          <c.Content>
            <ListAlerts @list={{this}} />
            <ItemGroup data-test-jn-part="passkeys">
              {{#each this.passkeys as |passkey|}}
                <PasskeyItem @list={{this}} @passkey={{passkey}} />
              {{/each}}
            </ItemGroup>
          </c.Content>
          <c.Footer>
            <AddButton @list={{this}} />
          </c.Footer>
        </Card>
      </div>
    {{/if}}
  </template>
}

interface PartSignature {
  Args: { list: PasskeyList }
}

interface PasskeyItemSignature {
  Args: { list: PasskeyList; passkey: Passkey }
}

/** The note for an empty list, and what went wrong. */
const ListAlerts: TOC<PartSignature> = <template>
  {{#if @list.empty}}
    <Alert role="status" data-test-jn-part="empty" as |a|>
      <a.Title>{{t messages.noPasskey}}</a.Title>
      <a.Description>{{t messages.noPasskeyHelp}}</a.Description>
    </Alert>
  {{/if}}
  {{#if @list.cancelled}}
    <Alert @variant="destructive" data-test-jn-part="cancelled" as |a|>
      <a.Title>{{t messages.passkeyNotAdded}}</a.Title>
      <a.Description>{{t messages.passkeyNotAddedHelp}}</a.Description>
    </Alert>
  {{/if}}
  {{#if @list.failed}}
    <Alert @variant="destructive" data-test-jn-part="passkey-error" as |a|>
      <a.Title>{{t messages.networkError}}</a.Title>
    </Alert>
  {{/if}}
</template>

/** A passkey: its name, when it was added and used, and the button that removes it. */
const PasskeyItem: TOC<PasskeyItemSignature> = <template>
  <Item
    @variant="outline"
    @size="sm"
    role="listitem"
    data-test-jn-part="passkey"
    as |i|
  >
    <i.Content>
      <i.Title>
        {{@passkey.name}}
        {{#if (@list.isNew @passkey)}}
          <Badge @variant="secondary">{{t messages.passkeyNew}}</Badge>
        {{/if}}
      </i.Title>
      <i.Description>{{@list.detail @passkey}}</i.Description>
    </i.Content>
    <i.Actions>
      <Button
        @variant="ghost"
        @size="sm"
        aria-label={{@list.removeLabel @passkey}}
        disabled={{if @list.removing true}}
        {{on "click" (fn @list.remove @passkey)}}
      >{{t messages.removePasskey}}</Button>
    </i.Actions>
  </Item>
</template>

/** The button that adds a passkey. */
const AddButton: TOC<PartSignature> = <template>
  <Button
    @variant="outline"
    type="button"
    disabled={{@list.adding}}
    data-test-jn-part="add"
    {{on "click" @list.add}}
  >
    {{#if @list.adding}}
      <Spinner />
      {{t messages.addingPasskey}}
    {{else}}
      {{t messages.addPasskey}}
    {{/if}}
  </Button>
</template>
