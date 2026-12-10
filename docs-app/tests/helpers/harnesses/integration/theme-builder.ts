import { getRootElement, triggerEvent, waitFor } from '@ember/test-helpers'
import {
  ButtonHarness,
  Harness,
  InputHarness,
  NativeSelectHarness,
  SwitchHarness,
  scrollIntoView,
} from '@ember-joinery/test-support'

const demo = (name: string) => `[data-test-theme-demo="${name}"]`

/** The builder's controls, by the `@name` each is given, and the demos it shows. */
export class Builder extends Harness {
  /** The style switcher. */
  style = new NativeSelectHarness('style')
  /** The base colour switcher. */
  baseColor = new NativeSelectHarness('base-color')
  /** The radius switcher. */
  radius = new NativeSelectHarness('radius')
  /** The dark mode switch. */
  dark = new SwitchHarness('dark')
  /** The Copy CSS button. */
  copy = new ButtonHarness('copy-css')
  /** The Reset button. */
  reset = new ButtonHarness('reset')
  /** The input of a token, by its name. */
  token = (name: string) => new InputHarness(name)

  /** The test's root element. */
  override get element(): HTMLElement {
    return getRootElement() as HTMLElement
  }

  /** The CSS that the builder shows for the theme. */
  get css() {
    return getRootElement().querySelector('[data-test-theme-css]')!.textContent!
  }

  /** The name of every demo, in order. */
  get demos(): (string | null)[] {
    return [...getRootElement().querySelectorAll('[data-test-theme-demo]')].map(each =>
      each.getAttribute('data-test-theme-demo'),
    )
  }

  /** The link of a demo to its component's page. */
  demoLink(name: string): HTMLElement | null {
    return getRootElement().querySelector<HTMLElement>(`${demo(name)} a`)
  }

  /** The stage a demo renders in. */
  stageOf(name: string): HTMLElement {
    return getRootElement().querySelector<HTMLElement>(`${demo(name)} .tb-demo-stage`)!
  }

  /** The value a demo's stage sets for a custom property. */
  tokenOn(name: string, property: string): string {
    return this.stageOf(name).style.getPropertyValue(property)
  }

  /** The Badge demo's default badge. */
  get badge(): HTMLElement {
    return getRootElement().querySelector<HTMLElement>(
      `${demo('badge-demo')} [data-slot="badge"][data-variant="default"]`,
    )!
  }

  /** Picks a colour in a token's swatch, as the browser's colour input does. */
  async pickSwatch(token: string, value: string): Promise<void> {
    const swatch = getRootElement().querySelector<HTMLInputElement>(
      `[data-test-theme-token="${token}"] input[type="color"]`,
    )!
    swatch.value = value
    await triggerEvent(swatch, 'input')
  }

  /** Waits for a demo, scrolls to it, and waits for its component with this `data-slot` to render. */
  async showDemo(name: string, slot: string): Promise<void> {
    await waitFor(demo(name), { timeout: 10000 })
    await scrollIntoView(demo(name))
    await waitFor(`${demo(name)} [data-slot="${slot}"]`, { timeout: 10000 })
  }
}
