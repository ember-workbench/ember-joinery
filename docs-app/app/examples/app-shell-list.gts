import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { AppShell, RailTabs, ShellList, ShellSplit, ShellToolbarItems } from '@ember-joinery/ember'

const GROUPS = [
  {
    title: 'To fix',
    cafes: ['Kaffeehaus zum goldenen Löwen am Marktplatz, im ersten Stock, Eingang im Hof', 'Sol'],
  },
  {
    title: 'Toronto',
    cafes: ['Pilot Coffee', 'Cafe Ojo', 'Sam James', 'Rooster', 'Dark Horse', 'Neo', 'Hale'],
  },
  { title: 'Lisbon', cafes: ['Fabrica', 'Hello, Kristof', 'Copenhagen Coffee Lab', 'Buna'] },
]

const same = (a: string, b: string | undefined) => a === b

/** The cafes in groups. The header of a group stays at the top while its group is there. */
const Cafes: TOC<{ Args: { onChoose: (cafe: string) => void; chosen?: string } }> = <template>
  <ShellList @name="cafes" as |list|>
    {{#each GROUPS as |group|}}
      <list.Group @title={{group.title}} @count={{group.cafes.length}} as |rows|>
        {{#each group.cafes as |cafe|}}
          <rows.Row>
            <button
              type="button"
              aria-current={{if (same cafe @chosen) "true"}}
              {{on "click" (fn @onChoose cafe)}}
            >
              {{! A long name is cut with an ellipsis: it does not make the list wider. }}
              <rows.Text>{{cafe}}</rows.Text>
            </button>
          </rows.Row>
        {{/each}}
      </list.Group>
    {{/each}}
  </ShellList>
</template>

export default class AppShellList extends Component {
  @tracked step = 'cafe'
  @tracked cafe: string | undefined
  @tracked note = ''

  setStep = (step: string) => {
    this.step = step
    this.note = ''
  }

  choose = (cafe: string) => {
    this.cafe = cafe
    this.note = ''
  }

  /** A press on the locked step: the page says what the step needs. */
  refuse = () => (this.note = 'Choose a cafe first.')

  <template>
    {{! The wrapper clips the skip link, which waits above the shell until it has focus. }}
    <div class="overflow-hidden">
      <AppShell @fullscreen={{true}} class="h-120" as |shell|>
        <shell.Main class="p-4">
          <div class="mb-3 flex items-center gap-3">
            <ShellToolbarItems>
              {{! The Post step is locked until the user chooses a cafe. }}
              <RailTabs
                @name="steps"
                @label="Steps"
                @value={{this.step}}
                @onValueChange={{this.setStep}}
                @onLocked={{this.refuse}}
                as |tabs|
              >
                <tabs.Tab @value="cafe" @label="Cafe" />
                <tabs.Tab @value="post" @label="Post" @locked={{if this.cafe false true}} />
              </RailTabs>
            </ShellToolbarItems>
            <p class="m-0 text-sm text-muted-foreground" role="status">{{this.note}}</p>
          </div>
          {{! Open in landscape on the iPhone Duo, the list and the detail are side by side. }}
          <ShellSplit @name="cafes" as |split|>
            {{#if split.isSplit}}
              <split.List @label="Cafes">
                <Cafes @onChoose={{this.choose}} @chosen={{this.cafe}} />
              </split.List>
              <split.Detail @label="Cafe" class="p-4">
                <p>{{if this.cafe this.cafe "Choose a cafe to see it here."}}</p>
              </split.Detail>
            {{else}}
              <Cafes @onChoose={{this.choose}} @chosen={{this.cafe}} />
            {{/if}}
          </ShellSplit>
        </shell.Main>
      </AppShell>
    </div>
  </template>
}
