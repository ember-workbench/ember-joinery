import { BookOpen, CalendarDays, ShoppingBasket, Sun, Tag } from 'lucide'
import type { IconNode } from '@ember-joinery/ember'

/** A screen that the navigation shows: a top-level section or a collection. */
export interface Screen {
  id: string
  title: string
  description: string
  icon: IconNode
  /** The text of the empty state, for a screen that has no recipes. */
  empty?: string
}

export interface Recipe {
  name: string
  /** The id of its collection. */
  collection: string
  minutes: number
  serves: number
  /** Whether the Today screen shows it. */
  today?: boolean
  ingredients: string[]
  steps: string[]
}

export const PRODUCT = 'Larder'

/** The top-level sections: the items of the tab bar, and the first group of the sidebar. */
export const SECTIONS: Screen[] = [
  { id: 'today', title: 'Today', description: 'Four ideas for this evening.', icon: Sun },
  { id: 'recipes', title: 'Recipes', description: 'Each recipe that you saved.', icon: BookOpen },
  {
    id: 'plans',
    title: 'Plans',
    description: 'The meals of this week.',
    icon: CalendarDays,
    empty: 'You have no plan for this week.',
  },
  {
    id: 'shopping',
    title: 'Shopping',
    description: 'What you must buy.',
    icon: ShoppingBasket,
    empty: 'Your shopping list is empty.',
  },
]

/** The collections: only the sidebar has room for them. */
export const COLLECTIONS: Screen[] = [
  { id: 'weeknight', title: 'Weeknight', description: 'On the table in 30 minutes.', icon: Tag },
  { id: 'soups', title: 'Soups', description: 'One pot and a spoon.', icon: Tag },
  { id: 'baking', title: 'Baking', description: 'Bread, cakes and biscuits.', icon: Tag },
  { id: 'preserves', title: 'Preserves', description: 'Jars for the winter.', icon: Tag },
  {
    id: 'guests',
    title: 'For guests',
    description: 'Recipes for a full table.',
    icon: Tag,
    empty: 'This collection has no recipes.',
  },
]

const recipe = (
  name: string,
  collection: string,
  minutes: number,
  serves: number,
  ingredients: string,
  today = false,
): Recipe => ({
  name,
  collection,
  minutes,
  serves,
  today,
  ingredients: ingredients.split(', '),
  steps: [
    `Prepare the ingredients: ${ingredients.toLowerCase()}.`,
    `Cook for ${Math.round(minutes * 0.6)} minutes. Stir when necessary.`,
    `Season, and serve ${serves} portions while it is hot.`,
  ],
})

export const RECIPES: Recipe[] = [
  recipe(
    'Lemon and herb chicken',
    'weeknight',
    30,
    4,
    'Chicken thighs, Lemon, Thyme, Garlic',
    true,
  ),
  recipe(
    'Tomato and basil pasta',
    'weeknight',
    20,
    2,
    'Spaghetti, Tomatoes, Basil, Olive oil',
    true,
  ),
  recipe('Fried rice with egg', 'weeknight', 15, 2, 'Rice, Eggs, Spring onions, Soy sauce'),
  recipe('Chickpea curry', 'weeknight', 25, 4, 'Chickpeas, Coconut milk, Onion, Curry paste'),
  recipe('Pan-fried trout', 'weeknight', 20, 2, 'Trout, Butter, Capers, Parsley'),
  recipe('Leek and potato soup', 'soups', 40, 4, 'Leeks, Potatoes, Stock, Cream', true),
  recipe('Red lentil soup', 'soups', 35, 4, 'Red lentils, Carrots, Cumin, Lemon'),
  recipe('Chicken noodle soup', 'soups', 50, 6, 'Chicken, Noodles, Celery, Carrots'),
  recipe('Roast pumpkin soup', 'soups', 55, 4, 'Pumpkin, Onion, Stock, Nutmeg'),
  recipe('Seeded soda bread', 'baking', 50, 8, 'Flour, Buttermilk, Seeds, Baking soda', true),
  recipe('Oat biscuits', 'baking', 25, 12, 'Oats, Butter, Sugar, Flour'),
  recipe('Apple cake', 'baking', 70, 8, 'Apples, Flour, Eggs, Cinnamon'),
  recipe('Cheese scones', 'baking', 30, 6, 'Flour, Cheddar, Butter, Milk'),
  recipe('Plum jam', 'preserves', 60, 10, 'Plums, Sugar, Lemon juice, Vanilla'),
  recipe('Pickled red onions', 'preserves', 15, 8, 'Red onions, Vinegar, Sugar, Salt'),
  recipe('Tomato chutney', 'preserves', 90, 12, 'Tomatoes, Onion, Vinegar, Ginger'),
]

const isSection = (screen: Screen): boolean => SECTIONS.includes(screen)

/** The id of the tab that is current for a screen: a collection is a part of the recipes. */
export function tabOf(screen: Screen): string {
  return isSection(screen) ? screen.id : 'recipes'
}

/** The recipes that a screen lists. */
export function recipesIn(screen: Screen): Recipe[] {
  if (screen.id === 'today') return RECIPES.filter(candidate => candidate.today)
  if (screen.id === 'recipes') return RECIPES
  return RECIPES.filter(candidate => candidate.collection === screen.id)
}
