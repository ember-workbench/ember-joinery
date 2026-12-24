import { Avatar, Button, DropdownMenu } from '@ember-joinery/ember'
import { USER } from './data.ts'

/** The user menu: an avatar button that opens a menu. It is 44px on a phone. */
<template>
  <DropdownMenu as |m|>
    <Button @variant="ghost" @size="icon" class="rounded-full max-md:size-11" {{m.trigger}}>
      <Avatar class="size-8" as |avatar|>
        <avatar.Fallback class="bg-primary text-primary-foreground">
          {{USER.initials}}
        </avatar.Fallback>
      </Avatar>
      <span class="sr-only">{{USER.name}}, account menu</span>
    </Button>
    <m.Content class="min-w-56" @align="end">
      <m.Label class="font-normal">
        <span class="block text-sm font-medium">{{USER.name}}</span>
        <span class="block text-xs text-muted-foreground">{{USER.email}}</span>
      </m.Label>
      <m.Separator />
      <m.Group>
        <m.Item>Profile</m.Item>
        <m.Item>Notifications</m.Item>
      </m.Group>
      <m.Separator />
      <m.Item>Log out</m.Item>
    </m.Content>
  </DropdownMenu>
</template>
