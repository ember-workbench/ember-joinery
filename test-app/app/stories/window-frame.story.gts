import { Button, ShellToolbarItems, StatusBar, TitleBar, WindowFrame } from '@ember-joinery/ember'
import { createStoryProps } from '@jig-ts/ember'

const props = createStoryProps({
  toolbar: {
    type: 'select',
    label: 'Toolbar (the Duo rail)',
    defaultValue: 'auto',
    options: ['auto', 'on', 'off'],
  },
  variant: {
    type: 'select',
    label: 'Variant',
    defaultValue: 'window',
    options: ['window', 'settings', 'panel', 'hud'],
  },
  fill: { type: 'boolean', label: 'Fill', defaultValue: false },
  fullHeightSidebar: { type: 'boolean', label: 'Full-height sidebar', defaultValue: false },
  inactive: { type: 'boolean', label: 'Inactive', defaultValue: false },
})

export const story = { name: 'Joinery/WindowFrame', props }

export const template = <template>
  <div style="height: 24rem; padding: 2rem">
    <WindowFrame
      @toolbar={{story.props.toolbar}}
      @variant={{story.props.variant}}
      @fill={{story.props.fill}}
      @fullHeightSidebar={{story.props.fullHeightSidebar}}
      @inactive={{story.props.inactive}}
      @titleId="window-frame-story-title"
      as |frame|
    >
      <frame.TitleBar>
        <TitleBar as |bar|>
          <bar.TrafficLights />
          <bar.Title id="window-frame-story-title">Mail</bar.Title>
        </TitleBar>
      </frame.TitleBar>
      <frame.Sidebar>
        <div style="display: flex; flex-direction: column; width: 10rem; padding: 0.5rem">
          <Button @variant="ghost" @size="sm">Inbox</Button>
          <Button @variant="ghost" @size="sm">Sent</Button>
        </div>
      </frame.Sidebar>
      <frame.Body><div style="padding: 1rem">Content</div><ShellToolbarItems><Button
          >Compose</Button></ShellToolbarItems></frame.Body>
      <frame.StatusBar>
        <StatusBar as |bar|><bar.Item>3 messages</bar.Item></StatusBar>
      </frame.StatusBar>
    </WindowFrame>
  </div>
</template>
