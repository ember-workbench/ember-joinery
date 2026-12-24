import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import {
  AlertDialog,
  AppShell,
  Avatar,
  Button,
  NavigationBar,
  NavigationBarLargeTitle,
  NavigationStack,
  Switch,
} from '@ember-joinery/ember'
import { part } from '@ember-joinery/primitives/part'
import ChoiceScreen from './ios-settings/choice-screen.gts'
import SettingsGroup from './ios-settings/settings-group.gts'
import SettingsRow from './ios-settings/settings-row.gts'
import {
  ACCOUNT,
  CHOICES,
  NOTES,
  NOTIFICATIONS,
  ON,
  PRIVACY,
  VALUES,
  VERSION,
  type Choice,
} from './ios-settings/data.ts'

/**
 * A settings screen: inset groups of rows, with switches, rows that push a screen of values,
 * and a destructive action that an alert confirms. It is the layout of a phone at each width:
 * on a wide window it is a centred column. The groups scroll under the bar.
 */
export default class IosSettings extends Component {
  /** The setting whose values show. An app with a router has a nested route instead. */
  @tracked choice: Choice | undefined

  @tracked values = VALUES
  @tracked on = ON
  @tracked notes = NOTES

  /** The shell's `<main>`, which scrolls. */
  main: HTMLElement | undefined

  keepMain = part<HTMLElement>(() => ({
    element: element => {
      this.main = element
      return () => (this.main = undefined)
    },
  }))

  get depth(): number {
    return this.choice ? 1 : 0
  }

  valueOf = (id: string): string => this.values[id] ?? ''

  isOn = (id: string): boolean => this.on.includes(id)

  /** A new screen starts at its top, and focus goes to the content: its control went. */
  arrive(): void {
    this.main?.scrollTo(0, 0)
    this.main?.focus()
  }

  push = (choice: Choice, event: Event): void => {
    event.preventDefault()
    this.choice = choice
    this.arrive()
  }

  back = (): void => {
    this.choice = undefined
    this.arrive()
  }

  choose = (id: string, value: string): void => {
    this.values = { ...this.values, [id]: value }
  }

  toggle = (id: string, on: boolean): void => {
    this.on = on ? [...this.on, id] : this.on.filter(other => other !== id)
  }

  deleteNotes = (): void => {
    this.notes = 0
  }

  <template>
    <AppShell
      @fullscreen={{true}}
      class="mx-auto max-w-[30rem] border-border min-[30rem]:border-x"
      as |shell|
    >
      <shell.Main {{this.keepMain}}>
        <NavigationStack
          @depth={{this.depth}}
          @onBack={{this.back}}
          @edgeSwipe={{false}}
          as |stack|
        >
          <NavigationBar @largeTitle={{if this.choice false true}} as |bar|>
            <bar.Leading>
              <stack.BackButton @label="Settings" class="h-11" />
            </bar.Leading>
            <bar.Title>{{if this.choice this.choice.title "Settings"}}</bar.Title>
          </NavigationBar>
          {{#unless this.choice}}
            <NavigationBarLargeTitle>Settings</NavigationBarLargeTitle>
          {{/unless}}
          {{! The bar keeps clear of the top inset. The content keeps clear of the others. }}
          <div
            class="flex flex-col gap-6 pt-2 pr-[calc(1rem+var(--jn-safe-right))] pb-[calc(2rem+var(--jn-safe-bottom))] pl-[calc(1rem+var(--jn-safe-left))]"
          >
            {{#if this.choice}}
              <ChoiceScreen
                @choice={{this.choice}}
                @value={{this.valueOf this.choice.id}}
                @onChange={{fn this.choose this.choice.id}}
              />
            {{else}}
              <SettingsGroup @title="Account" @header={{false}}>
                <div class="flex items-center gap-3 px-4 py-3">
                  <Avatar class="size-12" as |avatar|>
                    <avatar.Fallback class="bg-primary text-primary-foreground">
                      {{ACCOUNT.initials}}
                    </avatar.Fallback>
                  </Avatar>
                  <div class="min-w-0 flex-1">
                    <div class="truncate text-base font-semibold">{{ACCOUNT.name}}</div>
                    <div class="truncate text-sm text-muted-foreground">{{ACCOUNT.email}}</div>
                  </div>
                </div>
              </SettingsGroup>

              <SettingsGroup @title="General" @note="These settings apply to this device only.">
                {{#each CHOICES as |choice|}}
                  <SettingsRow
                    @title={{choice.title}}
                    @value={{this.valueOf choice.id}}
                    @onPush={{fn this.push choice}}
                  />
                {{/each}}
              </SettingsGroup>

              <SettingsGroup
                @title="Notifications"
                @note="The summary arrives each Monday at 08:00."
              >
                {{#each NOTIFICATIONS as |setting|}}
                  <SettingsRow @title={{setting.title}}>
                    <Switch
                      @checked={{this.isOn setting.id}}
                      @onCheckedChange={{fn this.toggle setting.id}}
                    />
                  </SettingsRow>
                {{/each}}
              </SettingsGroup>

              <SettingsGroup @title="Privacy">
                {{#each PRIVACY as |setting|}}
                  <SettingsRow @title={{setting.title}}>
                    <Switch
                      @checked={{this.isOn setting.id}}
                      @onCheckedChange={{fn this.toggle setting.id}}
                    />
                  </SettingsRow>
                {{/each}}
              </SettingsGroup>

              <SettingsGroup
                @title="Storage"
                @note="This removes the notes from this device and from your account."
              >
                <SettingsRow @title="Plan" @value={{ACCOUNT.plan}} />
                <SettingsRow @title="Version" @value={{VERSION}} />
                <SettingsRow @title="Notes on this device" @value="{{this.notes}}" />
                <AlertDialog as |alert|>
                  <Button
                    @variant="ghost"
                    class="h-11 w-full justify-start rounded-none px-3 text-destructive hover:text-destructive"
                    disabled={{if this.notes false true}}
                    {{alert.trigger}}
                  >Delete all notes</Button>
                  <alert.Content @size="sm">
                    <alert.Header>
                      <alert.Title>Delete all notes?</alert.Title>
                      <alert.Description>
                        This deletes
                        {{this.notes}}
                        notes from this device and from your account. You cannot get them back.
                      </alert.Description>
                    </alert.Header>
                    <alert.Footer>
                      <alert.Cancel @variant="outline">Cancel</alert.Cancel>
                      <alert.Action @variant="destructive" {{on "click" this.deleteNotes}}>
                        Delete
                      </alert.Action>
                    </alert.Footer>
                  </alert.Content>
                </AlertDialog>
              </SettingsGroup>
            {{/if}}
          </div>
        </NavigationStack>
      </shell.Main>
    </AppShell>
  </template>
}
