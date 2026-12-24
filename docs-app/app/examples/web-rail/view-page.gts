import type { TOC } from '@ember/component/template-only'
import { Inbox } from 'lucide'
import { Empty, Icon, Item, Page } from '@ember-joinery/ember'
import type { View } from './data.ts'

export interface ViewPageSignature {
  Args: {
    view: View
    /** Whether the page shows its title. On a phone the navigation bar shows the title. */
    titled: boolean
  }
}

/** One view: a `Page` with a list of rows, or an empty state. */
const ViewPage: TOC<ViewPageSignature> = <template>
  <Page as |page|>
    <page.Header>
      {{#if @titled}}
        <page.Title>{{@view.title}}</page.Title>
      {{/if}}
      <page.Description>{{@view.description}}</page.Description>
    </page.Header>
    <page.Body>
      {{#if @view.rows.length}}
        <ul aria-label={{@view.title}} class="m-0 flex list-none flex-col gap-2 p-0">
          {{#each @view.rows as |row|}}
            <li>
              <Item @variant="outline" @size="sm" as |item|>
                <item.Content>
                  <item.Title>{{row.title}}</item.Title>
                  <item.Description>{{row.detail}}</item.Description>
                </item.Content>
                <item.Actions>
                  <span class="text-xs tabular-nums">{{row.meta}}</span>
                </item.Actions>
              </Item>
            </li>
          {{/each}}
        </ul>
      {{else}}
        <Empty class="border border-dashed" as |e|>
          <e.Header>
            <e.Media @variant="icon"><Icon @icon={{Inbox}} /></e.Media>
            <e.Title>{{@view.title}} is empty</e.Title>
            <e.Description>Items that you move here show in this list.</e.Description>
          </e.Header>
        </Empty>
      {{/if}}
    </page.Body>
  </Page>
</template>

export default ViewPage
