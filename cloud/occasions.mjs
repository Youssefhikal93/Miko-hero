// What really happens in a place or on a day a parent names, so a story grows
// out of it instead of only hanging lanterns behind it. Plain, widely shared
// family customs: no rulings, no scripture.

const ramadan = /ramad[ha]*n|ramaz[aā]n|رمضان|ramadaan/iu;
const eid = /\b(?:eid|aïd|id al|ciid(?:da)?)\b|عيد (?:الفطر|الأضحى)|(?:^|\s)العيد(?:\s|$)/iu;
const birthday = /ميلاد|birthday/iu;
const egypt = /\b(egypt|egyptian|egypten|cairo|masar|qaahira)\b|مصر|القاهرة/iu;

/** The look of a place and season named in [theme], for prose and pictures; "" for none. */
export function setting(theme) {
  if (egypt.test(theme) && ramadan.test(theme)) return "Ramadan evening in Egypt. Show real Egyptian neighborhood details in every outdoor view: colored glass fanous lanterns, khayamiya fabric, strings of paper bunting between lived-in apartment balconies, local bread and qatayef stalls. No generic Gulf skyline or tourist pyramids unless requested.";
  if (egypt.test(theme)) return "Egypt. Match the requested locality and era with Egyptian architecture, streets, clothing and local details, without defaulting to pyramids.";
  return "";
}

// Left alone the writer tells the same story of a hungry child every time, so
// one wish that belongs to the day is put forward, a new one for each book.
const ramadanWishes = [
  "to light the big lantern, which is lit only when the adhan sounds",
  "to give a surprise HERO made by hand to somebody who comes for iftar",
  "to finish HERO's own first little fast, together with the grown-ups",
  "to walk through the street with the other children and their lanterns after iftar",
  "to be woken for suhoor with the grown-ups for the first time",
  "to be the first to see the thin new moon, on the evening before the fasting starts, when nobody fasts yet",
  "to carry the covered plate to the neighbour all alone",
  "to taste the special Ramadan sweet that is baking for after iftar"
];
const eidWishes = [
  "to put on the new Eid clothes that hang ready",
  "to be the first to say Eid Mubarak to somebody dear",
  "to give away a small parcel HERO packed",
  "to go to the Eid prayer with the whole family for the first time",
  "to have a turn on the swings or games at the Eid gathering",
  "to open the box of Eid biscuits everybody baked together"
];

/** What the writer may build a plot from when [theme] names an occasion; "" for none. [random] picks the wish. */
export function occasion(theme, random = Math.random) {
  const wish = wishes => ` For this book HERO's wish could be: ${wishes[Math.floor(random() * wishes.length)]}. Take it unless the theme field asks for something else.`;
  if (ramadan.test(theme)) return `About Ramadan, to build the plot from. The grown-ups fast from dawn until the sun sets. Small children do not have to; many proudly try a short fast of their own, or help. The last hour before sunset is the longest: the kitchen smells good, the table is laid, dates and water stand ready, everybody listens for the call to prayer (the maghrib adhan). Then the family says bismillah, breaks the fast with a date and water, and eats iftar together. Families cook a little extra and carry a plate to a neighbour. In the evening there are lanterns, prayer and visits; before dawn there is suhoor. The new moon starts the month and Eid ends it. Use only what the story needs, as something people do, and keep the times right: no eating iftar before sunset, no adults eating by day.${wish(ramadanWishes)}`;
  if (eid.test(theme) && !birthday.test(theme)) return `About Eid, to build the plot from. It begins in the morning: washing, best clothes, the Eid prayer together, "Eid Mubarak" and hugs. Families visit grandparents and neighbours, share sweets and food, give children small gifts or coins, and remember those who have less. The evening before is full of getting ready. Use only what the story needs, as something people do.${wish(eidWishes)}`;
  return "";
}

/** How a story with Islamic values shows them; the last lines are the limits. */
export const islamicValues = "Show Islamic values through what a Muslim family does and says in everyday life: a greeting of salam, bismillah before eating or starting, alhamdulillah for something good, in shaa Allah about tomorrow, a short dua in the child's own simple words, caring for parents, neighbours and those who have less. Let one or two of these belong to the plot, warm and natural, never a list. No fabricated scripture, religious rulings, depictions of Allah or prophets. Use modest clothing.";
