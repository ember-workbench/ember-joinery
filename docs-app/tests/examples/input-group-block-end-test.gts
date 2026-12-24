import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import {
  ButtonHarness,
  FieldGroupHarness,
  InputGroupHarness,
  the,
} from '@ember-joinery/test-support'
import InputGroupBlockEnd from 'docs-app/examples/input-group-block-end'

module('Example | input-group-block-end', function (hooks) {
  setupRenderingTest(hooks)

  test('a footer below an amount, and a counter and Post button below a comment', async function () {
    await render(<template><InputGroupBlockEnd /></template>)
    const [amountField, commentField] = new FieldGroupHarness().fields
    const amount = amountField!.find(InputGroupHarness)
    const comment = commentField!.find(InputGroupHarness)

    await amount.read('label').should.equal('Input')
    await amountField!.read('description').should.equal('Footer positioned below the input.')
    await amount.read('placeholder').should.equal('Enter amount')
    await amount.read('aligns').should.eql(['block-end'])
    await amount.read('texts').should.eql(['USD'])
    // the footer is below the input
    await the(
      (await amount.boxOf('control')).bottom <= (await amount.boxOf(amount.addon('block-end'))).top,
    ).should.be.true()
    // h-auto
    await the(amount.element.offsetHeight > amount.control.offsetHeight).should.be.true()

    await comment.tagNameOf('control').should.equal('textarea')
    await comment.read('label').should.equal('Textarea')
    await commentField!.read('description').should.equal('Footer positioned below the textarea.')
    await comment.read('texts').should.eql(['0/280'])
    const post = comment.find(ButtonHarness)
    await post.read('label').should.equal('Post')
    await post.read('variant').should.equal('default')
    await post.read('size').should.equal('sm')
    const footer = await comment.boxOf(comment.addon('block-end'))
    const button = await post.boxOf()
    // ml-auto: Post goes to the end
    await the(footer.right - button.right < 16).should.be.true()
    // below the textarea
    await the((await comment.boxOf('control')).bottom <= footer.top).should.be.true()

    await comment.fillIn('Looks good')
    await comment.read('value').should.equal('Looks good')
    await a11yAudit()
  })
})
