import { CheckboxHarness } from '@ember-joinery/test-support'

/** The checkbox harness, with the parts of its mark that these tests read. */
export class Box extends CheckboxHarness {
  /** The icon of its mark, or `null`. */
  get mark(): SVGSVGElement | null {
    return this.indicator?.querySelector('svg') ?? null
  }

  /** The path of that icon, or `null`. */
  get markPath(): SVGPathElement | null {
    return this.indicator?.querySelector('svg path') ?? null
  }

  /** How many paths its mark has. */
  get markPathCount(): number {
    return this.indicator?.querySelectorAll('svg path').length ?? 0
  }
}
