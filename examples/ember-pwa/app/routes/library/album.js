import Route from '@ember/routing/route'
import { ALBUMS } from '../../albums'

export default class LibraryAlbumRoute extends Route {
  model({ album_id }) {
    return ALBUMS.find(album => album.id === album_id)
  }
}
