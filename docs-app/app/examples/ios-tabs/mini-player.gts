import { on } from '@ember/modifier'
import type { TOC } from '@ember/component/template-only'
import { Pause, Play } from 'lucide'
import { Button, Icon } from '@ember-joinery/ember'
import { NOW_PLAYING } from './data.ts'

export interface MiniPlayerSignature {
  Args: {
    playing: boolean
    onToggle: () => void
  }
}

/** The content of the tab bar's accessory: the current track, and a button to play or stop. */
const MiniPlayer: TOC<MiniPlayerSignature> = <template>
  <span class="min-w-0 flex-1 truncate">
    <span class="font-medium">{{NOW_PLAYING.title}}</span>
    ·
    {{NOW_PLAYING.artist}}
  </span>
  <Button
    @variant="ghost"
    @size="icon"
    class="-me-3 size-11 shrink-0 rounded-full"
    aria-label={{if @playing "Pause" "Play"}}
    {{on "click" @onToggle}}
  >
    <Icon @icon={{if @playing Pause Play}} />
  </Button>
</template>

export default MiniPlayer
