import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { ButtonHarness, FieldHarness, SpinnerHarness, the } from '@ember-joinery/test-support'
import InputGroupRtl from 'docs-app/examples/input-group-rtl'
import { InputGroup } from 'docs-app/tests/helpers/harnesses/examples/input-group-rtl'

module('Example | input-group-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, each group runs right to left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><InputGroupRtl /></DirectionProvider>
      </template>,
    )
    const [search, searching, saving, comment] = InputGroup.findAll()

    // its placeholder names it
    await search!.read('label').should.equal('بحث...')
    // an addon at each side
    await search!.read('aligns').should.eql(['inline-start', 'inline-end'])
    await search!.read('addonText', 'inline-end').should.equal('١٢ نتيجة')
    const start = await search!.boxOf(search!.addon('inline-start'))
    const end = await search!.boxOf(search!.addon('inline-end'))
    const input = await search!.boxOf('control')
    // the search icon is on the right
    await the(start.left >= input.right).should.be.true()
    // the results are on the left
    await the(end.right <= input.left).should.be.true()
    // max-w-xs
    await search!.styleOf('element', 'max-width').should.equal('320px')

    await searching!.read('placeholder').should.equal('جاري البحث...')
    // a spinner while it searches
    await searching!.find(SpinnerHarness).read('exists').should.be.true()
    await saving!.read('texts').should.eql(['جاري الحفظ...'])
    // and one while it saves
    await saving!.find(SpinnerHarness).read('exists').should.be.true()

    const field = new FieldHarness()
    // the FieldLabel names the textarea
    await comment!.read('label').should.equal('منطقة النص')
    await field.read('description').should.equal('تذييل موضع أسفل منطقة النص.')
    await comment!.read('texts').should.eql(['٠/٢٨٠'])
    const post = comment!.find(ButtonHarness)
    await post.read('label').should.equal('نشر')
    const postBox = await post.boxOf()
    const count = await comment!.boxOf('counter')
    // the counter at the right, Post at the left
    await the(postBox.right < count.left).should.be.true()
    // Upstream's ml-auto is a physical margin, so right to left it takes the room on Post's
    // left, and Post stays beside the counter, as on ui.shadcn.com.
    await a11yAudit()
  })
})
