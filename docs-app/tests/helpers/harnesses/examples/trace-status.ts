import { TraceHarness, type TraceLineHarness } from '@ember-joinery/test-support'

/** The trace, with the spinner of each line. */
export class StatusTrace extends TraceHarness {
  spinnerOf(line: TraceLineHarness): SVGSVGElement {
    return line.icons[0]!.querySelector('svg')!
  }
}
