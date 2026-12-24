import type { TOC } from '@ember/component/template-only'
import { FileQuestion, Plus } from 'lucide'
import { Button, Empty, Icon, Page, ShellToolbarItems, Table } from '@ember-joinery/ember'
import type { SubPage } from './data.ts'

export interface SectionPageSignature {
  Args: {
    page: SubPage
    /** Whether the page shows its title. On a phone the navigation bar shows the title. */
    titled: boolean
  }
}

/** One level-2 page: a `Page` with a table, or an empty state for a page with no content. */
const SectionPage: TOC<SectionPageSignature> = <template>
  <Page as |page|>
    <page.Header>
      {{#if @titled}}
        <page.Title>{{@page.title}}</page.Title>
      {{/if}}
      <page.Description>{{@page.description}}</page.Description>
      {{#if @page.action}}
        <page.Actions>
          {{! On a screen with a system rail, the action goes to the rail. }}
          <ShellToolbarItems>
            <Button @size="sm" class="max-md:h-11">
              <Icon @icon={{Plus}} />
              {{@page.action}}
            </Button>
          </ShellToolbarItems>
        </page.Actions>
      {{/if}}
    </page.Header>
    <page.Body>
      {{#if @page.rows}}
        <Table aria-label={{@page.title}} as |t|>
          <t.Header>
            <t.Row>
              {{#each @page.columns as |column|}}
                <t.Head>{{column}}</t.Head>
              {{/each}}
            </t.Row>
          </t.Header>
          <t.Body>
            {{#each @page.rows as |row|}}
              <t.Row>
                {{#each row as |cell|}}
                  <t.Cell>{{cell}}</t.Cell>
                {{/each}}
              </t.Row>
            {{/each}}
          </t.Body>
        </Table>
      {{else}}
        <Empty class="border border-dashed" as |e|>
          <e.Header>
            <e.Media @variant="icon"><Icon @icon={{FileQuestion}} /></e.Media>
            <e.Title>Nothing in {{@page.title}} yet</e.Title>
            <e.Description>This screen has no content in the sample app.</e.Description>
          </e.Header>
        </Empty>
      {{/if}}
    </page.Body>
  </Page>
</template>

export default SectionPage
