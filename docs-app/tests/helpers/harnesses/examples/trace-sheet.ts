import { SheetHarness } from '@ember-joinery/test-support'

/** The sheet, with the files that it lists. */
export class FilesSheet extends SheetHarness {
  get files(): HTMLLIElement[] {
    return Array.from(this.content?.querySelectorAll('li') ?? [])
  }
}
