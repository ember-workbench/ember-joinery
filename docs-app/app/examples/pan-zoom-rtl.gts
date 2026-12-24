import { PanZoom } from '@ember-joinery/ember'

<template>
  <div dir="rtl" class="w-full max-w-xl">
    <PanZoom @label="مخطط الطابق" @name="plan" class="h-64" as |pz|>
      <pz.Content>
        <svg
          width="480"
          height="320"
          viewBox="0 0 480 320"
          role="img"
          aria-label="مخطط طابق بغرفتين"
          class="text-foreground"
        >
          <rect
            x="8"
            y="8"
            width="464"
            height="304"
            fill="none"
            stroke="currentColor"
            stroke-width="4"
          />
          <line x1="240" y1="8" x2="240" y2="312" stroke="currentColor" stroke-width="2" />
          <text x="124" y="164" text-anchor="middle" fill="currentColor">غرفة النوم</text>
          <text x="356" y="164" text-anchor="middle" fill="currentColor">المطبخ</text>
        </svg>
      </pz.Content>
      <pz.Toolbar />
    </PanZoom>
  </div>
</template>
