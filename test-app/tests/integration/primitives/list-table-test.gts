import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render, settled } from '@ember/test-helpers'
import type RouterService from '@ember/routing/router-service'
import { Combobox } from '@ember-joinery/primitives/combobox'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { isActiveLink } from '@ember-joinery/primitives/link-helper'
import { Select } from '@ember-joinery/primitives/select'
import { ComboboxHarness, the } from '@ember-joinery/test-support'
import { SelectParts } from 'test-app/tests/helpers/harnesses/primitives/select'

// The keys of a combobox, the place of a select's options, and when a link is active, for each
// set of options.

/** What each key highlights, or what it does to the list. */
const KEYS: Record<string, string> = {
  'single, auto false, loop, empty, ArrowDown': 'one two three - one two one closed one',
  'single, auto false, loop, empty, ArrowUp': 'three two one - three two three closed three',
  'single, auto false, loop, two, ArrowDown': 'two three - one two three two closed two',
  'single, auto false, loop, two, ArrowUp': 'two one - three two one two closed two',
  'single, auto false, no loop, empty, ArrowDown': 'one two three three three three two closed two',
  'single, auto false, no loop, empty, ArrowUp': 'three two one one one one two closed two',
  'single, auto false, no loop, two, ArrowDown': 'two three three three three three two closed two',
  'single, auto false, no loop, two, ArrowUp': 'two one one one one one two closed two',
  'single, auto true, loop, empty, ArrowDown': 'one two three one two three two closed two',
  'single, auto true, loop, empty, ArrowUp': 'three two one three two one two closed two',
  'single, auto true, loop, two, ArrowDown': 'two three one two three one three closed three',
  'single, auto true, loop, two, ArrowUp': 'two one three two one three one closed one',
  'single, auto true, no loop, empty, ArrowDown': 'one two three three three three two closed two',
  'single, auto true, no loop, empty, ArrowUp': 'three two one one one one two closed two',
  'single, auto true, no loop, two, ArrowDown': 'two three three three three three two closed two',
  'single, auto true, no loop, two, ArrowUp': 'two one one one one one two closed two',
  'single, auto always, loop, empty, ArrowDown': 'one two three one two three two closed two',
  'single, auto always, loop, empty, ArrowUp': 'one three two one three two three closed three',
  'single, auto always, loop, two, ArrowDown': 'one two three one two three two closed two',
  'single, auto always, loop, two, ArrowUp': 'one three two one three two three closed three',
  'single, auto always, no loop, empty, ArrowDown':
    'one two three three three three two closed two',
  'single, auto always, no loop, empty, ArrowUp': 'one one one one one one two closed two',
  'single, auto always, no loop, two, ArrowDown': 'one two three three three three two closed two',
  'single, auto always, no loop, two, ArrowUp': 'one one one one one one two closed two',
  'multiple, auto false, loop, empty, ArrowDown': 'one two three - one two one open ',
  'multiple, auto false, loop, empty, ArrowUp': 'three two one - three two three open ',
  'multiple, auto false, loop, two, ArrowDown': 'two three - one two three two open ',
  'multiple, auto false, loop, two, ArrowUp': 'two one - three two one two open ',
  'multiple, auto false, no loop, empty, ArrowDown': 'one two three three three three two open ',
  'multiple, auto false, no loop, empty, ArrowUp': 'three two one one one one two open ',
  'multiple, auto false, no loop, two, ArrowDown': 'two three three three three three two open ',
  'multiple, auto false, no loop, two, ArrowUp': 'two one one one one one two open ',
  'multiple, auto true, loop, empty, ArrowDown': 'one two three one two three two open ',
  'multiple, auto true, loop, empty, ArrowUp': 'three two one three two one two open ',
  'multiple, auto true, loop, two, ArrowDown': 'two three one two three one three open ',
  'multiple, auto true, loop, two, ArrowUp': 'two one three two one three one open ',
  'multiple, auto true, no loop, empty, ArrowDown': 'one two three three three three two open ',
  'multiple, auto true, no loop, empty, ArrowUp': 'three two one one one one two open ',
  'multiple, auto true, no loop, two, ArrowDown': 'two three three three three three two open ',
  'multiple, auto true, no loop, two, ArrowUp': 'two one one one one one two open ',
  'multiple, auto always, loop, empty, ArrowDown': 'one two three one two three two open ',
  'multiple, auto always, loop, empty, ArrowUp': 'one three two one three two three open ',
  'multiple, auto always, loop, two, ArrowDown': 'one two three one two three two open ',
  'multiple, auto always, loop, two, ArrowUp': 'one three two one three two three open ',
  'multiple, auto always, no loop, empty, ArrowDown': 'one two three three three three two open ',
  'multiple, auto always, no loop, empty, ArrowUp': 'one one one one one one two open ',
  'multiple, auto always, no loop, two, ArrowDown': 'one two three three three three two open ',
  'multiple, auto always, no loop, two, ArrowUp': 'one one one one one one two open ',
}

