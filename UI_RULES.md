# UI rules for the Véda family

## Centrepiece choice (Lifestyle, and any app with a switchable centrepiece)

- The app always opens on the centrepiece the person last chose in Profile.
  Until they choose one there, it opens on the default (the heart in Lifestyle).
- Switching the centrepiece on the Today card changes the view for that session
  only. It does not change the saved choice.
- Only a choice made in Profile is saved, and it becomes the new default.

## Message rings and carousels

- See NOTICES.md: the message carousel's place and size, and the gradient on
  every accessory ring.

## Petal charts

- Any petal chart, filled or empty, is drawn as an "X" when the number of petals
  is even, never a cross. The first petal starts half a step round.
- The rule lives in one place: `petalOffsetDegrees` in
  `lib/src/metric_ghost.dart`. Use it, don't write a new one.

## Trend lines

- Skin Score trend lines follow Véda's: smooth, curved lines between the points,
  never sharp straight segments or jagged joins.
- Every accessory app's trend chart draws its line the same way as Véda's
  Trends chart. Véda's chart is the reference.
- The curve passes exactly through every reading (a monotone cubic: no corners,
  no overshoot), so a dot always sits on the line. Véda's trend_chart.dart has
  the same maths; change both together.
- Draw any chart line with `softLinePath(points)` from veda_ui (it is Véda's
  curve, in one place); never build a line with `lineTo`. For a line broken by
  missing days, draw one `softLinePath` per unbroken run. In a PDF, draw
  `softLineSegments` with `curveTo` (see Routine's skin_summary_pdf.dart).

## Véda is the basis

- Véda's standards are the basis of the UI. Where an accessory app differs from
  Véda in size, shape, edge, end cap or placement, Véda wins.
- The message ring is Véda's size (132), has Véda's thin edge rings, flat arc
  ends and straight glowing end line, and sits at the left edge with a 20 gap
  before the message box.

## The top of every page (Véda's exact measures)

Every screen of every Véda app starts the way Véda's does. New apps copy these
numbers; do not eyeball them.

- Header: title in the display font at 23, the app medallion at the right.
  Medallion 56 with 4 tap padding, its word under it at 11, letter spacing 2,
  muted, pulled up 6, with the small caret. `ScreenHeader` and `VedaLockup`
  draw this; use them, never a lookalike.
- Top padding of the page is 24, sides 20. The gap between the header and what
  follows is 14 (`PinnedHeaderList` already adds it).
- No date line under the header. Today pages go straight from the header to the
  message row.
- Message row, directly under the header: the ring (132) at the left edge, a 20
  gap, then the message box filling the rest, 112 high, with the 3px track 8
  below it when there is more than one message. Ring and box are centred on the
  same line. `NoticeCarousel` + `MiniRing` draw this.
- The ring has Véda's thin edge rings, flat arc ends and the straight glowing
  end line, in a gradient of the app's own colour.

## Rings: colours, tracks and captions

- Every accessory ring has its own colour and its own dark track, set once as
  `ringTrack` in the app's `VedaBrand`. The track is a deep shade from the app's
  own colour family (Lifestyle navy, Routine forest green, Cycle plum-rose, Sun
  ember brown), never Véda's gold-brown, which turns muddy beside any other
  colour. Do not pass a track colour at the call site; change the brand.
- The caption under the number says what the number is in full words ("days to
  period", "of 5", "wellness", "UV peak"). A long caption shrinks to fit inside
  the ring; it never touches the edge.
- The glass look is for Véda's main Skin Score ring only, and only in Véda.
  Nothing in the accessory apps uses it. It is soft on purpose: a gentle inner glow, a faint
  gold halo just outside the ring, and a gloss along the band. Keep the inner light low so it never outshines the number.

## Pages

- No date line under a page header, on any tab. A date belongs in a card that
  is about that day, never as a subtitle under the header.
- A line chart is always drawn smooth, with a dot on each reading and a ringed
  marker on the latest, exactly as Véda's Trends chart (the shared `TrendChart`).

## Popups (bottom sheets)

- A popup that changes something gets a closing button, pinned at the foot where a thumb
  finds it: **Save** when nothing is kept until it is pressed (an editor), **Done** when
  every tap is kept as it is made (a check-in, a checklist, ticking off doses). Done only
  closes the sheet; it never adds a step. Use the shared `GoldButton`, labelled exactly
  "Done" or "Save".
- A read-only popup (a tutorial, an explanation, a list to pick from) gets no button: it is
  read at a glance and closed by swiping down, tapping outside or the back gesture. Keep its
  drag handle visible. A long one that scrolls may carry a small close mark in its header,
  never a button.
- Dialogs keep their own action buttons (Cancel, Delete, OK).

## Life in the centrepiece

- A centrepiece that is a line (Lifestyle's Pulse) draws itself out like an ECG
  whenever it first appears, either as the app opens on it or when the user
  switches to it. Afterwards, every five to seven seconds, one small bright dash
  runs along the line from end to end. With reduced motion it is drawn at once
  and stays still.
- Surprises stay rare and brief (see Routine's forest friends).

## The background medallion

- Every page of every Véda app has the app's medallion faintly behind it: 5%
  opacity, anchored to the bottom of the page, moved 22 down so a sliver hides
  under the tab bar, and as wide as the screen, so the medallion's outer ring
  spans the full width. `BrandWatermark` draws it; do not place it any other way.
- An app whose header mark carries a night disc and fireflies round the medallion
  (Routine) would sit smaller in the same box. Such an app sets `watermarkScale`
  in its `VedaBrand`, so the mark is drawn larger from the same centre and its disc
  spans the full width. Routine's is 1.27, with the fireflies running past the
  edges.

## Calendars

- Every app in which the person enters something (a check-in, a log, a diary,
  a list of days) has a month calendar to look back over it and to fill in or
  change a past day. Use `MonthCalendar`: a day with something on it carries a
  dot, a day without is left blank, days to come cannot be tapped, and a tap
  opens that day's note. The concept apps get it on their Diary tab.
- On Today, the button that notes the day is part of the centrepiece (a ledge
  or plaque built into its foot), not a separate button under it.
- Tapping the month and year in a calendar's header opens a drop-down just
  below it: a year to choose from a list, and the twelve months to pick from.
  It is never a separate page or a row of arrows only. The arrows beside the
  title still step one month at a time.
- Use `MonthYearTitle` (and `kCalendarEarliestMonth` for the range). Do
  not write another.
- Every calendar in every app starts at January 2023 (`kCalendarEarliestMonth`)
  and always will. The start is fixed, never "a few years back from today", so
  nothing a person logged ever drops out of reach, and someone backfilling old
  days always has somewhere to go. It never goes forward past the current month,
  except a calendar that shows what is expected (the cycle calendars), which
  reaches ahead as far as its predictions do.
- Véda keeps its own copy of the drop-down (`lib/widgets/month_year_title.dart`),
  as it does of the rest of the shared code. A change to one is made to both.
- A day that was missed can always be filled in afterwards: a calendar is also
  the way back to it. A day with nothing on it is left blank, never marked as
  missed.

## Titles

- A title (a name that stands alone, such as a soundscape, a screen's choice or
  a card heading) is written in Title Case: every word starts with a capital,
  except the small words "a", "an", "and", "at", "in", "of", "on", "or", "the"
  and "to", which stay lowercase unless they begin the title.
  "Wind in the Pines", "Canal at Midnight", "Calories and Macros".
- Sentences, captions and button labels are not titles: they stay in sentence
  case ("Add a part", "Check off today's products").

## The Little Vedafolk (the forest friends)

The cast's name is "The Little Vedafolk"; "the Vedafolk" in everyday text. The code keeps the names `ForestFriend`, `kForestFriends` and so on.

- The forest friends are in the shared library: their drawings and
  peek-out (`forest_animals.dart`: `paintAnimalHead`, `ForestPeeker`), and their
  names, stories and round faces (`forest_friends.dart`: `kForestFriends`,
  `forestFriendFor`, `ForestHeadIcon`). Draw them with these, never a copy.
- They belong in Routine and Kitchen. They have no place in Véda (the flagship,
  work-of-art feel) or Cycle (private and serious). Lifestyle and Allergy may offer them,
  off by default and light (in Allergy, one rises now and then from behind the grass beside the tree). Sun only if it truly fits.
- They are company, not a judge: they never comment on numbers, a missed day or
  a streak.

## Stars

- A star drawn as a star (a lit star in a constellation, a featured star in a
  night sky) is the family's star: `paintFineStar` in the shared library
  (`fine_star.dart`), which is Véda Lifestyle's twinkling star from its
  centrepiece: a soft halo, a bright heart, four long fine rays and four short
  ones, each ray tapering to nothing. Draw it with this, never a plus sign, a
  bare dot or a copy of it.
- A small star (on a dial, beside an icon) uses a small `scale`, with `minRay`
  and `heartScale` lowered to match; the look stays the same.
- The tiny background stars that fill a night sky are plain soft dots and stay
  so: only a star that is meant to be seen as a star is this one.
