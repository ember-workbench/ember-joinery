import { ItemHarness } from '@ember-joinery/test-support'

/** A song, with the list item around it and the cover in its media. */
export class SongItem extends ItemHarness {
  get listItem(): HTMLElement {
    return this.element.parentElement!
  }

  get cover(): HTMLImageElement {
    return this.media.querySelector('img')!
  }
}