/** The chip that each key goes to, with the chips that stay. */
const CHIPS: Record<string, string> = {
  'ltr, one, ArrowLeft': 'input of one two three',
  'ltr, one, ArrowRight': 'two of one two three',
  'ltr, one, Backspace': 'two of two three',
  'ltr, one, Delete': 'two of two three',
  'ltr, one, Enter': 'input of one two three',
  'ltr, one, Space': 'input of one two three',
  'ltr, one, ArrowDown': 'input of one two three, open',
  'ltr, one, ArrowUp': 'input of one two three, open',
  'ltr, one, a': 'input of one two three',
  'ltr, one, Shift': 'one of one two three',
  'ltr, one, Home': 'one of one two three',
  'ltr, one, Escape': 'one of one two three',
  'ltr, two, ArrowLeft': 'one of one two three',
  'ltr, two, ArrowRight': 'three of one two three',
  'ltr, two, Backspace': 'three of one three',
  'ltr, two, Delete': 'three of one three',
  'ltr, two, Enter': 'input of one two three',
  'ltr, two, Space': 'input of one two three',
  'ltr, two, ArrowDown': 'input of one two three, open',
  'ltr, two, ArrowUp': 'input of one two three, open',
  'ltr, two, a': 'input of one two three',
  'ltr, two, Shift': 'two of one two three',
  'ltr, two, Home': 'two of one two three',
  'ltr, two, Escape': 'two of one two three',
  'ltr, three, ArrowLeft': 'two of one two three',
  'ltr, three, ArrowRight': 'input of one two three',
  'ltr, three, Backspace': 'two of one two',
  'ltr, three, Delete': 'two of one two',
  'ltr, three, Enter': 'input of one two three',
  'ltr, three, Space': 'input of one two three',
  'ltr, three, ArrowDown': 'input of one two three, open',
  'ltr, three, ArrowUp': 'input of one two three, open',
  'ltr, three, a': 'input of one two three',
  'ltr, three, Shift': 'three of one two three',
  'ltr, three, Home': 'three of one two three',
  'ltr, three, Escape': 'three of one two three',
  'ltr, input, ArrowLeft': 'three of one two three',
  'ltr, input, ArrowRight': 'input of one two three',
  'ltr, input, Backspace': 'input of one two',
  'ltr, input, Delete': 'input of one two three',
  'ltr, input, Enter': 'input of one two three',
  'ltr, input, Space': 'input of one two three',
  'ltr, input, ArrowDown': 'input of one two three, open',
  'ltr, input, ArrowUp': 'input of one two three, open',
  'ltr, input, a': 'input of one two three',
  'ltr, input, Shift': 'input of one two three',
  'ltr, input, Home': 'input of one two three',
  'ltr, input, Escape': 'input of ',
  'rtl, one, ArrowLeft': 'two of one two three',
  'rtl, one, ArrowRight': 'input of one two three',
  'rtl, one, Backspace': 'two of two three',
  'rtl, one, Delete': 'two of two three',
  'rtl, one, Enter': 'input of one two three',
  'rtl, one, Space': 'input of one two three',
  'rtl, one, ArrowDown': 'input of one two three, open',
  'rtl, one, ArrowUp': 'input of one two three, open',
  'rtl, one, a': 'input of one two three',
  'rtl, one, Shift': 'one of one two three',
  'rtl, one, Home': 'one of one two three',
  'rtl, one, Escape': 'one of one two three',
  'rtl, two, ArrowLeft': 'three of one two three',
  'rtl, two, ArrowRight': 'one of one two three',
  'rtl, two, Backspace': 'three of one three',
  'rtl, two, Delete': 'three of one three',
  'rtl, two, Enter': 'input of one two three',
  'rtl, two, Space': 'input of one two three',
  'rtl, two, ArrowDown': 'input of one two three, open',
  'rtl, two, ArrowUp': 'input of one two three, open',
  'rtl, two, a': 'input of one two three',
  'rtl, two, Shift': 'two of one two three',
  'rtl, two, Home': 'two of one two three',
  'rtl, two, Escape': 'two of one two three',
  'rtl, three, ArrowLeft': 'input of one two three',
  'rtl, three, ArrowRight': 'two of one two three',
  'rtl, three, Backspace': 'two of one two',
  'rtl, three, Delete': 'two of one two',
  'rtl, three, Enter': 'input of one two three',
  'rtl, three, Space': 'input of one two three',
  'rtl, three, ArrowDown': 'input of one two three, open',
  'rtl, three, ArrowUp': 'input of one two three, open',
  'rtl, three, a': 'input of one two three',
  'rtl, three, Shift': 'three of one two three',
  'rtl, three, Home': 'three of one two three',
  'rtl, three, Escape': 'three of one two three',
  'rtl, input, ArrowLeft': 'input of one two three',
  'rtl, input, ArrowRight': 'three of one two three',
  'rtl, input, Backspace': 'input of one two',
  'rtl, input, Delete': 'input of one two three',
  'rtl, input, Enter': 'input of one two three',
  'rtl, input, Space': 'input of one two three',
  'rtl, input, ArrowDown': 'input of one two three, open',
  'rtl, input, ArrowUp': 'input of one two three, open',
  'rtl, input, a': 'input of one two three',
  'rtl, input, Shift': 'input of one two three',
  'rtl, input, Home': 'input of one two three',
  'rtl, input, Escape': 'input of ',
}

