import { Harness } from '@ember-joinery/test-support'

/** The document that the scheme changes: `<html>` and the styles in `<head>`. */
export class PageHarness extends Harness {
  /** The `<html>` element. */
  get html(): HTMLElement {
    return document.documentElement
  }

  /** Each `<style>` in `<head>`, in order. */
  get styles(): HTMLStyleElement[] {
    return [...document.head.querySelectorAll('style')]
  }
}
