import { Harness } from './harness.ts'

/**
 * Reads the page's own `<html>` and `<body>`: the classes and attributes that a component puts
 * there, such as `dark` from the color scheme or `data-scroll-locked` from a scroll lock.
 *
 *   await new DocumentHarness().classesOf('body').should.include('scroll-locked')
 */
export class DocumentHarness extends Harness {
  /** The `<html>` element. */
  override get element(): HTMLElement {
    return document.documentElement
  }

  /** The `<html>` element, by the name a test reads it with. */
  get html(): HTMLElement {
    return document.documentElement
  }

  /** The `<body>` element. */
  get body(): HTMLElement {
    return document.body
  }
}
