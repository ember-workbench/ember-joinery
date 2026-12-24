/**
 * The `localStorage` key of the code variant that a reader chose. All sites on one origin (such
 * as ember-workbench.dev) share it, so one choice applies on each site.
 */
export const CODE_VARIANT_KEY = 'workbench:code-variant'

/** One variant of a code example, for `<CodeBlock @variants>`. */
export interface CodeVariant {
  /** Its name, unique in the block, which `localStorage` keeps: `veneer`. */
  name: string
  /** The text of its toggle item: `Veneer`. */
  label: string
  /** The code it shows and copies. */
  code: string
  /** The language for `highlightedCode`. Without it, the code is plain text. */
  lang?: string
  /** A line above the code, such as "No change on Veneer." */
  note?: string
}
