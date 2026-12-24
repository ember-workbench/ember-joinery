import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { DirectionProvider } from '@ember-joinery/primitives/direction'
import { DialogHarness, InputHarness, the } from '@ember-joinery/test-support'
import DialogRtl from 'docs-app/examples/dialog-rtl'

module('Example | dialog-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('in Arabic, the profile form right to left, its close button at the top left', async function () {
    // The guide shows it with dir="rtl" on the preview; a provider does the same here.
    await render(
      <template>
        <DirectionProvider @dir="rtl"><DialogRtl /></DirectionProvider>
      </template>,
    )
    const dialog = new DialogHarness()
    await dialog.textOf('trigger').should.equal('فتح الحوار')
    await dialog.open()
    await dialog.read('label').should.equal('تعديل الملف الشخصي')
    const [name, username] = dialog.findAll(InputHarness)
    await name!.read('label').should.equal('الاسم')
    await username!.read('label').should.equal('اسم المستخدم')
    const content = await dialog.boxOf('content')
    const close = await dialog.boxOf('closeButton')
    // the close button at the left
    await the(close.left - content.left < content.right - close.right).should.be.true()
    await a11yAudit()
  })
})
