import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { on } from '@ember/modifier'
import { Button, StatusBar, WindowFrame } from '@ember-joinery/ember'

export default class StatusBarDemo extends Component {
  @tracked message = ''

  save = () => (this.message = 'Saved')

  <template>
    {{! Joinery's own: shadcn/ui has no StatusBar. }}
    <WindowFrame aria-label="Notes" class="max-w-xl" as |frame|>
      <frame.Body class="p-4">
        <Button @variant="outline" @size="sm" {{on "click" this.save}}>Save</Button>
      </frame.Body>
      <frame.StatusBar>
        <StatusBar as |bar|>
          <bar.Leading>
            <bar.Item>main</bar.Item>
            <bar.Item @live={{true}}>{{this.message}}</bar.Item>
          </bar.Leading>
          <bar.Trailing>
            <bar.Item>Line 12, Column 4</bar.Item>
            <bar.Item>UTF-8</bar.Item>
          </bar.Trailing>
        </StatusBar>
      </frame.StatusBar>
    </WindowFrame>
  </template>
}
