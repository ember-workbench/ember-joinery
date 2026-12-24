import type { TOC } from '@ember/component/template-only'
import { on } from '@ember/modifier'
import { ArrowLeft } from 'lucide'
import { Breadcrumb, Button, Icon, Page } from '@ember-joinery/ember'
import ArticleList from './article-list.gts'
import type { Category } from './data.ts'

/** One category: a page with a back button, a breadcrumb and the list of its articles. */
const CategoryPage: TOC<{
  Args: {
    category: Category
    /** Goes back to the home screen. */
    onHome: (event: Event) => void
  }
}> = <template>
  <Page class="mx-auto w-full max-w-3xl" as |page|>
    <page.Header>
      <page.Nav>
        <Button
          @name="back"
          @variant="ghost"
          @size="icon"
          class="max-md:size-11"
          aria-label="Back to the help center"
          {{on "click" @onHome}}
        >
          <Icon @icon={{ArrowLeft}} class="jn-rtl-flip" />
        </Button>
      </page.Nav>
      <page.Title>{{@category.name}}</page.Title>
      <page.Description>{{@category.description}}</page.Description>
      <page.HeaderFooter>
        <Breadcrumb as |b|>
          <b.List>
            <b.Item>
              <b.Link href="#" {{on "click" @onHome}}>Help center</b.Link>
            </b.Item>
            <b.Separator />
            <b.Item>
              <b.Page>{{@category.name}}</b.Page>
            </b.Item>
          </b.List>
        </Breadcrumb>
      </page.HeaderFooter>
    </page.Header>
    <page.Body>
      <ArticleList @articles={{@category.articles}} />
    </page.Body>
  </Page>
</template>

export default CategoryPage
