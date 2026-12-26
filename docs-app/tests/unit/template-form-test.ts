import { module, test } from 'qunit'
import { exampleNames, loadExample } from 'docs-app/examples/index'

/**
 * The template form is the default in the guide (docs/prd/2026-12-04-template-configuration):
 * every example that can declare its configuration in the template does. The upstream shape
 * stays in one place for each component, so a reader who ports from shadcn finds it.
 */
async function examplesWhere(match: (source: string) => boolean): Promise<string[]> {
  const found: string[] = []
  for (const name of exampleNames()) {
    const example = (await loadExample(name))!
    const sources = [example.source, ...example.files.map(file => file.source)]
    if (sources.some(match)) found.push(name)
  }
  return found
}

module('Unit | the template form is the default', function () {
  test('the questionnaires declare their items: one example gives @items', async function (assert) {
    const styled = (source: string) =>
      /import \{[^}]*\bQuestionnaire\b[^}]*\} from '@ember-joinery\/ember'/.test(source)
    const withItems = await examplesWhere(
      source => styled(source) && /<Questionnaire\b[^>]*@items=/.test(source),
    )
    assert.deepEqual(withItems, ['questionnaire-conditional'], 'the upstream shape, in one place')
  })

  test('the data tables declare their columns: one example builds the table itself', async function (assert) {
    const withCreateTable = await examplesWhere(source => /\bcreateTable\(/.test(source))
    assert.deepEqual(
      withCreateTable,
      ['dashboard-01', 'data-table-grid', 'data-table-upstream'],
      'the upstream shape, in one place, the dashboard block, whose rows a drag handle sorts, and the grid, which takes only @table',
    )
    const fromPackage = (source: string) =>
      /import \{[^}]*\bDataTable\b[^}]*\} from '@ember-joinery\/data-table'/.test(source)
    const withData = await examplesWhere(
      source => fromPackage(source) && /<DataTable\b[^>]*@data=/.test(source),
    )
    assert.deepEqual(withData, ['data-table-demo', 'data-table-load-more', 'data-table-rtl'])
  })

  test('the charts declare their series: one example keeps the config object', async function (assert) {
    const withConfig = await examplesWhere(source => /<ChartContainer\b[^>]*@config=/.test(source))
    assert.deepEqual(
      withConfig,
      ['chart-pie-interactive'],
      'only the example whose ChartStyle outside the chart needs the config object',
    )
    const withoutSeries = await examplesWhere(
      source => source.includes('<ChartContainer') && !/\.Series\s+@key=/.test(source),
    )
    assert.deepEqual(withoutSeries, withConfig, 'every other chart declares chart.Series')
  })
})