/** What the list shows for each search and limit. */
const FILTERED: Record<string, string> = {
  'items, limit undefined, no search': '"one""two""three"',
  'items, limit undefined, o': '"one""two"',
  'items, limit undefined, e': '"one""three"',
  'items, limit undefined, zz': '',
  'items, limit -1, no search': '"one""two""three"',
  'items, limit -1, o': '"one""two"',
  'items, limit -1, e': '"one""three"',
  'items, limit -1, zz': '',
  'items, limit 0, no search': '',
  'items, limit 0, o': '',
  'items, limit 0, e': '',
  'items, limit 0, zz': '',
  'items, limit 1, no search': '"one"',
  'items, limit 1, o': '"one"',
  'items, limit 1, e': '"one"',
  'items, limit 1, zz': '',
  'items, limit 2, no search': '"one""two"',
  'items, limit 2, o': '"one""two"',
  'items, limit 2, e': '"one""three"',
  'items, limit 2, zz': '',
  'items, limit 4, no search': '"one""two""three"',
  'items, limit 4, o': '"one""two"',
  'items, limit 4, e': '"one""three"',
  'items, limit 4, zz': '',
  'items, limit 9, no search': '"one""two""three"',
  'items, limit 9, o': '"one""two"',
  'items, limit 9, e': '"one""three"',
  'items, limit 9, zz': '',
  'groups, limit undefined, no search':
    '{"value":"Odd","items":["one","three","five"]}{"value":"Even","items":["two","four"]}',
  'groups, limit undefined, o':
    '{"value":"Odd","items":["one"]}{"value":"Even","items":["two","four"]}',
  'groups, limit undefined, e': '{"value":"Odd","items":["one","three","five"]}',
  'groups, limit undefined, zz': '',
  'groups, limit -1, no search':
    '{"value":"Odd","items":["one","three","five"]}{"value":"Even","items":["two","four"]}',
  'groups, limit -1, o': '{"value":"Odd","items":["one"]}{"value":"Even","items":["two","four"]}',
  'groups, limit -1, e': '{"value":"Odd","items":["one","three","five"]}',
  'groups, limit -1, zz': '',
  'groups, limit 0, no search': '',
  'groups, limit 0, o': '',
  'groups, limit 0, e': '',
  'groups, limit 0, zz': '',
  'groups, limit 1, no search': '{"value":"Odd","items":["one"]}',
  'groups, limit 1, o': '{"value":"Odd","items":["one"]}',
  'groups, limit 1, e': '{"value":"Odd","items":["one"]}',
  'groups, limit 1, zz': '',
  'groups, limit 2, no search': '{"value":"Odd","items":["one","three"]}',
  'groups, limit 2, o': '{"value":"Odd","items":["one"]}{"value":"Even","items":["two"]}',
  'groups, limit 2, e': '{"value":"Odd","items":["one","three"]}',
  'groups, limit 2, zz': '',
  'groups, limit 4, no search':
    '{"value":"Odd","items":["one","three","five"]}{"value":"Even","items":["two"]}',
  'groups, limit 4, o': '{"value":"Odd","items":["one"]}{"value":"Even","items":["two","four"]}',
  'groups, limit 4, e': '{"value":"Odd","items":["one","three","five"]}',
  'groups, limit 4, zz': '',
  'groups, limit 9, no search':
    '{"value":"Odd","items":["one","three","five"]}{"value":"Even","items":["two","four"]}',
  'groups, limit 9, o': '{"value":"Odd","items":["one"]}{"value":"Even","items":["two","four"]}',
  'groups, limit 9, e': '{"value":"Odd","items":["one","three","five"]}',
  'groups, limit 9, zz': '',
}

