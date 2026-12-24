import { Input, Label, Select, Switch } from '@ember-joinery/ember'
import { FONTS, SPACINGS } from './data.ts'

/** The Format tab of the inspector: rows with the label at the start and the control at the end. */
<template>
  <div class="flex flex-col gap-3 pt-2 text-sm">
    <div class="flex items-center justify-between gap-3">
      <Label for="macos-inspector-font">Font</Label>
      <Select @defaultValue="sans" as |s|>
        <s.Trigger id="macos-inspector-font" @size="sm" class="w-36 max-md:h-11">
          <s.Value />
        </s.Trigger>
        <s.Content>
          {{#each FONTS as |font|}}
            <s.Item @value={{font.value}}>{{font.label}}</s.Item>
          {{/each}}
        </s.Content>
      </Select>
    </div>
    <div class="flex items-center justify-between gap-3">
      <Label for="macos-inspector-size">Size</Label>
      <Input
        id="macos-inspector-size"
        type="number"
        min="8"
        max="96"
        value="14"
        class="h-8 w-36 max-md:h-11"
      />
    </div>
    <div class="flex items-center justify-between gap-3">
      <Label for="macos-inspector-spacing">Line spacing</Label>
      <Select @defaultValue="1.5" as |s|>
        <s.Trigger id="macos-inspector-spacing" @size="sm" class="w-36 max-md:h-11">
          <s.Value />
        </s.Trigger>
        <s.Content>
          {{#each SPACINGS as |spacing|}}
            <s.Item @value={{spacing.value}}>{{spacing.label}}</s.Item>
          {{/each}}
        </s.Content>
      </Select>
    </div>
    <div class="flex min-h-8 items-center justify-between gap-3 max-md:min-h-11">
      <Label for="macos-inspector-hyphens">Hyphenation</Label>
      <Switch id="macos-inspector-hyphens" @defaultChecked={{true}} />
    </div>
  </div>
</template>
