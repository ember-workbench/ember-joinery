import { ChevronLeft, PanelRight, Search } from 'lucide'
import { Button, Icon, Toolbar } from '@ember-joinery/ember'

<template>
  {{! The thirds of a window's toolbar: the centre stays centred, whatever the ends hold. }}
  <Toolbar @size="lg" aria-label="Calendar" class="w-full rounded-lg border px-2" as |t|>
    <t.Leading>
      <Button @variant="ghost" @size="icon" aria-label="Back" {{t.item}}>
        <Icon @icon={{ChevronLeft}} class="jn-rtl-flip" />
      </Button>
      <span class="truncate text-sm font-semibold">March 2026</span>
    </t.Leading>
    <t.Center>
      <Button @variant="secondary" @size="sm" {{t.item}}>Day</Button>
      <Button @variant="ghost" @size="sm" {{t.item}}>Week</Button>
      <Button @variant="ghost" @size="sm" {{t.item}}>Month</Button>
    </t.Center>
    <t.Trailing>
      <Button @variant="ghost" @size="icon" aria-label="Search" {{t.item}}>
        <Icon @icon={{Search}} />
      </Button>
      <Button @variant="ghost" @size="icon" aria-label="Inspector" {{t.item}}>
        <Icon @icon={{PanelRight}} />
      </Button>
    </t.Trailing>
  </Toolbar>
</template>
