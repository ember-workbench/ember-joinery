import { tracked } from '@glimmer/tracking'
import { isUndefined } from '@sindresorhus/is'
import { CODE_VARIANT_KEY } from '../code-variant.ts'

function read(): string | null {
  try {
    return localStorage.getItem(CODE_VARIANT_KEY)
  } catch {
    return null // Storage that the browser blocks.
  }
}

/** The chosen variant of all code blocks on the page, kept in `localStorage`. */
export class CodeVariantChoice {
  /** The choice of this page, when the browser blocks storage. */
  @tracked private local: string | null = null
  /** Changes when this tab or another tab saves a choice. */
  @tracked private version = 0

  constructor() {
    // A server render (such as Veneer's) has no window, and no other tab.
    if (isUndefined(globalThis.window)) return
    window.addEventListener('storage', event => {
      if (event.key === CODE_VARIANT_KEY || event.key === null) this.version++
    })
  }

  get value(): string | null {
    // Read both, so a change to either renders the blocks again.
    const local = this.local
    void this.version
    return read() ?? local
  }

  set value(name: string | null) {
    if (!name) return
    try {
      localStorage.setItem(CODE_VARIANT_KEY, name)
      this.version++
    } catch {
      this.local = name // Storage that the browser blocks: the choice stays for this page only.
    }
  }
}

let choice: CodeVariantChoice | undefined

/** The one choice of the page, made the first time a block asks for it. */
export const codeVariantChoice = (): CodeVariantChoice => (choice ??= new CodeVariantChoice())
