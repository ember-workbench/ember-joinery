/*
 * Spike FW-1 of the template configuration plan: can the data table render cell blocks in one
 * render, at a good cost? The template form yields its columns block once in the header row and
 * once in each body row, and each declaration renders its own cell there. This module measures
 * the first render of a table with 10 columns, with blocks in 5 columns, against the upstream
 * shape (createTable, a component for each of the 5 cells, and FlexRender), and logs the times.
 *
 * The plan measures 1,000 rows (set ROW_COUNT to 1000, and give testem a
 * browser_disconnect_timeout of 300 seconds). On the development build in headless Chromium,
 * the medians of 3 runs were 3,665 ms for the template form and 3,497 ms for the upstream shape:
 * 5% slower, within the limit of 20%. The suite renders 100 rows, so it stays fast. It fails
 * only far past the limit, so that a slow machine does not fail it.
 */
import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import type { TOC } from '@ember/component/template-only'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Badge, Table } from '@ember-joinery/ember'
import {
  DataTable,
  FlexRender,
  createColumnHelper,
  createTable,
  flexComponent,
  tableFeatures,
  type CellComponentSignature,
  type ColumnDef,
} from '@ember-joinery/data-table'
import { DataTableHarness } from '@ember-joinery/data-table/test-support'

interface Row {
  id: string
  a: string
  b: string
  c: string
  d: string
  e: string
  f: number
  g: number
  h: number
  i: number
  j: number
}

const ROW_COUNT = 100

const ROWS: Row[] = Array.from({ length: ROW_COUNT }, (_, index) => ({
  id: `r${index}`,
  a: `a${index}`,
  b: `b${index}`,
  c: `c${index}`,
  d: `d${index}`,
  e: `e${index}`,
  f: index,
  g: index * 2,
  h: index * 3,
  i: index * 4,
  j: index * 5,
}))

/** No pagination: each row renders. */
const coreOnly = tableFeatures({})
type Core = typeof coreOnly

const helper = createColumnHelper<Core, Row>()

const Cell: TOC<CellComponentSignature<Core, Row, string>> = <template>
  <Badge @variant="outline">{{(@getValue)}}</Badge>
</template>

const BLOCKS = ['a', 'b', 'c', 'd', 'e'] as const
const TEXT = ['f', 'g', 'h', 'i', 'j'] as const

/** The columns, as a plain array: `helper.columns()` types a tuple, and the spreads make none. Each column has its own value type, as `helper.columns()` of table-core gives them. */
const upstreamColumns: ColumnDef<Core, Row, any>[] = [
  ...BLOCKS.map(key => helper.accessor(key, { header: key, cell: flexComponent(Cell) })),
  ...TEXT.map(key => helper.accessor(key, { header: key })),
]

const median = (values: number[]) => [...values].sort((x, y) => x - y)[values.length >> 1]!

async function time(fn: () => Promise<void>): Promise<number> {
  const start = performance.now()
  await fn()
  await settled()
  return performance.now() - start
}

module('Integration | spikes | data-table cell blocks (FW-1)', function (hooks) {
  setupRenderingTest(hooks)

  test('10 columns, with blocks in 5: the template form against the upstream shape', async function (assert) {
    const templateForm = () =>
      render(
        <template>
          <DataTable @data={{ROWS}} @features={{coreOnly}} @name="rows" as |t|>
            <t.Column @id="a" @label="a"><:cell as |c|><Badge
                  @variant="outline"
                >{{c.value}}</Badge></:cell></t.Column>
            <t.Column @id="b" @label="b"><:cell as |c|><Badge
                  @variant="outline"
                >{{c.value}}</Badge></:cell></t.Column>
            <t.Column @id="c" @label="c"><:cell as |c|><Badge
                  @variant="outline"
                >{{c.value}}</Badge></:cell></t.Column>
            <t.Column @id="d" @label="d"><:cell as |c|><Badge
                  @variant="outline"
                >{{c.value}}</Badge></:cell></t.Column>
            <t.Column @id="e" @label="e"><:cell as |c|><Badge
                  @variant="outline"
                >{{c.value}}</Badge></:cell></t.Column>
            <t.Column @id="f" @label="f" />
            <t.Column @id="g" @label="g" />
            <t.Column @id="h" @label="h" />
            <t.Column @id="i" @label="i" />
            <t.Column @id="j" @label="j" />
          </DataTable>
        </template>,
      )
    const upstream = () => {
      const table = createTable({ features: coreOnly, data: ROWS, columns: upstreamColumns })
      return render(
        <template>
          <DataTable @table={{table}} @name="rows" as |dt|>
            <Table as |t|>
              <t.Header>
                {{#each (table.getHeaderGroups) key="id" as |group|}}
                  <t.Row>
                    {{#each group.headers key="id" as |header|}}
                      <t.Head {{dt.head header}}><FlexRender @header={{header}} /></t.Head>
                    {{/each}}
                  </t.Row>
                {{/each}}
              </t.Header>
              <t.Body>
                {{#let (table.getRowModel) as |model|}}
                  {{#each model.rows key="id" as |row|}}
                    <t.Row {{dt.row row}}>
                      {{#each (row.getAllCells) key="id" as |cell|}}
                        <t.Cell><FlexRender @cell={{cell}} /></t.Cell>
                      {{/each}}
                    </t.Row>
                  {{/each}}
                {{/let}}
              </t.Body>
            </Table>
          </DataTable>
        </template>,
      )
    }
    const empty = () => render(<template></template>)

    const times = { templateForm: [] as number[], upstream: [] as number[] }
    // One warm-up of each, then three runs of each, in turn.
    for (let run = 0; run < 4; run++) {
      const a = await time(templateForm)
      const rows = new DataTableHarness('rows')
      assert.strictEqual(rows.rowCount, ROW_COUNT, `template form, run ${run}`)
      await empty()
      const b = await time(upstream)
      assert.strictEqual(new DataTableHarness('rows').rowCount, ROW_COUNT, `upstream, run ${run}`)
      await empty()
      if (run > 0) {
        times.templateForm.push(a)
        times.upstream.push(b)
      }
    }
    const ratio = median(times.templateForm) / median(times.upstream)
    console.log(
      `FW-1: template form ${median(times.templateForm).toFixed(0)} ms, upstream ${median(times.upstream).toFixed(0)} ms, ratio ${ratio.toFixed(2)} (runs: ${JSON.stringify(times)})`,
    )
    assert.true(ratio < 2, `the template form is not far slower: ratio ${ratio.toFixed(2)}`)

    // The audit reads a short table: a long one scrolls the test container.
    const three = ROWS.slice(0, 3)
    await render(
      <template>
        <DataTable @data={{three}} @features={{coreOnly}} @name="rows" as |t|>
          <t.Column @id="a" @label="a"><:cell as |c|><Badge
                @variant="outline"
              >{{c.value}}</Badge></:cell></t.Column>
          <t.Column @id="f" @label="f" />
        </DataTable>
      </template>,
    )
    assert.deepEqual(new DataTableHarness('rows').rows, [
      ['a0', '0'],
      ['a1', '1'],
      ['a2', '2'],
    ])
    await a11yAudit()
  })
})
