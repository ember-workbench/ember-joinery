import Component from '@glimmer/component'
import { service } from '@ember/service'
import { NavigationBar, NavigationStack } from '@ember-joinery/ember'

const not = value => !value

export default class LibraryScreen extends Component {
  @service router

  /** The name of the album on the detail screen. The list screen has no album. */
  get title() {
    return this.router.currentRoute?.attributes?.name ?? 'Library'
  }

  <template>
    {{!
      The nested routes are the stack: `library.index` is the list, and `library.album` is one
      level below it. The back button goes to the parent route.
    }}
    <NavigationStack @root="library" @name="library" as |stack|>
      <NavigationBar @name="library" @largeTitle={{not stack.canGoBack}} as |bar|>
        <bar.Leading><stack.BackButton /></bar.Leading>
        <bar.Title>{{this.title}}</bar.Title>
      </NavigationBar>
      {{outlet}}
    </NavigationStack>
  </template>
}
