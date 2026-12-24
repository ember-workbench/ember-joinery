import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Share, SquarePen } from 'lucide'
import {
  Button,
  Icon,
  Input,
  ShellToolbarItems,
  SplitView,
  TitleBar,
  WindowFrame,
} from '@ember-joinery/ember'
import NoteList from './macos-sidebar/note-list.gts'
import SourceList from './macos-sidebar/source-list.gts'
import { FOLDERS, GROUPS, NOTES, type FolderGroup, type Note } from './macos-sidebar/data.ts'

/**
 * The room for the window's own controls. `none`: a browser tab. `start`: a macOS Electron or
 * Tauri window with a hidden title bar. `overlay`: an installed desktop PWA.
 */
const controls: 'none' | 'start' | 'overlay' = 'none'

/** Whether the sidebar shows beside the detail. If not, the detail is at the window's start. */
const besideSidebar = (isCompact: boolean, visibility: string) => !isCompact && visibility === 'all'

const count = (notes: Note[]) => (notes.length === 1 ? '1 note' : `${notes.length} notes`)

/**
 * Sidebar and content: a source list that runs the full height of the window, and the notes of
 * the current folder. The window is the viewport, as in Electron.
 */
export default class MacosSidebar extends Component {
  /** The id of the folder that shows. An app with a router has a route for each folder. */
  @tracked folder = 'all'

  /** The text of the filter field. */
  @tracked filter = ''

  @tracked notes = NOTES

  /** The sections of the list: a folder stays if its name, or the name of a child, matches. */
  get groups(): FolderGroup[] {
    const text = this.filter.trim().toLowerCase()
    if (!text) return GROUPS
    const matches = (title: string) => title.toLowerCase().includes(text)
    return GROUPS.map(group => ({
      ...group,
      folders: group.folders
        .map(folder => ({
          ...folder,
          children: folder.children?.filter(child => matches(folder.title) || matches(child.title)),
        }))
        .filter(folder => matches(folder.title) || folder.children?.length),
    })).filter(group => group.folders.length)
  }

  get current() {
    return FOLDERS[this.folder]!
  }

  /** The notes of the current folder and of the folders in it. */
  get shown(): Note[] {
    const { folder, notes } = this
    if (folder === 'all') return notes.filter(note => note.folder !== 'deleted')
    if (folder === 'favourites') return notes.filter(note => note.favourite)
    return notes.filter(note => this.current.shows.includes(note.folder))
  }

  setFilter = (event: Event) => (this.filter = (event.target as HTMLInputElement).value)

  /**
   * Shows a folder. A link gives its click, and the fragment link then goes nowhere. `show`
   * is the split view's `showColumn`: on a phone it moves the stack to the notes.
   */
  navigate = (show: (column: 'detail') => void, id: string, event: Event) => {
    event.preventDefault()
    this.folder = id
    show('detail')
  }

  addNote = () => {
    const note: Note = {
      id: `new-${this.notes.length}`,
      folder: this.folder,
      title: 'Untitled note',
      excerpt: 'No text yet.',
      date: 'Now',
      favourite: this.folder === 'favourites',
    }
    this.notes = [note, ...this.notes]
  }

  <template>
    <WindowFrame @fill={{true}} as |frame|>
      <frame.Body class="overflow-hidden">
        {{! An app removes @cookieName: the view then keeps its widths and its visibility. }}
        <SplitView @cookieName={{false}} as |view|>
          {{! On the iPhone Duo outer screen, the window has a rail. The sidebar toggle and
               the note actions go there. }}
          <view.Toolbar><view.SidebarToggle /></view.Toolbar>
          <view.Sidebar @as="nav" @label="Folders" @material={{true}} @defaultWidth={{240}}>
            <div class="flex h-full flex-col">
              {{! Not a material of its own: it shows the sidebar that it is on. }}
              <TitleBar
                @name="sidebar"
                @controls={{controls}}
                @scrollEdge="none"
                data-jn-material="opaque"
                class="flex-none [--jn-material-color:transparent]"
                as |bar|
              >
                <bar.Center>
                  <Input
                    type="search"
                    aria-label="Filter folders"
                    placeholder="Filter"
                    value={{this.filter}}
                    class="h-8 max-md:h-11"
                    {{on "input" this.setFilter}}
                  />
                </bar.Center>
              </TitleBar>
              <div class="min-h-0 flex-1 overflow-y-auto">
                <SourceList
                  @groups={{this.groups}}
                  @current={{this.folder}}
                  @onNavigate={{fn this.navigate view.showColumn}}
                />
              </div>
            </div>
          </view.Sidebar>
          <view.Detail @as="main" @label="Notes">
            <TitleBar
              @name="main"
              @controls={{if (besideSidebar view.isCompact view.visibility) "none" controls}}
              class="sticky top-0 z-10"
              as |bar|
            >
              <bar.Leading>
                {{#unless view.hasToolbar}}<view.SidebarToggle />{{/unless}}
                <view.BackButton class="max-md:size-11" />
              </bar.Leading>
              <bar.Title @subtitle={{count this.shown}}>
                {{this.current.title}}
              </bar.Title>
              <bar.Trailing>
                <ShellToolbarItems>
                  <Button
                    @variant="ghost"
                    @size="icon-sm"
                    aria-label="New note"
                    class="max-md:size-11"
                    {{on "click" this.addNote}}
                  >
                    <Icon @icon={{SquarePen}} />
                  </Button>
                  <Button
                    @variant="ghost"
                    @size="icon-sm"
                    aria-label="Share"
                    class="max-md:size-11"
                  >
                    <Icon @icon={{Share}} />
                  </Button>
                </ShellToolbarItems>
              </bar.Trailing>
            </TitleBar>
            <NoteList @notes={{this.shown}} />
          </view.Detail>
        </SplitView>
      </frame.Body>
    </WindowFrame>
  </template>
}
