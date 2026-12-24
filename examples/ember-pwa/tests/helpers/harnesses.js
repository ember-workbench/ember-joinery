import { getRootElement } from '@ember/test-helpers'
import { Harness } from '@ember-joinery/test-support'

/** The page that the app renders, with the plain elements that the tests read. */
export class PageHarness extends Harness {
  /** The test root. */
  get element() {
    return getRootElement()
  }

  /** The link to the forest screen in the library list. */
  get forestLink() {
    return this.element.querySelector('a[href="/library/forest"]')
  }

  /** How many messages the inbox lists. */
  get messageCount() {
    return this.element.querySelectorAll('[data-test-message]').length
  }

  /** The surface of the tab bar, which shows the glass material. */
  get tabBarSurface() {
    return this.element.querySelector('.jn-tab-bar-surface')
  }
}

/** A parsed HTML file (not the live page): its root and the tags in its head. */
export class HtmlFileHarness extends Harness {
  constructor(doc) {
    super()
    this.doc = doc
  }

  /** The root `html` element of the file. */
  get element() {
    return this.doc.documentElement
  }

  /** The link to the web app manifest. */
  get manifestLink() {
    return this.doc.querySelector('link[rel="manifest"]')
  }

  /** The `content` of the viewport meta tag. */
  get viewport() {
    return this.#metaContent('viewport')
  }

  /** How many theme-color meta tags have a `media` query. */
  get themeColorCount() {
    return this.doc.querySelectorAll('meta[name="theme-color"][media]').length
  }

  /** The `content` of the mobile-web-app-capable meta tag. */
  get mobileWebAppCapable() {
    return this.#metaContent('mobile-web-app-capable')
  }

  /** The `content` of the apple-mobile-web-app-capable meta tag. */
  get appleMobileWebAppCapable() {
    return this.#metaContent('apple-mobile-web-app-capable')
  }

  #metaContent(name) {
    return this.doc.querySelector(`meta[name="${name}"]`)?.getAttribute('content')
  }
}
