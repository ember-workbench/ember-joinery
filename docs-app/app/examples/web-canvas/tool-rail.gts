import type { TOC } from '@ember/component/template-only'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { Button, Icon, Toolbar } from '@ember-joinery/ember'
import { TOOLS, type ToolId } from './data.ts'

const pressed = (tool: ToolId, current: ToolId) => (tool === current ? 'true' : 'false')

/**
 * The floating toolbar: a material over the board. It is a column at the inline start of a
 * wide window, and a row at the bottom of a phone. The caller sets its position with classes.
 */
const ToolRail: TOC<{
  Args: {
    tool: ToolId
    onTool: (tool: ToolId) => void
    /** Whether it is a row (a phone) and not a column. */
    horizontal: boolean
  }
  Element: HTMLDivElement
}> = <template>
  <Toolbar
    @orientation={{if @horizontal "horizontal" "vertical"}}
    aria-label="Tools"
    class="jn-material rounded-xl border p-1 shadow-md"
    data-material="popover"
    ...attributes
    as |t|
  >
    {{#each TOOLS as |tool|}}
      <Button
        @variant="ghost"
        @size="icon"
        class="max-md:size-11 aria-pressed:bg-accent"
        aria-label={{tool.label}}
        aria-pressed={{pressed tool.id @tool}}
        {{t.item}}
        {{on "click" (fn @onTool tool.id)}}
      >
        <Icon @icon={{tool.icon}} />
      </Button>
    {{/each}}
  </Toolbar>
</template>

export default ToolRail
