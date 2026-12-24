import { PanZoom } from '@ember-joinery/ember'

<template>
  <PanZoom @label="Floor plan" @name="plan" class="h-80 w-full max-w-xl" as |pz|>
    <pz.Content>
      <svg
        width="640"
        height="420"
        viewBox="0 0 640 420"
        role="img"
        aria-label="A floor plan with a kitchen, a living room and two bedrooms"
        class="text-foreground"
      >
        <rect
          x="10"
          y="10"
          width="620"
          height="400"
          fill="none"
          stroke="currentColor"
          stroke-width="4"
        />
        <line x1="320" y1="10" x2="320" y2="410" stroke="currentColor" stroke-width="2" />
        <line x1="10" y1="220" x2="320" y2="220" stroke="currentColor" stroke-width="2" />
        <line x1="320" y1="260" x2="630" y2="260" stroke="currentColor" stroke-width="2" />
        <text x="165" y="120" text-anchor="middle" fill="currentColor">Kitchen</text>
        <text x="165" y="320" text-anchor="middle" fill="currentColor">Bedroom</text>
        <text x="475" y="140" text-anchor="middle" fill="currentColor">Living room</text>
        <text x="475" y="340" text-anchor="middle" fill="currentColor">Bedroom</text>
      </svg>
    </pz.Content>
    <pz.Toolbar />
  </PanZoom>
</template>
