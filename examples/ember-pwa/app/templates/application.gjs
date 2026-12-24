import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { registerDestructor } from '@ember/destroyable'
import { LinkTo } from '@ember/routing'
import { Images, Inbox, Settings } from 'lucide'
import { AppShell, Icon, TabBar, TitleBar } from '@ember-joinery/ember'

export default class Application extends Component {
  // An installed desktop app can draw in the title bar, beside the window's controls.
  // A phone and a browser tab have no such overlay.
  overlay = navigator.windowControlsOverlay
  @tracked hasOverlay = this.overlay?.visible ?? false

  constructor(owner, args) {
    super(owner, args)
    const update = event => (this.hasOverlay = event.visible)
    this.overlay?.addEventListener('geometrychange', update)
    registerDestructor(this, () => this.overlay?.removeEventListener('geometrychange', update))
  }

  <template>
    <AppShell @fullscreen={{true}} @name="app" as |shell|>
      {{#if this.hasOverlay}}
        {{! The title bar is the page's banner, so the shell's header region is a plain element. }}
        <shell.Header @as="div" @material={{false}} @scrollEdge="none">
          <TitleBar
            @name="window"
            @controls="overlay"
            @variant="unified-compact"
            @scrollEdge="none"
            as |bar|
          >
            {{! Each screen has its own heading, so the name of the app is not one. }}
            <bar.Title @as="div">Joinery</bar.Title>
          </TitleBar>
        </shell.Header>
      {{/if}}
      <shell.Main>{{outlet}}</shell.Main>
      {{! The tab bar is the material, so the footer is not. }}
      <shell.Footer @material={{false}} @scrollEdge="none">
        <TabBar @name="tabs" as |bar|>
          <LinkTo @route="inbox" {{bar.item}}>
            <Icon @icon={{Inbox}} /><span>Inbox</span>
          </LinkTo>
          <LinkTo @route="library" {{bar.item}}>
            <Icon @icon={{Images}} /><span>Library</span>
          </LinkTo>
          <LinkTo @route="settings" {{bar.item}}>
            <Icon @icon={{Settings}} /><span>Settings</span>
          </LinkTo>
        </TabBar>
      </shell.Footer>
    </AppShell>
  </template>
}
