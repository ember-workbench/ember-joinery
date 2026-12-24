import { module, test } from 'qunit'
import { the } from '@ember-joinery/test-support'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { FileUploadHarness } from '@ember-joinery/file-upload/test-support'
import FileUploadRtl from 'docs-app/examples/file-upload-rtl'

module('Example | file-upload-rtl', function (hooks) {
  setupRenderingTest(hooks)

  test('right to left, in Arabic', async function () {
    await render(
      <template>
        <div dir="rtl"><FileUploadRtl /></div>
      </template>,
    )
    const documents = new FileUploadHarness('documents')

    await documents
      .read('text')
      .should.equal('اختر الملفات أو اسحبها وأفلتها هنا صور أو ملفات PDF، حتى 5 ميغابايت')
    const report = documents.file('التقرير-السنوي.pdf')
    await report.removeButton.read('label').should.equal('إزالة التقرير-السنوي.pdf')
    // the media on the right, the remove button on the left
    await the(
      (await report.boxOf('media')).left > (await report.removeButton.boxOf()).left,
    ).should.be.true()

    await documents.drop(new File(['…'], 'ملاحظات.txt', { type: 'text/plain' }))
    await documents.read('rejected').should.equal('نوع غير مقبول: ملاحظات.txt')

    await documents.select(new File(['…'], 'مسح-ضوئي', { type: 'image/jpeg' }))
    // a file with no extension is a ملف, not FILE
    await the(documents.file('مسح-ضوئي').details.split(' · ')[0]).should.equal('ملف')
    await a11yAudit()
  })
})
