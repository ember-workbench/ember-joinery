import { module, test } from 'qunit'
import { setupRenderingTest } from 'test-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { the } from '@ember-joinery/test-support'
import { FixtureHarness } from 'test-app/tests/helpers/fixture'

const THICKNESSES = ['ultrathin', 'thin', 'regular', 'thick']
const SURFACES = ['bar', 'sidebar', 'sheet', 'popover', 'hud']
const MATERIALS = [...THICKNESSES, ...SURFACES]
const BACKDROPS = ['#000', '#fff']
const SCHEMES = ['light', 'dark']

/** The test's element with this `data-case`. */
const surface = (name: string) => FixtureHarness.byCase(name)

/** A computed style of the test's element with this `data-case`, by its CSS name. */
const style = (name: string, property: string, pseudo?: string) =>
  surface(name).styleOf('element', property, pseudo)

/** One pixel of `colors` painted over each other in turn, as the browser composites them. */
function composite(...colors: string[]): [number, number, number] {
  const canvas = document.createElement('canvas')
  canvas.width = canvas.height = 1
  const context = canvas.getContext('2d', { willReadFrequently: true })!
  for (const color of colors) {
    context.fillStyle = color
    context.fillRect(0, 0, 1, 1)
  }
  const [r, g, b] = context.getImageData(0, 0, 1, 1).data
  return [r!, g!, b!]
}

/** WCAG's relative luminance of an sRGB colour. */
function luminance([r, g, b]: [number, number, number]): number {
  const linear = (channel: number) => {
    const value = channel / 255
    return value <= 0.03928 ? value / 12.92 : ((value + 0.055) / 1.055) ** 2.4
  }
  return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
}

/** WCAG's contrast ratio of two colours. */
function contrast(a: [number, number, number], b: [number, number, number]): number {
  const [light, dark] = [luminance(a), luminance(b)].sort((x, y) => y - x) as [number, number]
  return (light + 0.05) / (dark + 0.05)
}

