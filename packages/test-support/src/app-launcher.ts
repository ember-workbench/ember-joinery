import { click } from '@ember/test-helpers'
import { Harness } from './harness.ts'
import { textOf } from './-private/checkable.ts'

const LINK = '[data-jn-app-launcher-link]'
const NAME = `${LINK}, [data-jn-app-launcher-title]`

/** The name of an app: the text of its link, or of its title. */
function nameOf(app: Element): string {
  const name = app.querySelector(NAME)
  return name ? textOf(name) : ''
}

/** A group of an app launcher, as `AppLauncherHarness` reads it. */
export interface AppLauncherGroup {
  /** The text of its heading, or `null` when it has none. */
  title: string | null
  /** The name of each app in it, in order. */
  apps: string[]
}

/**
 * Drives an `<AppLauncher>` from `@ember-joinery/ember`: reads its groups and its apps, and opens
 * an app.
 *
 *   const launcher = new AppLauncherHarness('apps') // <AppLauncher @name="apps">
 *   await launcher.read('available').should.eql(['Mail', 'Calendar'])
 *   await launcher.open('Mail')
 */
export class AppLauncherHarness extends Harness {
  static override component = 'app-launcher'

  /** Each group's element, in order. */
  get groupElements(): HTMLElement[] {
    return [...this.element.querySelectorAll<HTMLElement>('[data-jn-app-launcher-group]')]
  }

  /** Each app's element, in order. */
  get appElements(): HTMLElement[] {
    return this.#appsIn(this.element)
  }

  /** Each group: its title and the names of its apps, in order. */
  get groups(): AppLauncherGroup[] {
    return this.groupElements.map(group => {
      const heading = group.querySelector('[data-jn-app-launcher-heading]')
      return { title: heading ? textOf(heading) : null, apps: this.#appsIn(group).map(nameOf) }
    })
  }

  /** The name of each app, in order. */
  get apps(): string[] {
    return this.appElements.map(nameOf)
  }

  /** The name of each app that a person can open: it has a link. */
  get available(): string[] {
    return this.appElements.filter(app => app.querySelector(LINK)).map(nameOf)
  }

  /** The first app with this name. Throws when there is none. */
  app(name: string): HTMLElement {
    const app = this.appElements.find(candidate => nameOf(candidate) === name)
    if (!app) throw new Error(`Joinery harness: no app "${name}" in ${this}`)
    return app
  }

  /** The link of an app, or `null` when the app has none. */
  linkOf(name: string): HTMLElement | null {
    return this.app(name).querySelector<HTMLElement>(LINK)
  }

  /** The icon of an app, or `null`. */
  iconOf(name: string): HTMLElement | null {
    return this.app(name).querySelector<HTMLElement>('[data-jn-app-launcher-icon]')
  }

  /** The text of an app's description, or `''`. */
  descriptionOf(name: string): string {
    const description = this.app(name).querySelector('[data-jn-app-launcher-description]')
    return description ? textOf(description) : ''
  }

  /** Follows the link of an app. Throws when the app has none. */
  async open(name: string): Promise<void> {
    const link = this.linkOf(name)
    if (!link) throw new Error(`Joinery harness: the app "${name}" has no link in ${this}`)
    await click(link)
  }

  #appsIn(scope: Element): HTMLElement[] {
    return [...scope.querySelectorAll<HTMLElement>('[data-jn-app-launcher-app]')]
  }
}
