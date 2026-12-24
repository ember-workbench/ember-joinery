import { ShadowedHarness } from '@ember-joinery/test-support'

/** A `<Shadowed>`, with the elements that the tests render in its shadow root. */
export class Preview extends ShadowedHarness {
  /** The first `<p class="note">` in the shadow root, or `null`. */
  get note(): HTMLElement | null {
    return this.query('p.note')
  }

  /** The first paragraph in the shadow root, or `null`. */
  get paragraph(): HTMLElement | null {
    return this.query('p')
  }

  /** Every paragraph in the shadow root. */
  get paragraphs(): HTMLElement[] {
    return this.queryAll('p')
  }

  /** The first `<style>` in the shadow root: a copy that `@includeStyles` brings in, or `null`. */
  get styleCopy(): HTMLStyleElement | null {
    return this.query<HTMLStyleElement>('style')
  }

  /** The first button in the shadow root, or `null`. */
  get button(): HTMLButtonElement | null {
    return this.query<HTMLButtonElement>('button')
  }

  /** The track of the Zoetrope in the shadow root, or `null`. */
  get zoetropeTrack(): HTMLElement | null {
    return this.query('[data-jn-zoetrope-scroller]')
  }
}
