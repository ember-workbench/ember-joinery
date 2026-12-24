import Component from '@glimmer/component'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { ArrowUp } from 'lucide'
import { Button, CameraControls, Icon, Table } from '@ember-joinery/ember'
import { Carousel } from '@ember-joinery/carousel'
import { Scene } from '@ember-joinery/scene'
import { CodeBlock, highlightedCode } from '@ember-joinery/code-block'
import { FileUpload } from '@ember-joinery/file-upload'
import {
  DataTable,
  createSortedRowModel,
  createTable,
  flexComponent,
  rowSortingFeature,
  sortFn_alphanumeric,
  sortFn_text,
  tableFeatures,
} from '@ember-joinery/data-table'
import { RichTextEditor } from '@ember-joinery/tiptap'
import { DatePicker } from '@ember-joinery/power-calendar'
import { MaskedInput, PhoneInput, dateMask } from '@ember-joinery/maskito'

const install = 'pnpm add @ember-joinery/code-block'
const slides = ['One', 'Two', 'Three']
const due = new Date(2026, 2, 4)
const date = dateMask()

const features = tableFeatures({
  rowSortingFeature,
  sortedRowModel: createSortedRowModel(),
  sortFns: { alphanumeric: sortFn_alphanumeric, text: sortFn_text },
})
const toggleSorting = column => column.toggleSorting(column.getIsSorted() === 'asc')
const NameHeader = <template>
  <Button @variant="ghost" {{on "click" (fn toggleSorting @column)}}>Name</Button>
</template>

/** A data table on TanStack Table's core, sorted by its header's button. */
class Fruit extends Component {
  table = createTable({
    features,
    data: [{ name: 'Cherry' }, { name: 'Apple' }, { name: 'Banana' }],
    columns: [{ accessorKey: 'name', header: flexComponent(NameHeader) }],
  })

  <template>
    <DataTable @table={{this.table}} @name="fruit" style="width: 240px" as |dt|>
      <Table as |t|>
        <t.Header>
          {{#each (this.table.getHeaderGroups) as |group|}}
            <t.Row>
              {{#each group.headers as |header|}}
                <t.Head {{dt.head header}}><dt.FlexRender @header={{header}} /></t.Head>
              {{/each}}
            </t.Row>
          {{/each}}
        </t.Header>
        <t.Body>
          {{#let (this.table.getRowModel) as |model|}}
            {{#each model.rows key="id" as |row|}}
              <t.Row {{dt.row row}}>
                {{#each (row.getAllCells) as |cell|}}
                  <t.Cell><dt.FlexRender @cell={{cell}} /></t.Cell>
                {{/each}}
              </t.Row>
            {{/each}}
          {{/let}}
        </t.Body>
      </Table>
    </DataTable>
  </template>
}

<template>
  <main>
    <h1>Joinery in a Vite app</h1>
    <p>
      This app imports Joinery's packages and CSS the way a Vite (Embroider) app does. CI builds it
      and runs its smoke test.
    </p>
    <p>
      <Button @name="save" @variant="outline">Save</Button>
      <Button @name="up" @size="icon" aria-label="Back to top"><Icon @icon={{ArrowUp}} /></Button>
    </p>
    <CodeBlock @name="install" as |b|>
      <b.Header>
        <b.Title>Terminal</b.Title>
        <b.Actions><b.CopyButton @value={{install}} /></b.Actions>
      </b.Header>
      <b.Content>
        {{#each (highlightedCode install "bash") as |line|}}<b.Line @code={{line}} />{{/each}}
      </b.Content>
    </CodeBlock>
    <Carousel @name="slides" aria-label="Slides" style="width: 240px; margin: 0 48px" as |c|>
      <c.Content>
        {{#each slides as |slide|}}
          <c.Item>{{slide}}</c.Item>
        {{/each}}
      </c.Content>
      <c.Previous />
      <c.Next />
    </Carousel>
    {{! The scene add-on, so this build covers Three.js. A browser with no WebGL shows its
        fallback, and the camera controls stay. }}
    <CameraControls @name="model" @label="Model" style="width: 480px" as |cc|>
      <cc.View style="height: 240px"><Scene @name="model" @state={{cc.state}} /></cc.View>
      <cc.Toolbar />
    </CameraControls>
    <FileUpload @name="attachments" @multiple={{true}} @label="Attachments" />
    <Fruit />
    <RichTextEditor @name="notes" @label="Notes" @defaultValue="<p>Shipping today</p>" />
    <DatePicker @name="due" @defaultValue={{due}} @locale="en-US" />
    <MaskedInput @name="date" @mask={{date}} aria-label="Date" placeholder="dd/mm/yyyy" />
    <PhoneInput @name="phone" @defaultCountry="GB" aria-label="Phone" />
  </main>
</template>
