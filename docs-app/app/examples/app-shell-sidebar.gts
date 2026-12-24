import { Home, Inbox, Settings } from 'lucide'
import { AppShell, Icon, SidebarProvider } from '@ember-joinery/ember'

const LINKS = [
  { label: 'Home', icon: Home },
  { label: 'Inbox', icon: Inbox },
  { label: 'Settings', icon: Settings },
]

<template>
  {{!
    Joinery's Sidebar in the shell's sidebar region. The provider goes round the shell, so the
    header can hold the trigger. Under the header, the fixed sidebar starts below it.
  }}
  <SidebarProvider @cookieName={{false}} as |s|>
    <AppShell as |shell|>
      <shell.Header class="gap-2 px-3">
        <s.Trigger />
        <span class="text-sm font-semibold">Acme</span>
      </shell.Header>
      <shell.Sidebar>
        <s.Sidebar @collapsible="icon">
          <s.Content>
            <s.Group>
              <s.GroupLabel>Workspace</s.GroupLabel>
              <s.GroupContent>
                <s.Menu>
                  {{#each LINKS as |link|}}
                    <s.MenuItem>
                      <s.MenuButton @as="a" href="#" @tooltip={{link.label}}>
                        <Icon @icon={{link.icon}} />
                        <span>{{link.label}}</span>
                      </s.MenuButton>
                    </s.MenuItem>
                  {{/each}}
                </s.Menu>
              </s.GroupContent>
            </s.Group>
          </s.Content>
        </s.Sidebar>
      </shell.Sidebar>
      <shell.Main class="p-6 text-sm">
        <h1 class="m-0 text-xl font-semibold">Home</h1>
        <p class="mt-2 text-muted-foreground">
          The trigger, or ⌘B, collapses the sidebar to its icons.
        </p>
      </shell.Main>
    </AppShell>
  </SidebarProvider>
</template>
