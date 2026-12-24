import { getRootElement } from '@ember/test-helpers'
import { RichTextEditorHarness } from '@ember-joinery/tiptap/test-support'

/** A rich text editor, with the elements that its harness has no getter for. */
export class EditorHarness extends RichTextEditorHarness {
  /** The box around the document (`data-slot="rich-text-editor-content"`). */
  get contentBox(): HTMLElement | null {
    return this.content.parentElement
  }

  /** The first Separator in the toolbar, or `null`. */
  get separator(): Element | null {
    return this.toolbar?.querySelector('[data-test-jn-part="separator"]') ?? null
  }

  /** The keys (`data-slot="kbd"`) in the open tooltips. */
  get tooltipKeys(): Element[] {
    return [...document.querySelectorAll('[data-slot="tooltip-content"] [data-slot="kbd"]')]
  }

  /** The first `<label>` in the test. */
  get labelElement(): HTMLLabelElement | null {
    return getRootElement().querySelector('label')
  }

  /** Whether a control is a disabled `<button>` (its `disabled` property). */
  isToolNativelyDisabled(name: string): boolean {
    return (this.tool(name) as HTMLButtonElement).disabled
  }
}
