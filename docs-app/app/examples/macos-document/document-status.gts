import type { TOC } from '@ember/component/template-only'
import { Select, StatusBar } from '@ember-joinery/ember'
import { ENCODINGS } from './data.ts'

interface DocumentStatusSignature {
  Args: {
    /** The state of the document: `Saved` or `Not saved`. A live region announces a change. */
    message: string
    /** The place of the caret: `Line 3, Column 12`. */
    position: string
    /** The value of the current encoding. */
    encoding: string
    onEncodingChange: (value: string) => void
  }
}

/**
 * The status bar of the document. The message is a live item from the start, so assistive
 * technology announces each change of its text. On a phone the bar is 2.75rem high, for the
 * encoding control.
 */
const DocumentStatus: TOC<DocumentStatusSignature> = <template>
  <StatusBar class="max-md:[--status-bar-height:2.75rem]" as |bar|>
    <bar.Leading>
      <bar.Item @live={{true}}>{{@message}}</bar.Item>
    </bar.Leading>
    <bar.Trailing>
      <bar.Item>{{@position}}</bar.Item>
      <Select @value={{@encoding}} @onValueChange={{@onEncodingChange}} as |s|>
        <s.Trigger
          @size="sm"
          aria-label="Encoding"
          class="h-5 gap-1 border-0 bg-transparent px-1 text-xs text-foreground shadow-none max-md:h-11"
        >
          <s.Value />
        </s.Trigger>
        <s.Content>
          {{#each ENCODINGS as |encoding|}}
            <s.Item @value={{encoding.value}}>{{encoding.label}}</s.Item>
          {{/each}}
        </s.Content>
      </Select>
    </bar.Trailing>
  </StatusBar>
</template>

export default DocumentStatus
