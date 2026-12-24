import { AlignCenter, AlignLeft, AlignRight, Bold, Image, Italic, Table, Underline } from 'lucide'
import { Button, Icon, Toolbar } from '@ember-joinery/ember'

/**
 * The toolbar row of the title bar: one tab stop, and the arrow keys move between its
 * controls. The controls are 44px on a phone, and the row scrolls if it does not fit.
 */
<template>
  <Toolbar @size="sm" aria-label="Format" class="max-md:h-11" as |t|>
    <t.Group aria-label="Style">
      <Button @variant="ghost" @size="icon-sm" aria-label="Bold" class="max-md:size-11" {{t.item}}>
        <Icon @icon={{Bold}} />
      </Button>
      <Button
        @variant="ghost"
        @size="icon-sm"
        aria-label="Italic"
        class="max-md:size-11"
        {{t.item}}
      >
        <Icon @icon={{Italic}} />
      </Button>
      <Button
        @variant="ghost"
        @size="icon-sm"
        aria-label="Underline"
        class="max-md:size-11"
        {{t.item}}
      >
        <Icon @icon={{Underline}} />
      </Button>
    </t.Group>
    <t.Separator />
    <t.Group aria-label="Alignment">
      <Button
        @variant="ghost"
        @size="icon-sm"
        aria-label="Align start"
        class="max-md:size-11"
        {{t.item}}
      >
        <Icon @icon={{AlignLeft}} class="jn-rtl-flip" />
      </Button>
      <Button
        @variant="ghost"
        @size="icon-sm"
        aria-label="Align centre"
        class="max-md:size-11"
        {{t.item}}
      >
        <Icon @icon={{AlignCenter}} />
      </Button>
      <Button
        @variant="ghost"
        @size="icon-sm"
        aria-label="Align end"
        class="max-md:size-11"
        {{t.item}}
      >
        <Icon @icon={{AlignRight}} class="jn-rtl-flip" />
      </Button>
    </t.Group>
    <t.Separator />
    <t.Group aria-label="Insert">
      <Button
        @variant="ghost"
        @size="icon-sm"
        aria-label="Insert image"
        class="max-md:size-11"
        {{t.item}}
      >
        <Icon @icon={{Image}} />
      </Button>
      <Button
        @variant="ghost"
        @size="icon-sm"
        aria-label="Insert table"
        class="max-md:size-11"
        {{t.item}}
      >
        <Icon @icon={{Table}} />
      </Button>
    </t.Group>
  </Toolbar>
</template>
