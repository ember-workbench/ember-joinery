import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { array } from '@ember/helper'
import { on } from '@ember/modifier'
import { ArrowLeft } from 'lucide'
import { AppShell, Button, Icon } from '@ember-joinery/ember'
import { part, type PartModifier } from '@ember-joinery/primitives/part'
import InviteStep from './web-onboarding/invite-step.gts'
import PlanStep from './web-onboarding/plan-step.gts'
import StepIndicator from './web-onboarding/step-indicator.gts'
import WorkspaceStep from './web-onboarding/workspace-step.gts'
import { PLANS, STEPS, type PlanId } from './web-onboarding/data.ts'

const number = (index: number) => index + 1

export default class WebOnboarding extends Component {
  /** The step that shows, from 0. In an app, each step can be a route. */
  @tracked index = 0
  @tracked name = ''
  @tracked invites: string[] = ['']
  @tracked plan: PlanId = 'team'

  get step() {
    return STEPS[this.index]!
  }

  get isFirst(): boolean {
    return this.index === 0
  }

  get isLast(): boolean {
    return this.index === STEPS.length - 1
  }

  get isInvite(): boolean {
    return this.step.id === 'invite'
  }

  /** The steps the user can leave without an answer. */
  get canSkip(): boolean {
    return this.isInvite || this.step.id === 'plan'
  }

  get invitations(): string {
    const count = this.invites.filter(email => email.trim()).length
    return count === 1 ? '1 invitation' : `${count} invitations`
  }

  get planName(): string {
    return PLANS.find(plan => plan.id === this.plan)!.name
  }

  setName = (name: string): void => {
    this.name = name
  }

  setPlan = (plan: string): void => {
    this.plan = plan as PlanId
  }

  setInvite = (index: number, email: string): void => {
    this.invites = this.invites.map((invite, at) => (at === index ? email : invite))
  }

  addInvite = (): void => {
    this.invites = [...this.invites, '']
  }

  removeInvite = (index: number): void => {
    this.invites = this.invites.filter((_, at) => at !== index)
  }

  /** Whether the user changed the step. The first step does not take focus when the page loads. */
  #moved = false

  /** On each new heading: moves focus to it, so a screen reader reads the step. */
  focusHeading: PartModifier = part(() => ({
    element: heading => {
      if (this.#moved) heading.focus()
    },
  }))

  go(index: number): void {
    this.#moved = true
    this.index = Math.min(Math.max(index, 0), STEPS.length - 1)
  }

  back = (): void => this.go(this.index - 1)

  /** Continue and Skip. Save the step's answer before `go` in an app; Skip does not. */
  next = (event: Event): void => {
    event.preventDefault()
    this.go(this.index + 1)
  }

  <template>
    <AppShell as |shell|>
      <shell.Header class="justify-between px-4">
        <span class="text-sm font-semibold">Fernbank</span>
        <a
          href="#"
          class="flex min-h-11 items-center text-sm text-foreground underline-offset-4 hover:underline"
        >
          Sign out
        </a>
      </shell.Header>
      <shell.Main>
        {{!
          One column. On a phone it is as tall as the screen below the header, so the bar of
          buttons is at the bottom, and it stays there (sticky) when the step is long.
        }}
        <form
          class="mx-auto flex min-h-[calc(100dvh-var(--jn-app-shell-top))] w-full max-w-lg flex-col md:min-h-0 md:py-16 box-border"
          {{on "submit" this.next}}
        >
          <div class="flex flex-col gap-6 p-4 md:p-0">
            <StepIndicator @step={{number this.index}} @count={{STEPS.length}} />
            <div class="flex flex-col gap-1">
              {{! A new element for each step, so the modifier runs and focus moves to it. }}
              {{#each (array this.step) key="id" as |step|}}
                <h1
                  tabindex="-1"
                  class="m-0 text-2xl font-semibold tracking-tight outline-none"
                  {{this.focusHeading}}
                >{{step.title}}</h1>
              {{/each}}
              <p class="m-0 text-sm text-muted-foreground">{{this.step.lead}}</p>
            </div>
            {{#if this.isFirst}}
              <WorkspaceStep @name={{this.name}} @onName={{this.setName}} />
            {{else if this.isLast}}
              <dl class="m-0 grid grid-cols-[auto_minmax(0,1fr)] gap-x-6 gap-y-2 text-sm">
                <dt class="text-muted-foreground">Workspace</dt>
                <dd class="m-0 font-medium">{{if this.name this.name "Your team"}}</dd>
                <dt class="text-muted-foreground">Team</dt>
                <dd class="m-0 font-medium">{{this.invitations}}</dd>
                <dt class="text-muted-foreground">Plan</dt>
                <dd class="m-0 font-medium">{{this.planName}}</dd>
              </dl>
            {{else if this.isInvite}}
              <InviteStep
                @invites={{this.invites}}
                @onChange={{this.setInvite}}
                @onAdd={{this.addInvite}}
                @onRemove={{this.removeInvite}}
              />
            {{else}}
              <PlanStep @plan={{this.plan}} @onPlan={{this.setPlan}} />
            {{/if}}
          </div>
          {{!
            The buttons. On a phone this is a bar: a material, clear of the bottom safe area.
            From the md breakpoint it is a plain row in the column, and draws no glass.
          }}
          <div
            class="jn-material sticky bottom-0 z-10 mt-auto flex items-center gap-2 px-4 pt-3 pb-[calc(var(--jn-safe-bottom)+0.75rem)] md:static md:mt-8 md:border-0 md:bg-transparent md:p-0 md:before:hidden!"
            data-material="bar"
            data-scroll-edge="hard"
            data-scroll-edge-side="top"
            data-onboarding-actions
          >
            {{#unless this.isFirst}}
              <Button
                @name="back"
                @variant="outline"
                type="button"
                class="max-md:h-11"
                {{on "click" this.back}}
              >
                <Icon @icon={{ArrowLeft}} class="jn-rtl-flip" />
                Back
              </Button>
            {{/unless}}
            <span class="flex-1"></span>
            {{#if this.canSkip}}
              <Button
                @name="skip"
                @variant="ghost"
                type="button"
                class="max-md:h-11"
                {{on "click" this.next}}
              >Skip</Button>
            {{/if}}
            <Button @name="continue" type="submit" class="max-md:h-11">
              {{if this.isLast "Open workspace" "Continue"}}
            </Button>
          </div>
        </form>
      </shell.Main>
    </AppShell>
  </template>
}