/** Where the options of a select go, for the place of its trigger. */
const ALIGNED: Record<string, string> = {
  'ltr, top: 300px, left: 300px, 0': '909px auto 90px auto 0px 150px 242.5px 0',
  'ltr, top: 300px, left: 300px, 5': '909px auto 90px auto 0px 150px 392.5px 0',
  'ltr, top: 300px, left: 300px, 11': '909px auto 90px auto 0px 150px H-240.5 0',
  'ltr, top: 300px, left: 300px, empty': '909px auto 90px auto 0px 150px 242.5px 0',
  'ltr, top: 300px, left: 0, 0': '759px auto 90px auto 0px 150px 242.5px 0',
  'ltr, top: 300px, left: 0, 5': '759px auto 90px auto 0px 150px 392.5px 0',
  'ltr, top: 300px, left: 0, 11': '759px auto 90px auto 0px 150px H-240.5 0',
  'ltr, top: 300px, left: 0, empty': '759px auto 90px auto 0px 150px 242.5px 0',
  'ltr, top: 300px, right: 0, 0': '1218px auto 90px auto 0px 150px 242.5px 0',
  'ltr, top: 300px, right: 0, 5': '1218px auto 90px auto 0px 150px 392.5px 0',
  'ltr, top: 300px, right: 0, 11': '1218px auto 90px auto 0px 150px H-240.5 0',
  'ltr, top: 300px, right: 0, empty': '1218px auto 90px auto 0px 150px 242.5px 0',
  'ltr, top: 5px, left: 300px, 0': '909px auto 90px auto 0px 150px 390px 0',
  'ltr, top: 5px, left: 300px, 5': '909px auto 90px auto 0px 150px H-273 0',
  'ltr, top: 5px, left: 300px, 11': '909px auto 90px auto 0px 150px H-93 0',
  'ltr, top: 5px, left: 300px, empty': '909px auto 90px auto 0px 150px 390px 0',
  'ltr, top: 5px, left: 0, 0': '759px auto 90px auto 0px 150px 390px 0',
  'ltr, top: 5px, left: 0, 5': '759px auto 90px auto 0px 150px H-273 0',
  'ltr, top: 5px, left: 0, 11': '759px auto 90px auto 0px 150px H-93 0',
  'ltr, top: 5px, left: 0, empty': '759px auto 90px auto 0px 150px 390px 0',
  'ltr, top: 5px, right: 0, 0': '1218px auto 90px auto 0px 150px 390px 0',
  'ltr, top: 5px, right: 0, 5': '1218px auto 90px auto 0px 150px H-273 0',
  'ltr, top: 5px, right: 0, 11': '1218px auto 90px auto 0px 150px H-93 0',
  'ltr, top: 5px, right: 0, empty': '1218px auto 90px auto 0px 150px 390px 0',
  'ltr, bottom: 5px, left: 300px, 0': '909px auto 90px auto 0px 150px 47px 0',
  'ltr, bottom: 5px, left: 300px, 5': '909px auto 90px auto 0px 150px 197px 1',
  'ltr, bottom: 5px, left: 300px, 11': '909px auto 90px auto 0px 150px 384px 1',
  'ltr, bottom: 5px, left: 300px, empty': '909px auto 90px auto 0px 150px 47px 0',
  'ltr, bottom: 5px, left: 0, 0': '759px auto 90px auto 0px 150px 47px 0',
  'ltr, bottom: 5px, left: 0, 5': '759px auto 90px auto 0px 150px 197px 1',
  'ltr, bottom: 5px, left: 0, 11': '759px auto 90px auto 0px 150px 384px 1',
  'ltr, bottom: 5px, left: 0, empty': '759px auto 90px auto 0px 150px 47px 0',
  'ltr, bottom: 5px, right: 0, 0': '1218px auto 90px auto 0px 150px 47px 0',
  'ltr, bottom: 5px, right: 0, 5': '1218px auto 90px auto 0px 150px 197px 1',
  'ltr, bottom: 5px, right: 0, 11': '1218px auto 90px auto 0px 150px 384px 1',
  'ltr, bottom: 5px, right: 0, empty': '1218px auto 90px auto 0px 150px 47px 0',
  'rtl, top: 300px, left: 300px, 0': 'auto 431px 90px auto 0px 150px 242.5px 0',
  'rtl, top: 300px, left: 300px, 5': 'auto 431px 90px auto 0px 150px 392.5px 0',
  'rtl, top: 300px, left: 300px, 11': 'auto 431px 90px auto 0px 150px H-240.5 0',
  'rtl, top: 300px, left: 300px, empty': 'auto 431px 90px auto 0px 150px 242.5px 0',
  'rtl, top: 300px, left: 0, 0': 'auto 581px 90px auto 0px 150px 242.5px 0',
  'rtl, top: 300px, left: 0, 5': 'auto 581px 90px auto 0px 150px 392.5px 0',
  'rtl, top: 300px, left: 0, 11': 'auto 581px 90px auto 0px 150px H-240.5 0',
  'rtl, top: 300px, left: 0, empty': 'auto 581px 90px auto 0px 150px 242.5px 0',
  'rtl, top: 300px, right: 0, 0': 'auto 21px 90px auto 0px 150px 242.5px 0',
  'rtl, top: 300px, right: 0, 5': 'auto 21px 90px auto 0px 150px 392.5px 0',
  'rtl, top: 300px, right: 0, 11': 'auto 21px 90px auto 0px 150px H-240.5 0',
  'rtl, top: 300px, right: 0, empty': 'auto 21px 90px auto 0px 150px 242.5px 0',
  'rtl, top: 5px, left: 300px, 0': 'auto 431px 90px auto 0px 150px 390px 0',
  'rtl, top: 5px, left: 300px, 5': 'auto 431px 90px auto 0px 150px H-273 0',
  'rtl, top: 5px, left: 300px, 11': 'auto 431px 90px auto 0px 150px H-93 0',
  'rtl, top: 5px, left: 300px, empty': 'auto 431px 90px auto 0px 150px 390px 0',
  'rtl, top: 5px, left: 0, 0': 'auto 581px 90px auto 0px 150px 390px 0',
  'rtl, top: 5px, left: 0, 5': 'auto 581px 90px auto 0px 150px H-273 0',
  'rtl, top: 5px, left: 0, 11': 'auto 581px 90px auto 0px 150px H-93 0',
  'rtl, top: 5px, left: 0, empty': 'auto 581px 90px auto 0px 150px 390px 0',
  'rtl, top: 5px, right: 0, 0': 'auto 21px 90px auto 0px 150px 390px 0',
  'rtl, top: 5px, right: 0, 5': 'auto 21px 90px auto 0px 150px H-273 0',
  'rtl, top: 5px, right: 0, 11': 'auto 21px 90px auto 0px 150px H-93 0',
  'rtl, top: 5px, right: 0, empty': 'auto 21px 90px auto 0px 150px 390px 0',
  'rtl, bottom: 5px, left: 300px, 0': 'auto 431px 90px auto 0px 150px 47px 0',
  'rtl, bottom: 5px, left: 300px, 5': 'auto 431px 90px auto 0px 150px 197px 1',
  'rtl, bottom: 5px, left: 300px, 11': 'auto 431px 90px auto 0px 150px 384px 1',
  'rtl, bottom: 5px, left: 300px, empty': 'auto 431px 90px auto 0px 150px 47px 0',
  'rtl, bottom: 5px, left: 0, 0': 'auto 581px 90px auto 0px 150px 47px 0',
  'rtl, bottom: 5px, left: 0, 5': 'auto 581px 90px auto 0px 150px 197px 1',
  'rtl, bottom: 5px, left: 0, 11': 'auto 581px 90px auto 0px 150px 384px 1',
  'rtl, bottom: 5px, left: 0, empty': 'auto 581px 90px auto 0px 150px 47px 0',
  'rtl, bottom: 5px, right: 0, 0': 'auto 21px 90px auto 0px 150px 47px 0',
  'rtl, bottom: 5px, right: 0, 5': 'auto 21px 90px auto 0px 150px 197px 1',
  'rtl, bottom: 5px, right: 0, 11': 'auto 21px 90px auto 0px 150px 384px 1',
  'rtl, bottom: 5px, right: 0, empty': 'auto 21px 90px auto 0px 150px 47px 0',
}