module('Integration | materials', function (hooks) {
  setupRenderingTest(hooks)

  test('a material is opaque until the app asks for glass', async function () {
    await render(
      <template>
        <div class="jn-material" data-case="plain">Plain</div>
        <div data-jn-material="glass">
          <div class="jn-material" data-case="glass">Glass</div>
          <div class="jn-material" data-jn-material="opaque" data-case="kept">Kept opaque</div>
        </div>
        <div class="jn-material" data-jn-material="glass" data-case="own">Its own</div>
      </template>,
    )
    const before = (name: string, property: string) => style(name, property, '::before')
    const fill = (name: string) => style(name, 'background-color')
    const clear = 'rgba(0, 0, 0, 0)'

    // opaque: the element has the fill
    await fill('plain').should.not.equal(clear)
    // and no blur layer
    await before('plain', 'content').should.equal('none')

    // glass: the element is clear
    await fill('glass').should.equal(clear)
    // and its ::before is the material
    await before('glass', 'content').should.equal('""')
    // which blurs the backdrop
    await before('glass', 'backdrop-filter').should.include('blur(30px)')
    // and saturates it
    await before('glass', 'backdrop-filter').should.include('saturate(1.8)')
    // and takes no clicks
    await before('glass', 'pointer-events').should.equal('none')
    // the element has no backdrop-filter of its own, so it contains no fixed descendants
    await style('glass', 'backdrop-filter').should.equal('none')

    // data-jn-material="opaque" keeps one opaque
    await fill('kept').should.not.equal(clear)
    await before('kept', 'content').should.equal('none')

    // data-jn-material="glass" on the element is enough
    await fill('own').should.equal(clear)
    await before('own', 'content').should.equal('""')
    await a11yAudit()
  })

  test('each thickness is its own blur, and a surface picks one and a colour', async function () {
    await render(
      <template>
        <div data-jn-material="glass">
          {{#each MATERIALS as |material|}}
            <div class="jn-material" data-material={{material}} data-case={{material}}>
              {{material}}
            </div>
          {{/each}}
        </div>
      </template>,
    )
    const blur = (name: string) =>
      parseFloat(
        /blur\(([\d.]+)px\)/.exec(
          getComputedStyle(surface(name).element, '::before').backdropFilter,
        )![1]!,
      )
    // thicker blurs more
    await the(THICKNESSES.map(blur)).should.eql([12, 20, 30, 40])
    // a sidebar blurs as a thick material
    await the(blur('sidebar')).should.equal(40)
    // a popover as a thin one
    await the(blur('popover')).should.equal(20)
    const token = (name: string) =>
      getComputedStyle(surface(name).element).getPropertyValue('--jn-material-color').trim()
    const theme = (name: string) =>
      getComputedStyle(document.documentElement).getPropertyValue(name).trim()
    // a sidebar's colour is the sidebar's
    await the(token('sidebar')).should.equal(theme('--sidebar'))
    // a sheet's is the popover's
    await the(token('sheet')).should.equal(theme('--popover'))
    // a thickness's is the page's
    await the(token('regular')).should.equal(theme('--background'))
  })

  test('the app can turn glass off for a user who needs less transparency', async function () {
    await render(
      <template>
        <div data-jn-material="glass" data-jn-transparency="reduced">
          <div class="jn-material" data-case="reduced">Reduced</div>
        </div>
      </template>,
    )
    // the element has the fill again
    await style('reduced', 'background-color').should.not.equal('rgba(0, 0, 0, 0)')
    await style('reduced', 'content', '::before').should.equal('none')
  })

  test('native: a behind-window material draws nothing, so the window shows through', async function () {
    await render(
      <template>
        <div data-jn-material="native">
          <div class="jn-material" data-material-blending="behind-window" data-case="window">
            Sidebar
          </div>
          <div class="jn-material" data-case="within">Toolbar</div>
        </div>
      </template>,
    )
    const before = (name: string, property: string) => style(name, property, '::before')
    await before('window', 'background-color').should.equal('rgba(0, 0, 0, 0)')
    await before('window', 'backdrop-filter').should.equal('none')
    // the rest stays glass
    await before('within', 'backdrop-filter').should.include('blur')
  })

  test('a scroll edge is a line or a fade', async function () {
    await render(
      <template>
        <div class="jn-material" data-scroll-edge="hard" data-case="hard">Bar</div>
        <div class="jn-material" data-scroll-edge="soft" data-case="soft">Bar</div>
      </template>,
    )
    await style('hard', 'border-bottom-width').should.equal('1px')
    const fade = (property: string) => style('soft', property, '::after')
    await fade('content').should.equal('""')
    await fade('background-image').should.include('linear-gradient')
    await fade('height').should.equal('24px')
  })

  test('a hard scroll edge is a line without the material too', async function () {
    await render(
      <template>
        <div data-scroll-edge="hard" data-case="plain">Bar</div>
        <div data-scroll-edge="hard" data-scroll-edge-side="top" data-case="top">Bar</div>
        <div data-scroll-edge="soft" data-case="soft">Bar</div>
      </template>,
    )
    await style('plain', 'border-bottom-width').should.equal('1px')
    await style('plain', 'border-top-width').should.equal('0px')
    // the line is on top
    await style('top', 'border-top-width').should.equal('1px')
    await style('top', 'border-bottom-width').should.equal('0px')
    // the fade has the colour of the material, so it needs one
    await style('soft', 'content', '::after').should.equal('none')
  })

  test('no material lets the text over it fall under 4.5:1, whatever is behind it', async function () {
    await render(
      <template>
        {{#each SCHEMES as |scheme|}}
          <div class={{scheme}} data-jn-material="glass">
            {{#each MATERIALS as |material|}}
              <div
                class="jn-material"
                data-material={{material}}
                data-case="{{scheme}}-{{material}}"
                style={{textColor material}}
              >{{material}}</div>
            {{/each}}
          </div>
        {{/each}}
      </template>,
    )
    for (const scheme of SCHEMES) {
      for (const material of MATERIALS) {
        const element = surface(`${scheme}-${material}`).element
        const fill = getComputedStyle(element, '::before').backgroundColor
        const text = composite(getComputedStyle(element).color)
        for (const backdrop of BACKDROPS) {
          const ratio = contrast(text, composite(backdrop, fill))
          // each scheme and material over each backdrop: 4.5:1 or more
          await the(ratio).should.not.be.below(4.5)
        }
      }
    }
  })
})

/** The text a surface holds: the theme's, set here since the scheme is on a wrapper. */
function textColor(material: string): string {
  if (material === 'hud') return ''
  return `color: var(${material === 'sidebar' ? '--sidebar-foreground' : '--foreground'})`
}
