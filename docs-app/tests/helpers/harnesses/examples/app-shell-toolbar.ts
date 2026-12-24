import { AppShellHarness } from '@ember-joinery/test-support'

/** The studio's shell: a page object, with the trigger of its sidebar. */
export class Studio extends AppShellHarness {
  /** Whether the header holds the sidebar trigger. */
  get headerHasTrigger(): boolean {
    return this.header.querySelector('[data-sidebar="trigger"]') !== null
  }
}
