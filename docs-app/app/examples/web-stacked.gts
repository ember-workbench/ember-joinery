import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { Plus } from 'lucide'
import { AppShell, Button, Icon, Page, ShellToolbarItems } from '@ember-joinery/ember'
import { isRTL } from '@ember-joinery/primitives/direction'
import { part } from '@ember-joinery/primitives/part'
import EmptyScreen from './web-stacked/empty-screen.gts'
import ProjectCards from './web-stacked/project-cards.gts'
import SiteFooter from './web-stacked/site-footer.gts'
import SiteHeader from './web-stacked/site-header.gts'
import { SCREENS, type Screen } from './web-stacked/data.ts'

/**
 * Top navigation only. The page scrolls, and the shell's header sticks to the top as a
 * material. The footer is plain: it does not stick, and it is not a material.
 */
export default class WebStacked extends Component {
  /** The screen that shows: a key of `SCREENS`. An app with a router has routes instead. */
  @tracked screen = 'home'

  /** Whether the text runs right to left. The Sheet's `@side` is physical, so it needs this. */
  @tracked rtl = false

  get current(): Screen {
    return SCREENS[this.screen]!
  }

  /** Shows a screen. A link gives its click, and the fragment link then goes nowhere. */
  navigate = (id: string, event?: Event) => {
    event?.preventDefault()
    this.screen = id
  }

  /** Reads the direction at the shell, and again each time a `dir` attribute changes. */
  watchDirection = part(() => ({
    element: element => {
      const read = () => {
        if (!this.isDestroying && isRTL(element) !== this.rtl) this.rtl = !this.rtl
      }
      // Not during this render, which has read `rtl` already.
      queueMicrotask(read)
      const observer = new MutationObserver(read)
      observer.observe(element.ownerDocument.documentElement, {
        attributes: true,
        attributeFilter: ['dir'],
        subtree: true,
      })
      return () => observer.disconnect()
    },
  }))

  <template>
    <AppShell {{this.watchDirection}} as |shell|>
      <shell.Header>
        <SiteHeader
          @shell={{shell}}
          @current={{this.screen}}
          @side={{if this.rtl "right" "left"}}
          @onNavigate={{this.navigate}}
        />
      </shell.Header>
      <shell.Main>
        <Page class="mx-auto w-full max-w-6xl" as |page|>
          <page.Header>
            <page.Title>{{this.current.title}}</page.Title>
            <page.Description>{{this.current.description}}</page.Description>
            {{#unless this.current.empty}}
              <page.Actions>
                <ShellToolbarItems>
                  <Button @size="sm" class="max-md:h-11">
                    <Icon @icon={{Plus}} />
                    New project
                  </Button>
                </ShellToolbarItems>
              </page.Actions>
            {{/unless}}
          </page.Header>
          <page.Body>
            {{#if this.current.empty}}
              <EmptyScreen
                @title={{this.current.empty.title}}
                @description={{this.current.empty.description}}
              />
            {{else}}
              <ProjectCards />
            {{/if}}
          </page.Body>
        </Page>
      </shell.Main>
      {{! A plain footer: the classes take the shell's sticky position and fixed height off. }}
      <shell.Footer
        @material={{false}}
        @scrollEdge="none"
        class="static h-auto border-t border-border pt-6 pb-[calc(1.5rem+var(--jn-safe-bottom))]"
      >
        <SiteFooter />
      </shell.Footer>
    </AppShell>
  </template>
}
