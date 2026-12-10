import { CodeBlock } from '@ember-joinery/code-block'
import { createStoryProps } from '@jig-ts/ember'

const VENEER = `<template>
  <Greet @to={{name="Tom" lang="en"}} />
</template>`

const STOCK = `<template>
  <Greet @to={{hash name="Tom" lang="en"}} />
</template>`

export const story = {
  name: 'Joinery Add-ons/Code Block/Variants',
  props: createStoryProps({
    veneer: { type: 'string', label: 'Veneer code', defaultValue: VENEER, multiline: true },
    stock: { type: 'string', label: 'Stock Ember code', defaultValue: STOCK, multiline: true },
    note: { type: 'string', label: 'Veneer note', defaultValue: 'Veneer is not released yet.' },
    language: {
      type: 'select',
      label: 'Language',
      defaultValue: 'gts',
      options: ['gts', 'gjs', 'handlebars', 'ts'],
    },
    size: { type: 'select', label: 'Size', defaultValue: 'default', options: ['default', 'sm'] },
  }),
}

const variants = (veneer: string, stock: string, note: string, lang: string) => [
  { name: 'veneer', label: 'Veneer', code: veneer, note, lang },
  { name: 'stock', label: 'Stock Ember', code: stock, lang },
]

export const template = <template>
  <div style="max-width: 36rem;">
    <CodeBlock
      @size={{story.props.size}}
      @variants={{variants
        story.props.veneer
        story.props.stock
        story.props.note
        story.props.language
      }}
    />
  </div>
</template>
