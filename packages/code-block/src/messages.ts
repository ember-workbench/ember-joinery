import type { Message } from '@ember-joinery/primitives/i18n'

/**
 * Every string `@ember-joinery/code-block` shows or announces itself, in English, for a
 * translation catalog. An argument (`@copyLabel`, `@copiedLabel`, `@variantsLabel`) still beats each one.
 */
export const messages = {
  copy: { id: 'joinery.code-block.copy', message: 'Copy' },
  copied: { id: 'joinery.code-block.copied', message: 'Copied' },
  variants: { id: 'joinery.code-block.variants', message: 'Code variant' },
} satisfies Record<string, Message>
