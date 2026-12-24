import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { getRootElement, render, waitUntil } from '@ember/test-helpers'
import { htmlSafe } from '@ember/template'
import { tracked } from '@glimmer/tracking'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Table } from '@ember-joinery/ember'
import { TableHarness, the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const INVOICES = [
  { invoice: 'INV001', status: 'Paid', method: 'Credit Card', amount: '$250.00' },
  { invoice: 'INV002', status: 'Pending', method: 'PayPal', amount: '$150.00' },
  { invoice: 'INV003', status: 'Unpaid', method: 'Bank Transfer', amount: '$350.00' },
]

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

/** The colour a token resolves to here, as the browser computes it. */
function token(name: string, property: 'color' | 'backgroundColor' = 'color'): string {
  const probe = document.createElement('span')
  probe.style[property] = `var(${name})`
  getRootElement().append(probe)
  const value = getComputedStyle(probe)[property]
  probe.remove()
  return value
}

module('Integration | components | table', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream anatomy: a container, the table and its parts', async function () {
    await render(
      <template>
        <Table class="mine" @name="invoices" as |t|>
          <t.Caption>A list of your recent invoices.</t.Caption>
          <t.Header>
            <t.Row>
              <t.Head>Invoice</t.Head>
              <t.Head>Amount</t.Head>
            </t.Row>
          </t.Header>
          <t.Body>
            <t.Row>
              <t.Cell>INV001</t.Cell>
              <t.Cell>$250.00</t.Cell>
            </t.Row>
          </t.Body>
          <t.Footer>
            <t.Row>
              <t.Cell>Total</t.Cell>
              <t.Cell>$250.00</t.Cell>
            </t.Row>
          </t.Footer>
        </Table>
      </template>,
    )
    const table = new TableHarness('invoices')
    await table.tagNameOf('container').should.equal('div')
    await table.classesOf('container').should.include('jn-table-container')
    await table.attributeOf('container', 'data-slot').should.equal('table-container')
    await table.tagNameOf().should.equal('table')
    await table.classesOf().should.include('jn-table')
    // attributes go on the table, as upstream
    await table.classesOf().should.include('mine')
    await table.attributeOf('element', 'data-slot').should.equal('table')
    const parts: [string, string, string][] = [
      ['caption', 'caption', 'table-caption'],
      ['header', 'thead', 'table-header'],
      ['body', 'tbody', 'table-body'],
      ['footer', 'tfoot', 'table-footer'],
      ['row', 'tr', 'table-row'],
      ['head', 'th', 'table-head'],
      ['cell', 'td', 'table-cell'],
    ]
    for (const [part, tag, slot] of parts) {
      const element = table.part(part)
      await table.tagNameOf(element).should.equal(tag)
      await table.classesOf(element).should.include(`jn-${slot}`)
      await table.attributeOf(element, 'data-slot').should.equal(slot)
    }
    await table.read('caption').should.equal('A list of your recent invoices.')
    await table.read('columns').should.eql(['Invoice', 'Amount'])
    await table.read('rows').should.eql([['INV001', '$250.00']])
    await table.read('footer').should.eql([['Total', '$250.00']])
    await a11yAudit()
  })

  test('its style sheet lays it out, without Tailwind', async function () {
    await render(
      <template>
        <div style="width: 480px">
          <Table as |t|>
            <t.Caption>Invoices</t.Caption>
            <t.Header>
              <t.Row><t.Head>Invoice</t.Head><t.Head>Amount</t.Head></t.Row>
            </t.Header>
            <t.Body>
              {{#each INVOICES as |invoice|}}
                <t.Row><t.Cell>{{invoice.invoice}}</t.Cell><t.Cell
                  >{{invoice.amount}}</t.Cell></t.Row>
              {{/each}}
            </t.Body>
            <t.Footer>
              <t.Row><t.Cell>Total</t.Cell><t.Cell>$750.00</t.Cell></t.Row>
            </t.Footer>
          </Table>
        </div>
      </template>,
    )
    const table = new TableHarness()
    const style = (element: Element | 'container' | 'element', property: string) =>
      table.styleOf(element, property)

    // overflow-x-auto
    await style('container', 'overflow-x').should.equal('auto')
    await style('container', 'position').should.equal('relative')
    // w-full
    await the(px(await style('element', 'width'))).should.equal(480)
    // caption-bottom
    await style('element', 'caption-side').should.equal('bottom')
    // text-sm
    await style('element', 'font-size').should.equal('14px')
    // its borders collapse, as preflight gives upstream's
    await style('element', 'border-collapse').should.equal('collapse')

    const head = table.part('head')
    // h-10
    await style(head, 'height').should.equal('40px')
    // px-2
    await style(head, 'padding-left').should.equal('8px')
    await style(head, 'padding-top').should.equal('0px')
    // font-medium
    await style(head, 'font-weight').should.equal('500')
    // text-start: logical
    await style(head, 'text-align').should.equal('start')
    await style(head, 'white-space').should.equal('nowrap')
    // text-foreground
    await style(head, 'color').should.equal(token('--foreground'))

    const cell = table.cell(0, 0)
    // p-2
    await style(cell, 'padding-top').should.equal('8px')
    await style(cell, 'vertical-align').should.equal('middle')

    const [first, , last] = table.rowElements
    // border-b
    await style(first!, 'border-bottom-width').should.equal('1px')
    // in the theme’s --border
    await style(first!, 'border-bottom-color').should.equal(token('--border'))
    // the body's last row has none
    await style(last!, 'border-bottom-width').should.equal('0px')
    const headerRow = table.table.tHead!.rows[0]!
    // the header's row has one
    await style(headerRow, 'border-bottom-width').should.equal('1px')

    const footer = table.part('footer')
    // border-t
    await style(footer, 'border-top-width').should.equal('1px')
    // font-medium
    await style(footer, 'font-weight').should.equal('500')
    // bg-muted/50
    await style(footer, 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    const footerRow = table.table.tFoot!.rows[0]!
    // the footer's last row has none
    await style(footerRow, 'border-bottom-width').should.equal('0px')

    const caption = table.part('caption')
    // mt-4
    await style(caption, 'margin-top').should.equal('16px')
    // text-muted-foreground
    await style(caption, 'color').should.equal(token('--muted-foreground'))
    const lastRow = await table.boxOf(table.rowElements.at(-1)!)
    // the caption is under the table
    await the((await table.boxOf(caption)).top >= lastRow.bottom).should.be.true()
    await a11yAudit()
  })

  test('a selected row, and one whose row expands, are shaded', async function () {
    await render(
      <template>
        <Table as |t|>
          <t.Header><t.Row><t.Head>Name</t.Head><t.Head>More</t.Head></t.Row></t.Header>
          <t.Body>
            <t.Row data-case="plain"><t.Cell>Plain</t.Cell><t.Cell>—</t.Cell></t.Row>
            <t.Row data-case="selected" data-state="selected">
              <t.Cell>Selected</t.Cell><t.Cell>—</t.Cell>
            </t.Row>
            <t.Row data-case="expanded">
              <t.Cell>Expanded</t.Cell>
              <t.Cell><button type="button" aria-expanded="true">Less</button></t.Cell>
            </t.Row>
          </t.Body>
        </Table>
      </template>,
    )
    const background = (name: string) =>
      FixtureHarness.byCase(name).styleOf('element', 'background-color')
    await background('plain').should.equal('rgba(0, 0, 0, 0)')
    // bg-muted
    await background('selected').should.equal(token('--muted', 'backgroundColor'))
    // has-aria-expanded:bg-muted/50
    await background('expanded').should.not.equal('rgba(0, 0, 0, 0)')
    // at half strength
    await background('expanded').should.not.equal(await background('selected'))
    await a11yAudit()
  })

  test('a wide table scrolls sideways in its container, which the keyboard can then reach', async function () {
    class Width {
      @tracked value = 200
    }
    const width = new Width()
    const box = (value: number) => htmlSafe(`width: ${value}px`)
    await render(
      <template>
        <div style={{box width.value}}>
          <Table @name="plain" as |t|>
            <t.Header>
              <t.Row>
                <t.Head>Invoice number</t.Head>
                <t.Head>Payment status</t.Head>
                <t.Head>Payment method</t.Head>
              </t.Row>
            </t.Header>
            <t.Body>
              <t.Row><t.Cell>INV001</t.Cell><t.Cell>Paid</t.Cell><t.Cell>Credit Card</t.Cell></t.Row>
            </t.Body>
          </Table>
        </div>
        <div style="width: 200px">
          <Table @name="linked" as |t|>
            <t.Header>
              <t.Row><t.Head>Invoice number</t.Head><t.Head>Payment status</t.Head></t.Row>
            </t.Header>
            <t.Body>
              <t.Row><t.Cell><a href="#inv001">INV001</a></t.Cell><t.Cell>Paid</t.Cell></t.Row>
            </t.Body>
          </Table>
        </div>
      </template>,
    )
    const plain = new TableHarness('plain')
    const { container } = plain
    await the(container.clientWidth).should.equal(200)
    // the cells keep to one line, and scroll
    await the(container.scrollWidth > container.clientWidth).should.be.true()
    await waitUntil(() => container.getAttribute('tabindex') === '0')
    // with nothing inside to focus, it is a tab stop
    await the(container.tabIndex).should.equal(0)
    await plain.locate('container').focus()
    await plain.isFocusedAt('container').should.be.true()

    const linked = new TableHarness('linked')
    await the(linked.container.scrollWidth > linked.container.clientWidth).should.be.true()
    // its link takes focus, and scrolls it
    await linked.attributeOf('container', 'tabindex').should.be.null()

    width.value = 900
    await waitUntil(() => !container.hasAttribute('tabindex'))
    // wide enough: no scrolling
    await the(container.scrollWidth).should.equal(container.clientWidth)
    // and no tab stop
    await plain.attributeOf('container', 'tabindex').should.be.null()
    await a11yAudit()
  })

  test('a part takes @as, and the modifiers make your own elements parts', async function () {
    await render(
      <template>
        <Table as |t|>
          <t.Header><t.Row><t.Head>Name</t.Head><t.Head>Price</t.Head></t.Row></t.Header>
          <t.Body>
            <t.Row>
              <t.Cell @as="th" scope="row">Wireless Mouse</t.Cell>
              <t.Cell>$29.99</t.Cell>
            </t.Row>
            <tr class="own" {{t.row}}>
              <td {{t.cell}}>USB-C Hub</td>
              <td {{t.cell}}>$49.99</td>
            </tr>
          </t.Body>
        </Table>
      </template>,
    )
    const table = new TableHarness()
    const rowHead = table.cell(0, 0)
    await table.tagNameOf(rowHead).should.equal('th')
    await table.attributeOf(rowHead, 'scope').should.equal('row')
    await table.classesOf(rowHead).should.include('jn-table-cell')
    await table.attributeOf(rowHead, 'data-slot').should.equal('table-cell')

    const own = table.row(1)
    await table.classesOf(own).should.include('own')
    await table.classesOf(own).should.include('jn-table-row')
    await table.attributeOf(own, 'data-slot').should.equal('table-row')
    await table.attributeOf(own, 'data-test-jn-part').should.equal('row')
    await table.classesOf(table.cell(1, 'Price')).should.include('jn-table-cell')
    await table.textOf(table.cell(1, 'Price')).should.equal('$49.99')
    // styled as a cell
    await table.styleOf(table.cell(1, 1), 'padding-top').should.equal('8px')
    await table.read('column', 'Name').should.eql(['Wireless Mouse', 'USB-C Hub'])
    await a11yAudit()
  })

  test('RTL: the first column is on the right, and a checkbox cell drops its end padding there', async function () {
    await render(
      <template>
        <Table @name="ltr" as |t|>
          <t.Header><t.Row><t.Head>Select</t.Head><t.Head>Name</t.Head></t.Row></t.Header>
          <t.Body>
            <t.Row>
              <t.Cell><button
                  type="button"
                  role="checkbox"
                  aria-checked="false"
                  aria-label="Select"
                ></button></t.Cell>
              <t.Cell>Ada</t.Cell>
            </t.Row>
          </t.Body>
        </Table>
        <DirectionProvider @dir="rtl">
          <Table @name="rtl" as |t|>
            <t.Header><t.Row><t.Head>تحديد</t.Head><t.Head>الاسم</t.Head></t.Row></t.Header>
            <t.Body>
              <t.Row>
                <t.Cell><button
                    type="button"
                    role="checkbox"
                    aria-checked="false"
                    aria-label="تحديد"
                  ></button></t.Cell>
                <t.Cell>آدا</t.Cell>
              </t.Row>
            </t.Body>
          </Table>
        </DirectionProvider>
      </template>,
    )
    const ltr = new TableHarness('ltr')
    const rtl = new TableHarness('rtl')
    const edges = async (harness: TableHarness) => ({
      table: await harness.boxOf(),
      first: await harness.boxOf(harness.cell(0, 0)),
    })
    const left = await edges(ltr)
    const right = await edges(rtl)
    // left to right, it is on the left
    await the(Math.abs(left.first.left - left.table.left)).should.be.below(1)
    // right to left, on the right
    await the(Math.abs(right.first.right - right.table.right)).should.be.below(1)

    // [&:has([role=checkbox])]:pe-0: the cell's end padding goes, on the end's side.
    await ltr.styleOf(ltr.cell(0, 0), 'padding-right').should.equal('0px')
    await ltr.styleOf(ltr.cell(0, 0), 'padding-left').should.equal('8px')
    await rtl.styleOf(rtl.cell(0, 0), 'padding-left').should.equal('0px')
    await rtl.styleOf(rtl.cell(0, 0), 'padding-right').should.equal('8px')
    const rtlHead = await rtl.boxOf(rtl.part('head'))
    // a header cell's text starts on the right (text-start)
    await the(Math.abs(rtlHead.right - right.first.right)).should.be.below(1)
    await a11yAudit()
  })

  test('the harness reads cells by row and column, and says what is missing', async function (assert) {
    await render(
      <template>
        <Table @name="invoices" as |t|>
          <t.Header>
            <t.Row>
              <t.Head>Invoice</t.Head><t.Head>Status</t.Head><t.Head>Method</t.Head>
              <t.Head>Amount</t.Head>
            </t.Row>
          </t.Header>
          <t.Body>
            {{#each INVOICES as |invoice|}}
              <t.Row>
                <t.Cell>{{invoice.invoice}}</t.Cell>
                <t.Cell>{{invoice.status}}</t.Cell>
                <t.Cell>{{invoice.method}}</t.Cell>
                <t.Cell>{{invoice.amount}}</t.Cell>
              </t.Row>
            {{/each}}
          </t.Body>
          <t.Footer>
            <t.Row><t.Cell colspan="3">Total</t.Cell><t.Cell>$750.00</t.Cell></t.Row>
          </t.Footer>
        </Table>
      </template>,
    )
    const table = new TableHarness('invoices')
    await table.read('rowCount').should.equal(3)
    await table.read('column', 'Status').should.eql(['Paid', 'Pending', 'Unpaid'])
    await table.textOf(table.cell(2, 'Amount')).should.equal('$350.00')
    await table.textOf(table.cell(1, 2)).should.equal('PayPal')
    // a spanning cell counts once
    await table.read('footer').should.eql([['Total', '$750.00']])
    await table.read('caption').should.be.null()
    assert.throws(() => table.row(5), /no row 5 in table "invoices" \(it has 3\)/)
    assert.throws(() => table.cell(0, 'Due'), /no column "Due" in table "invoices"/)
    await a11yAudit()
  })
})
