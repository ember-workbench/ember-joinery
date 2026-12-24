import EmberRouter from '@embroider/router'
import config from 'ember-pwa/config/environment'

export default class Router extends EmberRouter {
  location = config.locationType
  rootURL = config.rootURL
}

// Each tab is a route. The Library tab is a stack: its detail route is below its list route.
Router.map(function () {
  this.route('inbox', { path: '/' })
  this.route('library', function () {
    this.route('album', { path: '/:album_id' })
  })
  this.route('settings')
})
