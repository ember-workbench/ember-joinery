import { ImageEditor } from '@ember-joinery/ember'

// A picture drawn as SVG, so the example needs no file: a sky, a sun and a hill.
const PICTURE = URL.createObjectURL(
  new Blob(
    [
      `<svg xmlns="http://www.w3.org/2000/svg" width="480" height="320">
        <rect width="480" height="320" fill="#38bdf8"/>
        <circle cx="360" cy="90" r="44" fill="#facc15"/>
        <path d="M0 230 Q 160 150 320 220 T 480 200 V 320 H 0 Z" fill="#16a34a"/>
      </svg>`,
    ],
    { type: 'image/svg+xml' },
  ),
)

<template>
  <div dir="rtl" class="w-full max-w-3xl">
    <ImageEditor @src={{PICTURE}} @alt="شمس فوق تلة خضراء" @label="محرر الصور" @name="photo" />
  </div>
</template>