/** Which options make each link active. */
const ACTIVE: Record<string, string> = {
  '/ at /forum/1?sort=new&page=2, /forum': '010000010100',
  '/ at /forum/1?sort=new&page=2, /forum/': '010000010100',
  '/ at /forum/1?sort=new&page=2, /forum/1': '110000111100',
  '/ at /forum/1?sort=new&page=2, /forum/1?sort=new': '110011111100',
  '/ at /forum/1?sort=new&page=2, /forum/1?page=2&sort=new': '111111111111',
  '/ at /forum/1?sort=new&page=2, /': '000000010100',
  '/ at /forum/1?sort=new&page=2, /for': '010000000000',
  '/ at /forum/1?sort=new&page=2, /nowhere': '000000000000',
  '/ at /forum/1?sort=new&page=2, /broken': '000000000000',
  '/ at /forum/1?sort=new&page=2, /apple': '000000000000',
  '/ at /forum/1?sort=new&page=2, https://example.com/forum': '000000000000',
  '/ at /forum/1?sort=new&page=2, ': '000000000000',
  '/ at /forum, /forum': '111111111111',
  '/ at /forum, /forum/': '010000000000',
  '/ at /forum, /forum/1': '000000000000',
  '/ at /forum, /forum/1?sort=new': '000000000000',
  '/ at /forum, /forum/1?page=2&sort=new': '000000000000',
  '/ at /forum, /': '000101010101',
  '/ at /forum, /for': '010000000000',
  '/ at /forum, /nowhere': '000000000000',
  '/ at /forum, /broken': '000000000000',
  '/ at /forum, /apple': '000000000000',
  '/ at /forum, https://example.com/forum': '000000000000',
  '/ at /forum, ': '000000000000',
  '/ at /, /forum': '000000000000',
  '/ at /, /forum/': '000000000000',
  '/ at /, /forum/1': '000000000000',
  '/ at /, /forum/1?sort=new': '000000000000',
  '/ at /, /forum/1?page=2&sort=new': '000000000000',
  '/ at /, /': '111111111111',
  '/ at /, /for': '000000000000',
  '/ at /, /nowhere': '000000000000',
  '/ at /, /broken': '000000000000',
  '/ at /, /apple': '000000000000',
  '/ at /, https://example.com/forum': '000000000000',
  '/ at /, ': '000000000000',
  '/ at null, /forum': '000000000000',
  '/ at null, /forum/': '000000000000',
  '/ at null, /forum/1': '000000000000',
  '/ at null, /forum/1?sort=new': '000000000000',
  '/ at null, /forum/1?page=2&sort=new': '000000000000',
  '/ at null, /': '110000000000',
  '/ at null, /for': '000000000000',
  '/ at null, /nowhere': '000000000000',
  '/ at null, /broken': '000000000000',
  '/ at null, /apple': '000000000000',
  '/ at null, https://example.com/forum': '000000000000',
  '/ at null, ': '000000000000',
  '/app/ at /forum/1?sort=new&page=2, /app/forum': '010000010100',
  '/app/ at /forum/1?sort=new&page=2, /app/forum/': '010000010100',
  '/app/ at /forum/1?sort=new&page=2, /app/forum/1': '110000111100',
  '/app/ at /forum/1?sort=new&page=2, /app/forum/1?sort=new': '110011111100',
  '/app/ at /forum/1?sort=new&page=2, /app/forum/1?page=2&sort=new': '111111111111',
  '/app/ at /forum/1?sort=new&page=2, /app/': '000000010100',
  '/app/ at /forum/1?sort=new&page=2, /app/for': '010000000000',
  '/app/ at /forum/1?sort=new&page=2, /app/nowhere': '000000000000',
  '/app/ at /forum/1?sort=new&page=2, /app/broken': '000000000000',
  '/app/ at /forum/1?sort=new&page=2, /apple': '000000000000',
  '/app/ at /forum/1?sort=new&page=2, https://example.com/forum': '000000000000',
  '/app/ at /forum/1?sort=new&page=2, ': '000000000000',
  '/app/ at /forum, /app/forum': '111111111111',
  '/app/ at /forum, /app/forum/': '010000000000',
  '/app/ at /forum, /app/forum/1': '000000000000',
  '/app/ at /forum, /app/forum/1?sort=new': '000000000000',
  '/app/ at /forum, /app/forum/1?page=2&sort=new': '000000000000',
  '/app/ at /forum, /app/': '000101010101',
  '/app/ at /forum, /app/for': '010000000000',
  '/app/ at /forum, /app/nowhere': '000000000000',
  '/app/ at /forum, /app/broken': '000000000000',
  '/app/ at /forum, /apple': '000000000000',
  '/app/ at /forum, https://example.com/forum': '000000000000',
  '/app/ at /forum, ': '000000000000',
  '/app/ at /, /app/forum': '000000000000',
  '/app/ at /, /app/forum/': '000000000000',
  '/app/ at /, /app/forum/1': '000000000000',
  '/app/ at /, /app/forum/1?sort=new': '000000000000',
  '/app/ at /, /app/forum/1?page=2&sort=new': '000000000000',
  '/app/ at /, /app/': '111111111111',
  '/app/ at /, /app/for': '000000000000',
  '/app/ at /, /app/nowhere': '000000000000',
  '/app/ at /, /app/broken': '000000000000',
  '/app/ at /, /apple': '000000000000',
  '/app/ at /, https://example.com/forum': '000000000000',
  '/app/ at /, ': '000000000000',
  '/app/ at null, /app/forum': '000000000000',
  '/app/ at null, /app/forum/': '000000000000',
  '/app/ at null, /app/forum/1': '000000000000',
  '/app/ at null, /app/forum/1?sort=new': '000000000000',
  '/app/ at null, /app/forum/1?page=2&sort=new': '000000000000',
  '/app/ at null, /app/': '110000000000',
  '/app/ at null, /app/for': '000000000000',
  '/app/ at null, /app/nowhere': '000000000000',
  '/app/ at null, /app/broken': '000000000000',
  '/app/ at null, /apple': '000000000000',
  '/app/ at null, https://example.com/forum': '000000000000',
  '/app/ at null, ': '000000000000',
  '/app at /forum/1?sort=new&page=2, /app/forum': '000000010100',
  '/app at /forum/1?sort=new&page=2, /app/forum/': '000000010100',
  '/app at /forum/1?sort=new&page=2, /app/forum/1': '000000111100',
  '/app at /forum/1?sort=new&page=2, /app/forum/1?sort=new': '000011111100',
  '/app at /forum/1?sort=new&page=2, /app/forum/1?page=2&sort=new': '001111111111',
  '/app at /forum/1?sort=new&page=2, /app/': '000000010100',
  '/app at /forum/1?sort=new&page=2, /app/for': '000000000000',
  '/app at /forum/1?sort=new&page=2, /app/nowhere': '000000000000',
  '/app at /forum/1?sort=new&page=2, /app/broken': '000000000000',
  '/app at /forum/1?sort=new&page=2, /apple': '000000000000',
  '/app at /forum/1?sort=new&page=2, https://example.com/forum': '000000000000',
  '/app at /forum/1?sort=new&page=2, ': '000000000000',
  '/app at /forum, /app/forum': '001111111111',
  '/app at /forum, /app/forum/': '000000000000',
  '/app at /forum, /app/forum/1': '000000000000',
  '/app at /forum, /app/forum/1?sort=new': '000000000000',
  '/app at /forum, /app/forum/1?page=2&sort=new': '000000000000',
  '/app at /forum, /app/': '000101010101',
  '/app at /forum, /app/for': '000000000000',
  '/app at /forum, /app/nowhere': '000000000000',
  '/app at /forum, /app/broken': '000000000000',
  '/app at /forum, /apple': '000000000000',
  '/app at /forum, https://example.com/forum': '000000000000',
  '/app at /forum, ': '000000000000',
  '/app at /, /app/forum': '000000000000',
  '/app at /, /app/forum/': '000000000000',
  '/app at /, /app/forum/1': '000000000000',
  '/app at /, /app/forum/1?sort=new': '000000000000',
  '/app at /, /app/forum/1?page=2&sort=new': '000000000000',
  '/app at /, /app/': '001111111111',
  '/app at /, /app/for': '000000000000',
  '/app at /, /app/nowhere': '000000000000',
  '/app at /, /app/broken': '000000000000',
  '/app at /, /apple': '000000000000',
  '/app at /, https://example.com/forum': '000000000000',
  '/app at /, ': '000000000000',
  '/app at null, /app/forum': '000000000000',
  '/app at null, /app/forum/': '000000000000',
  '/app at null, /app/forum/1': '000000000000',
  '/app at null, /app/forum/1?sort=new': '000000000000',
  '/app at null, /app/forum/1?page=2&sort=new': '000000000000',
  '/app at null, /app/': '000000000000',
  '/app at null, /app/for': '000000000000',
  '/app at null, /app/nowhere': '000000000000',
  '/app at null, /app/broken': '000000000000',
  '/app at null, /apple': '000000000000',
  '/app at null, https://example.com/forum': '000000000000',
  '/app at null, ': '000000000000',
}

