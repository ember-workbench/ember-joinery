import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { AppShell, NavigationBar, ShellToolbarItems } from '@ember-joinery/ember'
import AddPlaceCover from './ios-sheet/add-place-cover.gts'
import PlaceMap from './ios-sheet/place-map.gts'
import PlacesSheet from './ios-sheet/places-sheet.gts'
import { PLACES, type Place } from './ios-sheet/data.ts'

/**
 * Sheets over a map: a sheet from the bottom with a medium and a large detent, which leaves
 * the map in use, and a cover of the full screen. It is the layout of a phone at each width:
 * on a wide window it is a centred column. The map scrolls under the bar.
 */
export default class IosSheet extends Component {
  /** The place that the map and the sheet show as selected. */
  @tracked selected = PLACES[0]!

  select = (place: Place): void => {
    this.selected = place
  }

  <template>
    <AppShell
      @fullscreen={{true}}
      class="mx-auto max-w-[30rem] border-border min-[30rem]:border-x"
      as |shell|
    >
      <shell.Main>
        <NavigationBar as |bar|>
          <bar.Title>Nearby</bar.Title>
          <bar.Trailing>
            {{! On the Duo outer screen, the action goes to the shell's rail. }}
            <ShellToolbarItems><AddPlaceCover /></ShellToolbarItems>
          </bar.Trailing>
        </NavigationBar>
        <PlaceMap @selected={{this.selected}} @onSelect={{this.select}}>
          <PlacesSheet @selected={{this.selected}} @onSelect={{this.select}} />
        </PlaceMap>
      </shell.Main>
    </AppShell>
  </template>
}
