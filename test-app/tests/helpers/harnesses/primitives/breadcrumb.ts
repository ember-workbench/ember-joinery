import { BreadcrumbHarness } from '@ember-joinery/test-support'

/** The breadcrumb, with the lists and list items that its markup has. */
export class Breadcrumbs extends BreadcrumbHarness {
  /** The lists right inside the `nav`. */
  get lists(): Element[] {
    return [...this.element.children].filter(element => element.localName === 'ol')
  }

  /** Each `li` right inside the list, the separators too. */
  get listItems(): Element[] {
    return [...this.list.children].filter(element => element.localName === 'li')
  }
}
