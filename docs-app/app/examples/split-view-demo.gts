import { Button, SplitView } from '@ember-joinery/ember'

<template>
  {{! Joinery's own: shadcn/ui has no SplitView. Two columns, as a notes app. }}
  <SplitView
    @compactBreakpoint={{480}}
    @cookieName={{false}}
    class="h-72 w-full max-w-2xl rounded-lg border"
    as |view|
  >
    <view.Sidebar @label="Notebooks" @defaultWidth={{180}} @minWidth={{140}} @maxWidth={{260}}>
      <div class="flex flex-col gap-1 p-3">
        <Button @variant="secondary" @size="sm" class="justify-start">Personal</Button>
        <Button @variant="ghost" @size="sm" class="justify-start">Work</Button>
        <Button @variant="ghost" @size="sm" class="justify-start">Recipes</Button>
      </div>
    </view.Sidebar>
    <view.Detail @label="Note">
      <div class="flex items-center gap-2 border-b p-2">
        <view.SidebarToggle />
        <view.BackButton />
        <h3 class="text-sm font-semibold">Personal</h3>
      </div>
      <p class="p-4 text-sm text-muted-foreground">
        Drag the line between the columns, or focus it and press the arrow keys.
      </p>
    </view.Detail>
  </SplitView>
</template>
