import { module, test } from 'qunit'
import { setupRenderingTest } from 'docs-app/tests/helpers'
import { render } from '@ember/test-helpers'
import { a11yAudit } from 'ember-a11y-testing/test-support'
import { ItemGroupHarness, the } from '@ember-joinery/test-support'
import ItemImage from 'docs-app/examples/item-image'
import { SongItem } from 'docs-app/tests/helpers/harnesses/examples/item-image'

module('Example | item-image', function (hooks) {
  setupRenderingTest(hooks)

  test('songs, each a link with its cover, artist and length', async function () {
    await render(<template><ItemImage /></template>)
    const group = new ItemGroupHarness()
    const songs = group.findAll(SongItem)
    await the(songs.map(song => song.title)).should.eql([
      'Midnight City Lights - Electric Nights',
      'Coffee Shop Conversations - Urban Stories',
      'Digital Rain - Binary Beats',
    ])
    await songs[0]!.read('descriptions').should.eql(['Neon Dreams', '3:45'])
    for (const song of songs) {
      await song.read('isLink').should.be.true()
      // each in a list item
      await song.attributeOf('listItem', 'role').should.equal('listitem')
      await song.read('mediaVariant').should.equal('image')
      // the image media is size-10
      await song.styleOf('media', 'width').should.equal('40px')
      await song.attributeOf('cover', 'alt').should.equal(song.title.split(' - ')[0]!)
    }
    // gap-4
    await group.styleOf('element', 'row-gap').should.equal('16px')
    await a11yAudit()
  })
})
