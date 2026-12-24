/** A place on a trail: the third level of the stack. */
export interface Waypoint {
  name: string
  /** How far it is from the start. */
  distance: string
  note: string
}

/** A trail: the second level of the stack. */
export interface Trail {
  name: string
  region: string
  length: string
  climb: string
  time: string
  grade: 'Easy' | 'Moderate' | 'Hard'
  summary: string
  waypoints: Waypoint[]
}

const stop = (name: string, distance: string, note: string): Waypoint => ({ name, distance, note })

export const TRAILS: Trail[] = [
  {
    name: 'Cedar Hollow Loop',
    region: 'North Fork',
    length: '6.4 km',
    climb: '210 m',
    time: '2 h 10 min',
    grade: 'Easy',
    summary: 'A shaded loop along the creek, with a short climb to the old mill.',
    waypoints: [
      stop('Trailhead Car Park', '0 km', 'Toilets and a water tap. The gate closes at 20:00.'),
      stop('Mill Bridge', '1.8 km', 'A timber bridge below the old mill. Slippery after rain.'),
      stop('Fern Steps', '3.1 km', 'Sixty stone steps. The steepest part of the loop.'),
      stop('Heron Pool', '4.9 km', 'A quiet pool with a bench. Good for a break.'),
    ],
  },
  {
    name: 'Granite Saddle',
    region: 'High Range',
    length: '14.2 km',
    climb: '980 m',
    time: '6 h 30 min',
    grade: 'Hard',
    summary: 'A long climb above the tree line to the saddle between two peaks.',
    waypoints: [
      stop('Lower Hut', '3.5 km', 'Eight bunks and a stove. Book in summer.'),
      stop('Tarn Junction', '6.8 km', 'The last water before the saddle.'),
      stop('The Saddle', '9.1 km', 'Strong wind is usual. Turn back in low cloud.'),
    ],
  },
  {
    name: 'Saltmarsh Boardwalk',
    region: 'Estuary',
    length: '3.2 km',
    climb: '5 m',
    time: '50 min',
    grade: 'Easy',
    summary: 'A flat boardwalk through the reeds. Good for wheels and for birds.',
    waypoints: [
      stop('Bird Hide', '1.1 km', 'Bring binoculars. Quiet, please.'),
      stop('Tide Marker', '2.4 km', 'The boardwalk floods at a spring tide.'),
    ],
  },
  {
    name: 'Quarry Rim',
    region: 'North Fork',
    length: '8.9 km',
    climb: '430 m',
    time: '3 h 20 min',
    grade: 'Moderate',
    summary: 'A circuit of the old quarry, with long views to the coast.',
    waypoints: [
      stop('Winch House', '2.2 km', 'The ruin of the winch. Do not climb on the walls.'),
      stop('East Lookout', '5.0 km', 'A fenced platform at the rim.'),
    ],
  },
  {
    name: 'Larch Valley',
    region: 'High Range',
    length: '11.5 km',
    climb: '640 m',
    time: '4 h 45 min',
    grade: 'Moderate',
    summary: 'A steady climb through larch forest to a hanging valley.',
    waypoints: [
      stop('Footbridge', '2.9 km', 'Cross here. The ford upstream is not safe.'),
      stop('Valley Mouth', '7.3 km', 'The forest ends and the valley opens.'),
    ],
  },
  {
    name: 'Lighthouse Point',
    region: 'Coast',
    length: '5.6 km',
    climb: '160 m',
    time: '1 h 50 min',
    grade: 'Easy',
    summary: 'A cliff path to the lighthouse and back along the beach.',
    waypoints: [
      stop('Seal Rocks', '1.9 km', 'Seals rest here at low tide.'),
      stop('Lighthouse', '2.8 km', 'Open on weekends from 10:00 to 16:00.'),
    ],
  },
  {
    name: 'Three Tarns',
    region: 'High Range',
    length: '17.8 km',
    climb: '1,120 m',
    time: '8 h',
    grade: 'Hard',
    summary: 'A full day past three mountain lakes. Start early.',
    waypoints: [
      stop('First Tarn', '5.2 km', 'A good place to fill bottles.'),
      stop('Scree Gully', '8.7 km', 'Loose rock. Keep a distance between walkers.'),
      stop('Third Tarn', '11.4 km', 'The highest point of the day.'),
    ],
  },
  {
    name: 'Orchard Lane',
    region: 'Lowlands',
    length: '4.1 km',
    climb: '40 m',
    time: '1 h',
    grade: 'Easy',
    summary: 'A country lane between apple orchards. Best in spring.',
    waypoints: [stop('Cider Barn', '2.0 km', 'A farm shop with a cafe.')],
  },
  {
    name: 'Kestrel Ridge',
    region: 'North Fork',
    length: '9.7 km',
    climb: '520 m',
    time: '3 h 50 min',
    grade: 'Moderate',
    summary: 'An open ridge with a narrow section near the top.',
    waypoints: [
      stop('Stone Shelter', '3.3 km', 'A wind shelter with room for six.'),
      stop('The Narrows', '5.9 km', 'Use the chain. Not for a wet day.'),
    ],
  },
  {
    name: 'Dune Circuit',
    region: 'Coast',
    length: '7.3 km',
    climb: '90 m',
    time: '2 h 30 min',
    grade: 'Easy',
    summary: 'Soft sand, sea grass and a long empty beach.',
    waypoints: [stop('Blowout', '3.6 km', 'A bowl in the dunes. Stay on the marked line.')],
  },
  {
    name: 'Blackwater Gorge',
    region: 'Lowlands',
    length: '12.6 km',
    climb: '710 m',
    time: '5 h 15 min',
    grade: 'Hard',
    summary: 'Ladders and cables along a deep river gorge.',
    waypoints: [
      stop('Iron Ladder', '4.4 km', 'Twelve metres. One person at a time.'),
      stop('Swing Bridge', '6.1 km', 'A limit of two persons.'),
    ],
  },
  {
    name: 'Beacon Hill',
    region: 'Lowlands',
    length: '2.8 km',
    climb: '120 m',
    time: '45 min',
    grade: 'Easy',
    summary: 'A short climb to a view of the whole valley.',
    waypoints: [stop('Summit Cairn', '1.4 km', 'A table shows the names of the peaks.')],
  },
]
