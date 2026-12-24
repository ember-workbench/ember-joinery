import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, Label, NavigationBar, NavigationBarLargeTitle, Switch } from '@ember-joinery/ember'
import { applyAppearance, loadAppearance } from '../appearance'
import { updates } from '../service-worker'

export default class SettingsScreen extends Component {
  @tracked appearance = loadAppearance()

  set = (key, value) => {
    this.appearance = { ...this.appearance, [key]: value }
    applyAppearance(this.appearance)
  }

  <template>
    <NavigationBar @name="settings" @largeTitle={{true}} as |bar|>
      <bar.Title>Settings</bar.Title>
    </NavigationBar>
    <NavigationBarLargeTitle>Settings</NavigationBarLargeTitle>
    <ul class="divide-y divide-border px-4 text-sm">
      <li class="flex min-h-11 items-center justify-between gap-4 py-3">
        <Label for="glass">Glass bars</Label>
        <Switch
          id="glass"
          @name="glass"
          @checked={{this.appearance.glass}}
          @onCheckedChange={{fn this.set "glass"}}
        />
      </li>
      <li class="flex min-h-11 items-center justify-between gap-4 py-3">
        <Label for="reduce-transparency">Reduce transparency</Label>
        <Switch
          id="reduce-transparency"
          @name="reduce-transparency"
          @checked={{this.appearance.reduceTransparency}}
          @onCheckedChange={{fn this.set "reduceTransparency"}}
        />
      </li>
      {{#if updates.waiting}}
        <li class="flex min-h-11 items-center justify-between gap-4 py-3">
          <span>A new version is ready.</span>
          <Button @name="update" @size="sm" {{on "click" updates.apply}}>Update</Button>
        </li>
      {{/if}}
    </ul>
  </template>
}
