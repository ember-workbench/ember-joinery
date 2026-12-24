import { SplitView } from '@ember-joinery/ember'

<template>
  {{! Joinery's own. Each view is too narrow for its sidebar and its detail side by side. }}
  <div class="flex w-full max-w-md flex-col gap-4">
    <SplitView
      @name="overlay"
      @mode="overlay"
      @defaultVisibility="detail-only"
      @compactBreakpoint={{0}}
      @cookieName={{false}}
      class="h-56 rounded-lg border"
      as |view|
    >
      <view.Sidebar @label="Overlay sidebar" @defaultWidth={{200}}>
        <p class="p-4 text-sm">The sidebar is over the detail.</p>
      </view.Sidebar>
      <view.Detail @label="Overlay detail">
        <div class="flex items-center gap-2 border-b p-2">
          <view.SidebarToggle />
          <h3 class="text-sm font-semibold">Overlay</h3>
        </div>
        <p class="p-4 text-sm text-muted-foreground">Escape or a click here closes the sidebar.</p>
      </view.Detail>
    </SplitView>
    <SplitView
      @name="displace"
      @mode="displace"
      @defaultVisibility="detail-only"
      @compactBreakpoint={{0}}
      @cookieName={{false}}
      class="h-56 rounded-lg border"
      as |view|
    >
      <view.Sidebar @label="Displace sidebar" @defaultWidth={{200}}>
        <p class="p-4 text-sm">The sidebar pushes the detail.</p>
      </view.Sidebar>
      <view.Detail @label="Displace detail">
        <div class="flex items-center gap-2 border-b p-2">
          <view.SidebarToggle />
          <h3 class="text-sm font-semibold">Displace</h3>
        </div>
        <p class="p-4 text-sm text-muted-foreground">The detail keeps its width and goes partly off
          the edge.</p>
      </view.Detail>
    </SplitView>
  </div>
</template>
