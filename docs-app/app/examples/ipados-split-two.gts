import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { Plus } from 'lucide'
import {
  Button,
  Icon,
  NavigationBar,
  NavigationBarLargeTitle,
  ShellToolbarItems,
  SplitView,
  type SplitViewColumn,
} from '@ember-joinery/ember'
import CollectionList from './ipados-split-two/collection-list.gts'
import PlantList from './ipados-split-two/plant-list.gts'
import { GROUPS, PRODUCT, plantsIn, type Collection, type Plant } from './ipados-split-two/data.ts'

/**
 * A two-column split view that fills the window: a sidebar of collections and a detail. Each
 * column scrolls below its own navigation bar. A narrow view shows one column at a time.
 */
export default class IpadosSplitTwo extends Component {
  /** The collection that the detail shows. An app with a router has a route for each. */
  @tracked collection: Collection = GROUPS[0]!.collections[0]!

  get plants(): Plant[] {
    return plantsIn(this.collection)
  }

  /** Shows a collection. In a narrow view, the detail becomes the column on the screen. */
  open = (show: (column: SplitViewColumn) => void, collection: Collection, event: Event) => {
    event.preventDefault()
    this.collection = collection
    show('detail')
  }

  <template>
    <SplitView
      @mode="tile"
      @cookieName={{false}}
      @toolbar="auto"
      class="h-dvh bg-background text-foreground"
      as |view|
    >
      {{!
        On a screen with a rail, the sidebar toggle and "Add plant" go to the rail.
        Without a rail, they stay in the bar of the detail.
      }}
      <view.Toolbar><view.SidebarToggle class="size-11" /></view.Toolbar>
      {{!
        The sidebar's bar is the material, in the sidebar's colour: the list scrolls below it.
        So the column is not a material too.
      }}
      <view.Sidebar @label="Collections" @as="nav" class="bg-sidebar text-sidebar-foreground">
        <NavigationBar
          @name="collections"
          @largeTitle={{true}}
          class="[--jn-material-color:var(--sidebar)]"
          as |bar|
        >
          <bar.Title @as="h2">{{PRODUCT}}</bar.Title>
        </NavigationBar>
        <NavigationBarLargeTitle>{{PRODUCT}}</NavigationBarLargeTitle>
        <CollectionList @current={{this.collection}} @onPick={{fn this.open view.showColumn}} />
      </view.Sidebar>
      <view.Detail @label="Plants" @as="main">
        <NavigationBar @name="plants" @largeTitle={{true}} as |bar|>
          <bar.Leading>
            {{#unless view.hasToolbar}}<view.SidebarToggle class="size-11" />{{/unless}}
            <view.BackButton @label="Collections" class="size-11" />
          </bar.Leading>
          <bar.Title>{{this.collection.name}}</bar.Title>
          <bar.Trailing>
            <ShellToolbarItems>
              <Button @variant="ghost" @size="icon" class="size-11" aria-label="Add plant">
                <Icon @icon={{Plus}} />
              </Button>
            </ShellToolbarItems>
          </bar.Trailing>
        </NavigationBar>
        <NavigationBarLargeTitle>{{this.collection.name}}</NavigationBarLargeTitle>
        <PlantList @plants={{this.plants}} />
      </view.Detail>
    </SplitView>
  </template>
}