const json = (item: unknown) => JSON.stringify(item)

const items = ['one', 'two', 'three']
const groups = [
  { value: 'Odd', items: ['one', 'three', 'five'] },
  { value: 'Even', items: ['two', 'four'] },
]

module('Integration | primitives | lists, each option', function (hooks) {
  setupRenderingTest(hooks)

  async function key(element: Element, name: string): Promise<void> {
    element.dispatchEvent(
      new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true }),
    )
    await settled()
  }

  test('the arrows in a combobox', async function () {
    const seen: Record<string, string> = {}
    for (const multiple of [false, true]) {
      for (const auto of [false, true, 'always'] as const) {
        for (const loop of [true, false]) {
          for (const chosen of [undefined, 'two']) {
            for (const arrow of ['ArrowDown', 'ArrowUp']) {
              const value = multiple && chosen ? [chosen] : chosen
              await render(
                <template>
                  <Combobox
                    @items={{items}}
                    @multiple={{multiple}}
                    @autoHighlight={{auto}}
                    @loopFocus={{loop}}
                    @defaultValue={{value}}
                    as |c|
                  >
                    <c.Input aria-label="Number" />
                    <c.Content>
                      <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
                    </c.Content>
                  </Combobox>
                </template>,
              )
              const combobox = new ComboboxHarness()
              const at: string[] = []
              for (let press = 0; press < 6; press++) {
                await key(combobox.input!, arrow)
                at.push(combobox.highlighted ?? '-')
              }
              const other = arrow === 'ArrowDown' ? 'ArrowUp' : 'ArrowDown'
              await key(combobox.input!, other)
              at.push(combobox.highlighted ?? '-')
              await key(combobox.input!, 'Enter')
              at.push(combobox.isOpen ? 'open' : 'closed', combobox.inputValue)
              const name = [
                multiple ? 'multiple' : 'single',
                `auto ${auto}`,
                loop ? 'loop' : 'no loop',
              ]
              seen[`${name.join(', ')}, ${chosen ?? 'empty'}, ${arrow}`] = at.join(' ')
            }
          }
        }
      }
    }
    await the(seen).should.deep.equal(KEYS)
  })

  test('the keys on a chip, and in the input beside them', async function () {
    const seen: Record<string, string> = {}
    for (const dir of ['ltr', 'rtl'] as const) {
      for (const from of [0, 1, 2, 3]) {
        const names = [
          'ArrowLeft',
          'ArrowRight',
          'Backspace',
          'Delete',
          'Enter',
          ' ',
          'ArrowDown',
          'ArrowUp',
        ]
        for (const name of [...names, 'a', 'Shift', 'Home', 'Escape']) {
          await render(
            <template>
              <DirectionProvider @dir={{dir}}>
                <Combobox @items={{items}} @multiple={{true}} @defaultValue={{items}} as |c|>
                  <div {{c.chips}}>
                    <c.Value as |values|>
                      {{#each values as |value|}}
                        <c.Chip @value={{value}}>{{value}}</c.Chip>
                      {{/each}}
                      <c.Input aria-label="Numbers" />
                    </c.Value>
                  </div>
                  <c.Content>
                    <c.List as |item|><c.Item @value={{item}}>{{item}}</c.Item></c.List>
                  </c.Content>
                </Combobox>
              </DirectionProvider>
            </template>,
          )
          const combobox = new ComboboxHarness()
          const chips = () => [
            ...document.querySelectorAll<HTMLElement>('[data-test-jn-part="chip"]'),
          ]
          const start = chips()[from] ?? combobox.input!
          start.focus()
          await key(start, name)
          const active = document.activeElement
          let to = active?.textContent.trim()
          if (active === combobox.input) to = 'input'
          else if (active === document.body) to = 'nothing'
          const left = chips().map(chip => chip.textContent.trim())
          seen[`${dir}, ${items[from] ?? 'input'}, ${name === ' ' ? 'Space' : name}`] =
            `${to} of ${left.join(' ')}${combobox.isOpen ? ', open' : ''}`
        }
      }
    }
    await the(seen).should.deep.equal(CHIPS)
  })

  test('the items that match, up to a limit', async function () {
    const seen: Record<string, string> = {}
    for (const [kind, all] of [
      ['items', items],
      ['groups', groups],
    ] as const) {
      for (const limit of [undefined, -1, 0, 1, 2, 4, 9]) {
        for (const search of ['', 'o', 'e', 'zz']) {
          await render(
            <template>
              <Combobox @items={{all}} @limit={{limit}} @defaultInputValue={{search}} as |c|>
                <c.Input aria-label="Number" />
                <c.Content>
                  <c.List as |item|>{{json item}}</c.List>
                </c.Content>
              </Combobox>
            </template>,
          )
          const combobox = new ComboboxHarness()
          await key(combobox.input!, 'ArrowDown')
          seen[`${kind}, limit ${limit}, ${search || 'no search'}`] =
            combobox.list?.textContent.replace(/\s+/g, ' ').trim() ?? 'none'
        }
      }
    }
    await the(seen).should.deep.equal(FILTERED)
  })

  test('the options of a select over its trigger', async function () {
    const seen: Record<string, string> = {}
    const numbers = Array.from({ length: 12 }, (_, index) => `${index}`)
    for (const dir of ['ltr', 'rtl'] as const) {
      for (const place of ['top: 300px', 'top: 5px', 'bottom: 5px']) {
        for (const side of ['left: 300px', 'left: 0', 'right: 0']) {
          for (const chosen of ['0', '5', '11', undefined]) {
            const stage = document.createElement('style')
            stage.textContent = `
              .at-stage { position: fixed; ${place}; ${side} }
              .at-stage button { width: 160px; height: 30px; padding: 0 8px; border: 0; display: flex; justify-content: start }
              .at-content { padding: 3px 4px 5px; border: solid; border-width: 1px 2px 3px }
              .at-content [role=option] { width: 200px; height: 30px; padding: 0 8px }
              .at-view { padding: 6px 0 7px }`
            document.head.append(stage)
            await render(
              <template>
                <DirectionProvider @dir={{dir}}>
                  <div class="at-stage">
                    <Select @defaultValue={{chosen}} as |s|>
                      <s.Trigger aria-label="Number"><s.Value @placeholder="-" /></s.Trigger>
                      <s.Content class="at-content">
                        <s.Viewport class="at-view">
                          {{#each numbers as |number|}}
                            <s.Item @value={{number}} as |item|>
                              <item.ItemText>{{number}}</item.ItemText>
                            </s.Item>
                          {{/each}}
                        </s.Viewport>
                      </s.Content>
                    </Select>
                  </div>
                </DirectionProvider>
              </template>,
            )
            const select = new SelectParts()
            await select.open()
            const wrapper = select.content!.parentElement!.style
            const styles = ['left', 'right', 'min-width', 'top', 'bottom', 'min-height'].map(name =>
              wrapper.getPropertyValue(name),
            )
            const down = window.innerHeight - parseFloat(wrapper.height)
            const list = select.content!.querySelector('.at-view')!
            seen[`${dir}, ${place}, ${side}, ${chosen ?? 'empty'}`] = [
              ...styles.map(value => value || '-'),
              `${window.innerHeight / 2 > down ? `H-${down}` : wrapper.height}`,
              list.scrollTop,
            ].join(' ')
            stage.remove()
          }
        }
      }
    }
    await the(seen).should.deep.equal(ALIGNED)
  })

  test('when a link is active', async function () {
    const router = (rootURL: string, currentURL: string | null) => {
      const url = new URL(currentURL ?? '/', location.href)
      return {
        rootURL,
        currentURL,
        currentRoute: { queryParams: { ...Object.fromEntries(url.searchParams), off: null } },
        recognize(path: string) {
          if (path.includes('broken')) throw new Error('broken')
          const name = path.slice(rootURL.length).split('?')[0]!.split('/').join('.')
          return path.includes('nowhere') ? null : { name: `${name || 'home'}.index`, parent: null }
        },
        isActive: (name: string) =>
          `${url.pathname.slice(1).split('/').join('.') || 'home'}.index`.startsWith(name),
      } as unknown as RouterService
    }
    const seen: Record<string, string> = {}
    for (const root of ['/', '/app/', '/app']) {
      const at = root === '/' ? '' : '/app'
      for (const current of ['/forum/1?sort=new&page=2', '/forum', '/', null]) {
        for (const href of [
          `${at}/forum`,
          `${at}/forum/`,
          `${at}/forum/1`,
          `${at}/forum/1?sort=new`,
          `${at}/forum/1?page=2&sort=new`,
          `${at}/`,
          `${at}/for`,
          `${at}/nowhere`,
          `${at}/broken`,
          '/apple',
          'https://example.com/forum',
          '',
        ]) {
          const active = [false, true, ['sort'], [], ['off'], ['page', 'sort']].flatMap(params =>
            [false, true].map(below =>
              isActiveLink(router(root, current), href, params, below) ? 1 : 0,
            ),
          )
          seen[`${root} at ${current}, ${href}`] = active.join('')
        }
      }
    }
    await the(seen).should.deep.equal(ACTIVE)
  })
})
