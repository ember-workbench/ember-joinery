import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { AppLauncher, Button, Icon } from '@ember-joinery/ember'
import { Mail } from 'lucide'

export default class AppLauncherContent extends Component {
  @tracked unread = 3

  read = () => (this.unread = 0)

  <template>
    {{! Joinery's own: shadcn/ui has no AppLauncher. }}
    <AppLauncher class="w-full max-w-sm" as |launcher|>
      <launcher.Group as |group|>
        <group.App as |app|>
          <app.Icon><Icon @icon={{Mail}} /></app.Icon>
          <app.Link href="#mail">Mail</app.Link>
          <app.Description>{{this.unread}} unread messages</app.Description>
          <Button @variant="outline" @size="sm" class="mt-2" {{on "click" this.read}}>
            Mark all as read
          </Button>
        </group.App>
      </launcher.Group>
    </AppLauncher>
  </template>
}
