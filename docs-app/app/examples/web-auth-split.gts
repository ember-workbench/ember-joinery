import { AppShell } from '@ember-joinery/ember'
import BrandPanel from './web-auth-split/brand-panel.gts'
import SignInForm from './web-auth-split/sign-in-form.gts'
import { PRODUCT } from './web-auth-split/data.ts'

<template>
  {{!
    Two halves. The brand panel is the shell's start region, as an aside, because the page has
    no navigation. It has no skip link for the same reason. Below the lg breakpoint, the panel
    hides and the form has the full width.
  }}
  <AppShell @skipLink={{false}} class="lg:grid-cols-2" as |shell|>
    <shell.Sidebar
      @as="aside"
      @label="About {{PRODUCT}}"
      class="hidden h-dvh max-h-none bg-muted lg:block"
    >
      <BrandPanel />
    </shell.Sidebar>
    <shell.Main class="flex items-center justify-center p-6 md:p-10">
      <SignInForm />
    </shell.Main>
  </AppShell>
</template>
