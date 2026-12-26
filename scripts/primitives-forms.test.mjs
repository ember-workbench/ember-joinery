// The rules of the form parts of @ember-joinery/primitives, case by case: the range that a click
// makes, which days match, a crop with a fixed ratio, and the warnings of a questionnaire. The
// expected results are in fixtures/primitives-forms.json. To write them again after a change that
// is meant to move them:
//
//   UPDATE=1 node --test scripts/primitives-forms.test.mjs
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const here = dirname(fileURLToPath(import.meta.url))
const src = process.env.PRIMITIVES_SRC ?? join(here, '../packages/primitives/src')
const load = file => import(pathToFileURL(resolve(src, file)).href)

const dates = await load('calendar/dates.ts')
const image = await load('image-edit/edit.ts')
const questionnaire = await load('questionnaire/utils.ts')

const day = number => number && new Date(2024, 4, number)
const days = [1, 2, 3, 4, 5, 6, 7, 8, 9]
const shown = range =>
  range ? `${range.from?.getDate() ?? ''}-${range.to?.getDate() ?? ''}` : 'none'

/** Each click from May 1 to 9, for a range and its limits. */
function ranges() {
  const cases = {}
  for (const [from, to] of [[], [4], [undefined, 4], [3, 6], [4, 4]]) {
    for (const [min, max] of [[], [1], [3], [0, 3]]) {
      for (const required of [false, true]) {
        const name = `${from ?? ''}-${to ?? ''} min ${min} max ${max} required ${required}`
        const range = { from: day(from), to: day(to) }
        cases[name] = days
          .map(click => shown(dates.addToRange(day(click), range, min, max, required)))
          .join(' ')
      }
    }
  }
  return cases
}

const MATCHERS = {
  always: true,
  never: false,
  date: day(3),
  dates: [[day(3), day(5)]],
  range: { from: day(3), to: day(5) },
  'range the other way': { from: day(5), to: day(3) },
  'range with no end': { from: day(3), to: undefined },
  'day of the week': { dayOfWeek: 1 },
  'days of the week': { dayOfWeek: [0, 6] },
  before: { before: day(4) },
  after: { after: day(4) },
  between: { after: day(3), before: day(7) },
  outside: { after: day(7), before: day(3) },
  function: date => date.getDate() > 6,
  several: [day(1), { after: day(7) }],
  'an object of another kind': {},
  none: undefined,
}

/** The first day of the week where Intl has no week data. */
function weeks() {
  const proto = Intl.Locale.prototype
  const saved = ['getWeekInfo', 'weekInfo'].map(name => [
    name,
    Object.getOwnPropertyDescriptor(proto, name),
  ])
  for (const [name] of saved) delete proto[name]
  try {
    const locales = ['en-US', 'de-DE', 'ar-EG', 'dv-MV', 'ja-JP', 'es-AR', 'no locale']
    return Object.fromEntries(locales.map(locale => [locale, dates.weekInfo(locale)]))
  } finally {
    for (const [name, value] of saved) if (value) Object.defineProperty(proto, name, value)
  }
}

function locales() {
  const cases = {}
  for (const args of [
    [],
    ['no locale'],
    ['de'],
    ['fa-IR-u-ca-persian-nu-arabext'],
    ['fa-IR-u-ca-persian', 'gregory', 'latn'],
    ['ar-SA', 'islamic-umalqura', 'arab'],
    ['en-US', 'no calendar'],
  ]) {
    const { tag, language, calendar, numerals } = dates.calendarLocale(...args)
    cases[args.join(', ')] = [tag, language, calendar, numerals].join(' ')
  }
  return cases
}

/** A crop in an image of 400 x 300, after a drag of each handle in and out. */
function crops() {
  const cases = {}
  const start = image.setCrop(image.createImageEdit(400, 300), {
    x: 100,
    y: 80,
    width: 160,
    height: 120,
  })
  for (const ratio of image.CROP_RATIOS) {
    const edit = image.setCropRatio(start, ratio)
    for (const handle of image.CROP_HANDLES) {
      const moves = [
        [30, 10],
        [-30, -40],
        [500, 500],
        [-500, -500],
      ]
      cases[`${ratio} ${handle}`] = moves
        .map(([dx, dy]) => image.resizeCrop(edit, handle, dx, dy).crop)
        .map(({ x, y, width, height }) => `${x},${y} ${width}x${height}`)
    }
  }
  return cases
}

const choice = (value, disabled) => ({ value, disabled })
const item = (name, choices, settings) => ({ name, choices, ...settings })
const rendered = (name, choices, settings) => ({
  name,
  disabled: false,
  required: false,
  choices: choices.map(({ value, disabled = false }) => ({ value, disabled })),
  ...settings,
})
const AB = [choice('a'), choice('b')]

function warnings() {
  const cases = {
    same: [[item('one', AB)], [rendered('one', AB)]],
    'not rendered': [[item('one', AB), item('two', AB, { disabled: true })], []],
    'other settings': [
      [item('one', [], { disabled: true }), item('two', [], { required: true })],
      [rendered('one', []), rendered('two', [])],
    ],
    'a choice that is not rendered': [[item('one', AB)], [rendered('one', [choice('b')])]],
    'a choice with another disabled': [
      [item('one', [choice('a', true), choice('b')])],
      [rendered('one', [choice('a'), choice('b', true)])],
    ],
    'a choice that is not defined': [[item('one', undefined)], [rendered('one', [choice('c')])]],
    'another order': [[item('one', AB)], [rendered('one', [...AB].reverse())]],
    'another order, one disabled': [
      [item('one', [choice('c', true), ...AB])],
      [rendered('one', [...AB, choice('c', true)])],
    ],
    'an item that is not defined': [
      [item('one', AB)],
      [rendered('one', AB), rendered('two', []), rendered('three', [], { disabled: true })],
    ],
  }
  return Object.fromEntries(
    Object.entries(cases).flatMap(([name, [items, registrations]]) => [
      [name, questionnaire.collectionRegistrationWarnings(items, registrations, null)],
      [
        `${name}, with shortcuts`,
        questionnaire.collectionRegistrationWarnings(items, registrations, 'letters'),
      ],
    ]),
  )
}

const actual = {
  ranges: ranges(),
  matches: Object.fromEntries(
    Object.entries(MATCHERS).map(([name, matcher]) => [
      name,
      days.filter(number => dates.isMatch(day(number), matcher)).join(' '),
    ]),
  ),
  weeks: weeks(),
  locales: locales(),
  crops: crops(),
  warnings: warnings(),
}

const fixture = join(here, 'fixtures/primitives-forms.json')
if (process.env.UPDATE) writeFileSync(fixture, `${JSON.stringify(actual, null, 2)}\n`)
const expected = JSON.parse(readFileSync(fixture, 'utf8'))

for (const [group, cases] of Object.entries(expected)) {
  test(`primitives, forms: ${group}`, async t => {
    assert.deepEqual(Object.keys(actual[group]), Object.keys(cases))
    for (const [name, wanted] of Object.entries(cases)) {
      await t.test(name, () => assert.deepEqual(actual[group][name], wanted))
    }
  })
}
