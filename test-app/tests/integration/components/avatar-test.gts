import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { Plus } from 'lucide'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { Avatar, AvatarGroup, Icon, type AvatarSize } from '@ember-joinery/ember'
import { AvatarGroupHarness, AvatarHarness, IconHarness, the } from '@ember-joinery/test-support'

const SIZES: AvatarSize[] = ['default', 'sm', 'lg']

// A 1×1 grey PNG, so an image loads without the network.
const IMAGE =
  'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAAAAAA6fptVAAAACklEQVR4nGNgAAAAAgABSK+kcQAAAABJRU5ErkJggg=='
// Not an image: it fails at once, so the fallback shows.
const BROKEN = 'data:image/png;base64,AAAA'

/**
 * Upstream draws the initials and the count `--muted-foreground` on `--muted`, 4.34:1 in the
 * default theme, under the 4.5:1 WCAG AA asks of their 14px text (the Avatar page's
 * Accessibility notes say how an app can darken it). So the audit runs every rule but colour
 * contrast over all of each test, then colour contrast over all of it but those two.
 */
const ALL_BUT_CONTRAST = { rules: { 'color-contrast': { enabled: false } } }
const BUT_THE_INITIALS = {
  include: [['#ember-testing-container']],
  exclude: [['[data-slot="avatar-fallback"]'], ['[data-slot="avatar-group-count"]']],
}

/** A rendered length in pixels. */
const px = (value: string) => Number.parseFloat(value)

