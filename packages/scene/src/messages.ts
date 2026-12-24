import type { Message } from '@ember-joinery/primitives/i18n'

/**
 * Every string `@ember-joinery/scene` shows or announces itself, in English, for a translation
 * catalog. An argument (`@fallback`, `@label`) still beats each one.
 */
export const messages = {
  fallback: {
    id: 'joinery.scene.fallback',
    message: '3D view is not available. Your browser or device does not support WebGL.',
    description: 'Shown in place of a 3D scene when the browser cannot draw it.',
  },
} satisfies Record<string, Message>
