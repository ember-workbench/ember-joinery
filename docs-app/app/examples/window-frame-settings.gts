import { Tabs, TitleBar, WindowFrame } from '@ember-joinery/ember'

<template>
  {{! Tabs is around the frame, so its list can be in the title bar and its panels in the body. }}
  <Tabs @defaultValue="general" class="w-full max-w-xl" as |tabs|>
    <WindowFrame @variant="settings" @titleId="window-frame-settings-title" as |frame|>
      <frame.TitleBar>
        <TitleBar as |bar|>
          <bar.TrafficLights />
          <bar.Title id="window-frame-settings-title" @as="h2">Settings</bar.Title>
          <bar.Center data-no-drag>
            <tabs.List>
              <tabs.Trigger @value="general">General</tabs.Trigger>
              <tabs.Trigger @value="appearance">Appearance</tabs.Trigger>
              <tabs.Trigger @value="advanced">Advanced</tabs.Trigger>
            </tabs.List>
          </bar.Center>
        </TitleBar>
      </frame.TitleBar>
      <frame.Body class="p-6 text-sm">
        <tabs.Content @value="general">Open the last document when the app starts.</tabs.Content>
        <tabs.Content @value="appearance">Follow the appearance of the system.</tabs.Content>
        <tabs.Content @value="advanced">Send no usage data.</tabs.Content>
      </frame.Body>
    </WindowFrame>
  </Tabs>
</template>
