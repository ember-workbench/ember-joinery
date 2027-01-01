import { Link } from '@ember-joinery/primitives/link'

<template>
  <Link @href="/">Home</Link>
  <Link @href="https://developer.mozilla.org" style="margin-inline-start: 0.5em" as |a|>
    MDN

    {{#if a.isExternal}}
      ➚
    {{/if}}
  </Link>
</template>