module('Integration | components | avatar', function (hooks) {
  setupRenderingTest(hooks)

  test('it renders upstream classes and data attributes on every part', async function () {
    await render(
      <template>
        <Avatar @name="loaded" as |a|>
          <a.Image @src={{IMAGE}} alt="@shadcn" />
          <a.Fallback>CN</a.Fallback>
          <a.Badge />
        </Avatar>
        <Avatar @name="broken" as |a|>
          <a.Image @src={{BROKEN}} alt="@shadcn" />
          <a.Fallback>CN</a.Fallback>
        </Avatar>
      </template>,
    )
    const loaded = new AvatarHarness('loaded')
    // Radix's root, a span
    await loaded.tagNameOf('element').should.equal('span')
    await loaded.classesOf('element').should.include('jn-avatar')
    // the marker its parts look for
    await loaded.classesOf('element').should.include('group/avatar')
    await loaded.attributeOf('element', 'data-slot').should.equal('avatar')
    await loaded.attributeOf('element', 'data-size').should.equal('default')
    await loaded.attributeOf('element', 'data-test-jn').should.equal('avatar')
    await loaded.tagNameOf('image').should.equal('img')
    await loaded.classesOf('image').should.include('jn-avatar-image')
    await loaded.attributeOf('image', 'data-slot').should.equal('avatar-image')
    await loaded.attributeOf('image', 'src').should.equal(IMAGE)
    await loaded.tagNameOf('badge').should.equal('span')
    await loaded.classesOf('badge').should.include('jn-avatar-badge')
    await loaded.attributeOf('badge', 'data-slot').should.equal('avatar-badge')
    // the fallback goes once the image loads
    await loaded.read('fallback').should.be.null()

    const broken = new AvatarHarness('broken')
    await broken.read('image').should.be.null()
    await broken.tagNameOf('fallback').should.equal('span')
    await broken.classesOf('fallback').should.include('jn-avatar-fallback')
    await broken.attributeOf('fallback', 'data-slot').should.equal('avatar-fallback')
    await broken.textOf('fallback').should.equal('CN')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })

  test('every size renders its data attribute, and the style sheet sizes it', async function () {
    await render(
      <template>
        {{#each SIZES as |size|}}
          <Avatar @size={{size}} @name={{size}} as |a|>
            <a.Image @src={{BROKEN}} alt="@shadcn" />
            <a.Fallback>CN</a.Fallback>
          </Avatar>
        {{/each}}
      </template>,
    )
    const expected = { default: 32, sm: 24, lg: 40 }
    for (const size of SIZES) {
      const avatar = new AvatarHarness(size)
      await avatar.read('size').should.equal(size)
      // `${size}: size-${expected[size] / 4}`
      await the(px(await avatar.styleOf('element', 'width'))).should.equal(expected[size])
      await the(px(await avatar.styleOf('element', 'height'))).should.equal(expected[size])
    }
    // text-sm
    await new AvatarHarness('default').styleOf('fallback', 'font-size').should.equal('14px')
    // text-xs in a small avatar
    await new AvatarHarness('sm').styleOf('fallback', 'font-size').should.equal('12px')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })

  test('its style sheet makes it round, with the image filling it and a muted fallback', async function () {
    await render(
      <template>
        <Avatar @name="image" as |a|>
          <a.Image @src={{IMAGE}} alt="@shadcn" />
          <a.Fallback>CN</a.Fallback>
        </Avatar>
        <Avatar @name="fallback" as |a|>
          <a.Fallback>CN</a.Fallback>
        </Avatar>
      </template>,
    )
    const image = new AvatarHarness('image')
    await image.styleOf('element', 'display').should.equal('flex')
    await image.styleOf('element', 'position').should.equal('relative')
    // rounded-full
    await the(px(await image.styleOf('element', 'border-top-left-radius'))).should.not.be.below(16)
    await image.styleOf('element', 'flex-shrink').should.equal('0')
    // a border drawn over the image
    await image.styleOf('element', 'position', '::after').should.equal('absolute')
    await image.styleOf('element', 'border-top-width', '::after').should.equal('1px')
    await image.styleOf('element', 'mix-blend-mode', '::after').should.equal('darken')

    // size-full
    await image.styleOf('image', 'width').should.equal('32px')
    await image.styleOf('image', 'object-fit').should.equal('cover')
    await image.styleOf('image', 'aspect-ratio').should.equal('1 / 1')

    const fallback = new AvatarHarness('fallback')
    await fallback.styleOf('fallback', 'display').should.equal('flex')
    await fallback.styleOf('fallback', 'justify-content').should.equal('center')
    await fallback.styleOf('fallback', 'width').should.equal('32px')
    // bg-muted behind the initials
    await fallback.styleOf('fallback', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    // no image: idle, and the fallback shows
    await fallback.read('status').should.equal('idle')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })

  test('a badge sits on the bottom end corner, sized by the avatar, and hides its icon when small', async function () {
    await render(
      <template>
        {{#each SIZES as |size|}}
          <Avatar @size={{size}} @name={{size}} as |a|>
            <a.Image @src={{IMAGE}} alt="@shadcn" />
            <a.Badge><Icon @icon={{Plus}} /></a.Badge>
          </Avatar>
        {{/each}}
        <Avatar @name="dot" as |a|>
          <a.Image @src={{IMAGE}} alt="@shadcn" />
          <span {{a.badge}} class="mine"></span>
        </Avatar>
      </template>,
    )
    const expected = { default: 10, sm: 8, lg: 12 }
    for (const size of SIZES) {
      const avatar = new AvatarHarness(size)
      // `${size} badge`
      await the(px(await avatar.styleOf('badge', 'width'))).should.equal(expected[size])
      const box = await avatar.boxOf()
      const corner = await avatar.boxOf('badge')
      // on the right, left to right
      await the(corner.right).should.equal(box.right)
      // at the bottom
      await the(corner.bottom).should.equal(box.bottom)
    }
    /** The badge's icon in the avatar of `size`. */
    const icon = (size: AvatarSize) => new AvatarHarness(size).find(IconHarness)
    // a small avatar's badge hides its icon
    await icon('sm').styleOf('element', 'display').should.equal('none')
    // size-2
    await icon('default').styleOf('element', 'width').should.equal('8px')
    await icon('lg').styleOf('element', 'width').should.equal('8px')

    const dot = new AvatarHarness('dot')
    await dot.classesOf('badge').should.include('jn-avatar-badge')
    await dot.classesOf('badge').should.include('mine')
    // the modifier makes your own element the badge
    await dot.read('hasBadge').should.be.true()
    await a11yAudit()
  })

  test('a group overlaps its avatars, rings them, and ends in a count sized like them', async function () {
    await render(
      <template>
        <AvatarGroup @name="team" as |g|>
          <Avatar as |a|><a.Image @src={{IMAGE}} alt="@shadcn" /></Avatar>
          <Avatar as |a|><a.Image @src={{IMAGE}} alt="@maxleiter" /></Avatar>
          <g.Count>+3</g.Count>
        </AvatarGroup>
        <AvatarGroup @name="large" as |g|>
          <Avatar @size="lg" as |a|><a.Image @src={{IMAGE}} alt="@shadcn" /></Avatar>
          <g.Count><Icon @icon={{Plus}} /></g.Count>
        </AvatarGroup>
      </template>,
    )
    const team = new AvatarGroupHarness('team')
    await team.tagNameOf('element').should.equal('div')
    await team.classesOf('element').should.include('jn-avatar-group')
    await team.classesOf('element').should.include('group/avatar-group')
    await team.attributeOf('element', 'data-slot').should.equal('avatar-group')
    await team.read('avatars').should.have.length(2)
    await team.read('count').should.equal('+3')
    await team.classesOf('countElement').should.include('jn-avatar-group-count')
    await team.attributeOf('countElement', 'data-slot').should.equal('avatar-group-count')

    const [first, second] = team.avatars
    // -space-x-2: each overlaps the next by 8px
    await first!.styleOf('element', 'margin-inline-end').should.equal('-8px')
    const a = await first!.boxOf()
    const b = await second!.boxOf()
    // the second starts inside the first
    await the(b.left < a.right && b.left > a.left).should.be.true()
    // ring-2 ring-background
    await first!.styleOf('element', 'box-shadow').should.not.equal('none')
    // like its avatars
    await team.styleOf('countElement', 'width').should.equal('32px')

    const large = new AvatarGroupHarness('large')
    // beside lg avatars
    await large.styleOf('countElement', 'width').should.equal('40px')
    // an icon, no text
    await large.read('count').should.equal('')
    // the icon grows with them
    await large.find(IconHarness).styleOf('element', 'width').should.equal('20px')
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })

  test('RTL: the badge moves to the left, and the group overlaps the other way', async function () {
    await render(
      <template>
        <DirectionProvider @dir="rtl">
          <Avatar @name="rtl" as |a|>
            <a.Image @src={{IMAGE}} alt="@shadcn" />
            <a.Badge />
          </Avatar>
          <AvatarGroup @name="group" as |g|>
            <Avatar as |a|><a.Image @src={{IMAGE}} alt="@shadcn" /></Avatar>
            <Avatar as |a|><a.Image @src={{IMAGE}} alt="@evilrabbit" /></Avatar>
            <g.Count>+٣</g.Count>
          </AvatarGroup>
        </DirectionProvider>
      </template>,
    )
    const avatar = new AvatarHarness('rtl')
    const box = await avatar.boxOf()
    // end-0: the left
    await the((await avatar.boxOf('badge')).left).should.equal(box.left)

    const [first, second] = new AvatarGroupHarness('group').avatars
    const a = await first!.boxOf()
    const b = await second!.boxOf()
    // the second overlaps the first from the left
    await the(b.right > a.left && b.right < a.right).should.be.true()
    // its margin on the left
    await the(px(await first!.styleOf('element', 'margin-left'))).should.equal(-8)
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })

  test('it takes attributes and classes, @as, and @src on the avatar', async function () {
    await render(
      <template>
        <Avatar @name="mine" @as="div" @src={{IMAGE}} class="grayscale" title="Ada" as |a|>
          <a.Image class="mine" alt="Ada Lovelace" />
          <a.Fallback @as="div">AL</a.Fallback>
        </Avatar>
      </template>,
    )
    const avatar = new AvatarHarness('mine')
    await avatar.tagNameOf('element').should.equal('div')
    await avatar.classesOf('element').should.include('grayscale')
    await avatar.classesOf('element').should.include('jn-avatar')
    await avatar.attributeOf('element', 'title').should.equal('Ada')
    await avatar.classesOf('image').should.include('mine')
    await avatar.classesOf('image').should.include('jn-avatar-image')
    await avatar.read('label').should.equal('Ada Lovelace')
    await avatar.read('isLoaded').should.be.true()
    await a11yAudit()
  })

  test('the harness reads the status, label, fallback and badge', async function (assert) {
    await render(
      <template>
        <Avatar @name="loaded" as |a|>
          <a.Image @src={{IMAGE}} alt="@evilrabbit" />
          <a.Fallback>ER</a.Fallback>
          <a.Badge />
        </Avatar>
        <Avatar @name="broken" @size="sm" as |a|>
          <a.Image @src={{BROKEN}} alt="@evilrabbit" />
          <a.Fallback> ER </a.Fallback>
        </Avatar>
        <Avatar @name="icon" as |a|>
          <a.Fallback><Icon @icon={{Plus}} @label="Add someone" /></a.Fallback>
        </Avatar>
      </template>,
    )
    const loaded = new AvatarHarness('loaded')
    await loaded.read('status').should.equal('loaded')
    await loaded.read('isLoaded').should.be.true()
    await loaded.read('isLoading').should.be.false()
    await loaded.read('label').should.equal('@evilrabbit')
    await loaded.read('src').should.equal(IMAGE)
    await loaded.read('fallbackText').should.equal('')
    await loaded.read('hasBadge').should.be.true()

    const broken = new AvatarHarness('broken')
    await broken.read('status').should.equal('error')
    await broken.read('isError').should.be.true()
    // whitespace trimmed
    await broken.read('fallbackText').should.equal('ER')
    await broken.read('label').should.equal('ER')
    await broken.read('src').should.be.null()
    await broken.read('size').should.equal('sm')
    await broken.read('hasBadge').should.be.false()

    const icon = new AvatarHarness('icon')
    await icon.find(IconHarness).read('label').should.equal('Add someone')
    assert.throws(() => new AvatarHarness('missing').element, /no avatar "missing" found/)
    await a11yAudit(ALL_BUT_CONTRAST)
    await a11yAudit(BUT_THE_INITIALS, { runOnly: ['color-contrast'] })
  })
})
