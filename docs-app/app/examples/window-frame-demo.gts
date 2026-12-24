import { Archive, Reply } from 'lucide'
import { Button, Icon, StatusBar, TitleBar, Toolbar, WindowFrame } from '@ember-joinery/ember'

<template>
  {{! Joinery's own: shadcn/ui has no WindowFrame. A mock mail window with a full-height sidebar. }}
  <WindowFrame
    @titleId="window-frame-demo-title"
    @fullHeightSidebar={{true}}
    class="h-96 max-w-2xl"
    as |frame|
  >
    <frame.Sidebar class="w-48">
      <TitleBar @variant="unified-compact" @scrollEdge="none" as |bar|>
        <bar.TrafficLights />
      </TitleBar>
      <nav aria-label="Mailboxes" class="flex flex-col gap-1 p-2">
        <Button @variant="secondary" @size="sm" class="justify-start">Inbox</Button>
        <Button @variant="ghost" @size="sm" class="justify-start">Drafts</Button>
        <Button @variant="ghost" @size="sm" class="justify-start">Sent</Button>
      </nav>
    </frame.Sidebar>
    <frame.TitleBar>
      <TitleBar @variant="unified-compact" as |bar|>
        <bar.Title id="window-frame-demo-title" @as="h2">Inbox</bar.Title>
        <bar.Trailing>
          <Toolbar @size="sm" aria-label="Message" as |t|>
            <Button @variant="ghost" @size="icon-sm" aria-label="Reply" {{t.item}}>
              <Icon @icon={{Reply}} />
            </Button>
            <Button @variant="ghost" @size="icon-sm" aria-label="Archive" {{t.item}}>
              <Icon @icon={{Archive}} />
            </Button>
          </Toolbar>
        </bar.Trailing>
      </TitleBar>
    </frame.TitleBar>
    <frame.Body class="p-4 text-sm">
      <p class="font-medium">Welcome to Joinery</p>
      <p class="text-muted-foreground">The body scrolls. The bars and the sidebar stay.</p>
    </frame.Body>
    <frame.StatusBar>
      <StatusBar as |bar|>
        <bar.Leading><bar.Item>3 messages</bar.Item></bar.Leading>
        <bar.Trailing><bar.Item>Updated now</bar.Item></bar.Trailing>
      </StatusBar>
    </frame.StatusBar>
  </WindowFrame>
</template>
