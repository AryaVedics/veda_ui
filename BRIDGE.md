# Véda Link: how the Véda apps share with each other (decided 2026-10-22)

## The rule
**Every app publishes the one kind of entry it owns, and any Véda app can
read another app's entries when it has a use for them, with the person's
permission.** A small family network, not a hub: the apps talk to each other,
not only to Véda. Two goals decide what is read where:

1. **Charts live in the app that owns the "other thing", never in Véda,** so
   Véda stays uncluttered (Routine charts readings around a product change;
   Lifestyle charts them next to sleep; Cycle by phase; Sun by UV day).
2. **Nothing is logged twice.** If Cycle knows your period days, Véda's Cycle
   tab shows them instead of asking again; if Sun logged sunscreen, Routine's
   checklist can show it as done.

**One owner per kind of entry.** Only the owner writes it; everyone else
shows it read-only, marked with where it came from ("from Véda Cycle").
Unlinking hands the job back, and the reader may keep what it was shown as
its own copy if the person wants it.

| Kind of entry | Owner | Read by, and what for |
|---|---|---|
| Skin readings | Véda | every companion, for its charts |
| Daily check-ins (sleep, water, exercise, stress) and food | Véda Lifestyle | Véda (its Lifestyle tab and food card, so nothing is entered twice); Cycle (sleep and stress by phase) |
| ~~Period days and estimated phase~~ | ~~Véda Cycle~~ | **Not shared, 2026-11-11.** Véda Cycle publishes nothing (see "Véda Cycle reads, never shares") |
| Products started and stopped, daily checklist | Véda Routine | Sun (which sunscreen, its SPF); later Véda's Trends markers, only if it stays uncluttered |
| Dishes the person sends, and the shopping list while they show it | Véda Kitchen | Lifestyle (a dish becomes a food to log); Today (what is still to buy) |
| Harvests the person sends, and what the shed is low on while they show it | Véda Garden | Kitchen (recipes that use it); Pantry (put it on a shelf); Today (what is to buy) |
| The shopping list, and the names of what is on the shelves, each while they show it | Véda Pantry | Today (what is to buy); Kitchen (recipes there is everything for) |
| Sunscreen put on, UV by day | Véda Sun | Routine (tick "sunscreen" on the checklist); Lifestyle (sun days beside sleep) |

Cycle is the most sensitive: it publishes nothing at all (see below).

## What crosses
From Véda: only what a chart needs, per reading: when it was taken, the
time of day (morning, midday, evening), the Skin Score, and the seven
measurements. From a companion: only the entries in the table above, in
the same shape Véda already stores them.

Never: photos, face geometry, per-region detail, raw measurement values,
account details, email, consent records. (`veda_ui/lib/src/veda_link.dart`
drops everything else on the way in, and a test checks it.)

## Where it goes
Nowhere off the phone. No server, no account, no cloud copy. The companion
keeps its own copy in `veda_readings.json` in its app storage, so its charts
work offline; "Delete everything" in the companion removes it.

## How it works: automatic, with permission
Every app publishes its own feed and can read the others' the same way.
Described below for Véda's readings; every other feed in the table works
identically (its own provider or App Group file, its own switch):

- **Véda** gets one switch in Profile: "Let my other Véda apps use my
  readings". Off by default. While on, Véda keeps a small `veda-link/1` file
  up to date (same fields as above). Turning it off deletes that file.
- **The companion** gets one switch: "Show my Véda readings here". Both
  switches must be on.
- **An app that joins the family later** is linked by itself only for someone who
  chose "Connect all". Someone who linked apps one by one has to link it too
  (`veda_link_all` and `veda_link_known` in `link_bridge.dart`, and the same in
  Véda's `veda_link_service.dart`: add a new reader of Véda's readings to its
  `apps` list).
- **Android:** each app publishes its feed through a read-only content provider
  (`<applicationId>.link`). The provider checks WHO is asking at query time
  (`FamilyKeys.kt`): the caller must be one of the family's packages AND signed
  with one of OUR pinned certificates (every app's Google Play app signing
  keys, and the upload key). The list is kept twice, here and in Véda's own
  `FamilyKeys.kt`; Véda's `family_keys_in_step_test.dart` fails if they differ.
  Google Play upgraded every app's key on 24 November 2026, so each app has
  three: current, quantum-ready and previous. A new app, or another key
  upgrade, means adding all of them to both lists (Play Console, App signing,
  Copy all certificate fingerprints). A certificate cannot be faked, so another app using our package
  name is refused. This replaces Android's "same signing key" permission, so
  each app keeps its own key: Véda's Play-managed key cannot be exported, and
  forcing all apps onto one key was not possible for the Play-installed Véda.
  The Android debug key is NOT pinned (a test key is not one to trust inside a
  shipped app); test builds are signed with the upload key via a local,
  uncommitted `android/key.properties` instead.
- **iPhone:** Véda writes the file into a shared App Group container
  (`group.com.aryavedics.veda`) that only Véda-family apps under the same
  Apple developer team can open.
- The companion reads it when it opens and replaces its copy. When Véda's
  switch is off the companion stops receiving new readings but keeps the copy
  it has until the person chooses "Remove my Véda readings" or "Delete
  everything" in the companion's Profile.
- **Every other direction:** each app publishes its own feed the same way
  (its own content provider under the same signature permission, or its own
  file in the App Group), behind one switch, "Share my entries with my other
  Véda apps". Each reader lists in Profile which apps it is using, with a
  switch to stop. Véda's Cycle and
  check-in data already live only on the phone, and entries read from a
  companion stay there too: they are never sent to Véda's server.

### Decisions this forces now
- **Pinned certificates.** The two Véda fingerprints (Play app signing key and
  upload key) are in `FamilyKeys.kt` (veda_ui and Véda's own copy). When a
  companion app is created in Play Console, add ITS Play app signing
  certificate there too (Play Console, Test and release, App integrity, App
  signing key certificate, SHA-256). If a key is ever rotated, change it in
  both copies and release both.
- **Test builds** of the companions are signed with the upload key (copy
  Véda's `android/key.properties` into each companion's `android/`). A build
  made without it (a teammate's machine) works but will not link.
- **Same Apple developer team** for every app (already true), with the App
  Group capability added to each App ID (iPhone, later).

### Before Stage 2 ships
- Véda's privacy policy gets a line: if you turn the switch on, your readings
  are made available to your other Véda apps on the same phone; they never
  leave the phone. Each companion's own policy says the same from its side.
  Decided by us: stated the same way in each app's policy.
- Véda needs an app update (the switch, the provider, the App Group).

## Format: `veda-link/1`
```json
{
  "schema": "veda-link/1",
  "generated_at": "2026-10-22T18:00:00Z",
  "readings": [
    {
      "taken_at": "2026-10-20T14:00:00Z",
      "slot": "midday",
      "skin_score": 88.4,
      "scores": { "redness": 89, "texture": 82, "pores": 78, "spots": 100,
                  "acne": 88, "evenness": 95, "wrinkles": 90 }
    }
  ]
}
```
There is no manual import: the readings only arrive live over the link
(a hand-made import went stale with every new reading, so nobody would use it).

## Véda Cycle reads, never shares (decided 2026-11-11, after the leak-proof audit)

The island decision below was deferred (2026-11-05) and Cycle kept its Skin tab and Link. The audit
(`play-store/AUDIT-REPORT-cycle-0.6.14.md`) found the outward feed was the only real leak surface and that only
Lifestyle used one line of it, so on 2026-11-11 the owner chose **read-only**:

- **Cycle publishes nothing.** `LinkApp.cycle.publishes` is false: no other app lists it (`LinkBridge.others`) or
  asks it for a feed, Véda's link list and Lifestyle's phase note are gone, Cycle's own manifest removes the shared
  content provider (`tools:node="remove"`), and `LinkBridge` ignores publish and share for it and deletes any feed an
  older version left. On iPhone Cycle must not join the App Group.
- **Cycle still reads** Véda's skin readings (its Skin tab) and Lifestyle's check-ins, under one switch ("Use entries
  from my other Véda apps"); the other apps keep their own sharing switches. Cycle stays in `FamilyKeys` so it can read.
- Cycle's backups are always sealed with a passphrase and carry neutral file names (`BackupController.strict`).

## Véda Cycle is an island (decided 2026-10-27; DEFERRED, and for now superseded by the section above)

Period days and cycle phase are the most sensitive entries in the family, and the people who use Véda Cycle
will, understandably, want every possible risk removed, and even an optional link makes an app look less sealed. So:

- **Véda Cycle publishes nothing.** No feed, no content provider, no App Group file, to any app, including ours.
  The old outward feed (`cycleLinkFeed`, the "Véda Cycle: Cycle phase" row in Véda's link list, Lifestyle's phase
  beside sleep and stress) is removed.
- **No link at all, not even inward.** Cycle does not read Véda's skin readings either. Anyone who wants "skin
  by phase" tracks in Véda, whose own Cycle tab has the flower chart and skin by phase. Cycle therefore has no Skin
  tab (four tabs: Today, Calendar, Insights, Profile) and no Véda Link code, switch or provider. The two products
  split cleanly: want skin by phase, track in Véda; want maximum privacy, use Véda Cycle, which never talks to anything.
- **Véda's Cycle tab stands alone.** For people who track inside Véda it keeps working as today. It is not a window
  onto Véda Cycle and has no read-only mode.
- **No release build of Cycle has any internet permission, ads or account.** The promise to say everywhere: "Véda
  Cycle never connects to anything."
- **Its membership plan is separate** from the other Véda apps' Patron plan, so nothing ties a person's cycle app to
  their account elsewhere.
- Why not a "bulletin board" (Véda drawing cards that Cycle computes) or an inactive Véda tab fed one way: both were
  weighed; the island is safest and simplest to promise. The bulletin-board idea may still suit Lifestyle.

### Before Véda Cycle ships on iPhone
1. Keep `cycle.json` (and Véda's cycle log) out of iCloud and computer backups (a file flagged
   `isExcludedFromBackup`; Véda's photo folder already does this). Today both are in backed-up storage.
2. Cover the screen when the app goes *inactive* (the iPhone's app-switcher snapshot is taken then), not only when
   it is paused.
3. Review the iPhone project settings once more (no file sharing, no network, Face ID text) and test on a real iPhone.
4. Add an iPhone pipeline for Cycle (none exists; Codemagic builds Véda only).
5. Wording in Cycle's privacy policy, the store listing and the "Your data" page must match; checked by us before release.

## Véda Learn publishes its reading days (2026-12-14)
`LinkApp.learn` publishes only `data.days`, the dates (yyyy-mm-dd, last fortnight) on which the person read, and reads
no other app. Today shows "Learn: you read today." As everywhere, nothing is shared until the person links it.

## Véda Kitchen publishes sent dishes and a shown shopping list (2026-12-23)
`LinkApp.kitchen` reads no other app. It publishes `data.dishes`, only the dishes the person sent one by one (id, name,
`per` "100g" or "serving", kcal, protein, carbs, fat, fiber, `serving_grams` when weighed, `at`), and `data.shopping.items`,
what is still to buy as plain lines, only while "Show in Véda Today" is on. Recipes, notes and the week are never in it.
Lifestyle keeps a dish as the person's own food and remembers each `at`, so a food deleted there comes back only if the
dish is sent again. Today shows the list live and keeps no copy of it.

## Véda Garden publishes sent harvests and a shown shed list (2026-12-23)
`LinkApp.garden` reads no other app. It publishes `data.harvest`, only the harvests the person sent one by one and only for
14 days after picking (`id`, `name`, `amount` as words such as "2 kg", `day`, and `sent`, when it was sent, in milliseconds), and `data.shopping.items`, what is running low
in the shed as plain lines, only while "Show in Véda Today" is on. Plants, their diary, photos and maps are never in it.
Kitchen shows a sent harvest in its message box with the recipes that use it; Today lists the shed's items beside Kitchen's
shopping list. Neither keeps a copy.

## Véda Pantry publishes a shown shopping list and shown shelves (2026-12-23)
`LinkApp.pantry` publishes `data.shopping.items`, what is still to buy as plain lines, only while "Show in Véda Today" is on, and
`data.shelves`, only the names of what is in stock, only while "Show my shelves in Véda Kitchen" is on. Dates, amounts, prices,
photos, barcodes and notes are never in it. It reads two feeds. Kitchen's `data.cooked` (`id`, `title`, `day`, `items`: the
ingredients' names; 14 days, only while "Tell Véda Pantry what I cook" is on) offers the things on the shelves that went into a
dish; Garden's `data.pantry` (the same shape as `harvest`, only harvests sent to Pantry) offers to put them on a shelf. Pantry
remembers the ids it has seen to, and nothing else of either. Names are compared by `sameFood` in `food_names.dart`.

## Véda Pets publishes what comes round and what is low (2026-12-23)
`LinkApp.pets` reads no other app. It publishes three things, each only while its own switch is on. `data.day`: a line for each
thing that comes round in the next 14 days (`from`, `until` when it stops being shown, `text`, such as "Biscuit: Worming"), for
Today. `data.shopping.items`: what is running low as plain lines, for Today. `data.pantry`: the same as `id` and `name`, for Pantry,
which offers to put it on its shopping list and remembers only the ids it has seen to. A medicine is only "Medicine" with its times,
never its name; health notes, weights, photos and past visits are never in it.

## Véda Smile publishes what comes round and what is low (2026-12-23)
`LinkApp.smile` reads no other app and publishes the same three things as Pets, in the same shape and each only while its own switch
is on: `data.day`, `data.shopping.items` (both for Today) and `data.pantry` (for Pantry). A dentist visit is only "Dentist" with its
time, a planned step only "Dental treatment" and what is to be taken only "Dentist's instructions" with its times. Notes, photos, the
tooth map, treatments and past visits are never in it.

## Véda Curio publishes a number (2026-12-24)
`LinkApp.curio` reads no other app and publishes one thing, only while its own switch is on: `data.day`, for Today, in the same shape
as Pets, with a line for each of the next 14 days that says how many doses on the list have nothing noted yet ("2 to take"). Names,
whose they are, amounts, notes, photos and what was taken or skipped are never in it.

## Véda Biome publishes that a visit is near and what is low (2026-12-24)
`LinkApp.biome` publishes two things, each only while its own switch is on and with the membership: `data.day`, for Today, in the
same shape as Pets, a line for each day within a week of the next appointment or test ("Appointment tomorrow", never its name,
place or reason), and `data.shopping.items`, the names of the supplements running low. Nothing of the diary, the bathroom log,
meals or vaginal health is ever in it. It reads one feed: Kitchen's `data.cooked_biome` (the same shape as `cooked`, only while
"Tell Véda Biome what I cook" is on there) and offers to note the dish as a meal with its plants.

## Véda Eyes publishes the next check-up, drops still to take and what is low (2026-12-24)
`LinkApp.eyes` publishes three things, each only while its own switch is on and with the membership: in `data.day`, in the same
shape as Pets, a line for each day within a week of the next check-up ("Check-up tomorrow") and a line that says how often drops
are still to take ("drops to take 2 times", never which); and in `data.shopping.items` the names of lenses with few pairs left
and of drops marked as running low. Notes, breaks, prescriptions, the eye history and photos are never in it. It reads nothing.

## Véda Storybook publishes the question of the day, that a visit is near, and recipes sent to Kitchen (2026-12-24)
`LinkApp.storybook` publishes three things with the membership: in `data.day`, in the same shape as Pets and each only while its
own switch is on, the question of the day for two weeks ahead and a line for each day within a week of the next visit ("A visit
tomorrow", never with whom); and `data.recipes`, the family recipes the person sent to Kitchen one by one, for two weeks each:
`{id, sent, title, from, serves, ingredients: [..], steps: [..]}`, `sent` growing when one is sent again. The story behind a
recipe, its photos and its recording stay in Storybook, and no story or letter is ever in the feed. It reads nothing.

## The Patron flag (decided 2026-10-27)
One Véda Patron membership covers Véda, Routine, Lifestyle and Sun (not Cycle, which is sealed and has its own plan).
Store subscriptions belong to one app, so Véda publishes a small `patron` entry over the same local channel as the
other feeds: only "active" and the date it runs to, nothing about the person. The companions read it (with the link
switch on) to switch off their ads and turn on Patron extras. An app installed on its own can offer "Restore Patron".
Never sent to a server; never published by Cycle or read by it.

## Reading is checked too, and each app reads only what it uses (2026-11-12)
- **Who answers.** Before an app asks another for a feed, a backup, a restore or the Patron flag, `FamilyKeys.checkAuthority`
  finds which app holds that authority: it must be a family package, answering for its own `<package>.link`, signed with one
  of our pinned certificates. Anything else gets "denied". Checked on every call, never remembered.
- **What it fetches.** `LinkBridge(reads: {...})` limits which feeds an app asks for (Routine skin+sun+lifestyle, Lifestyle
  skin+sun, Cycle skin+lifestyle, Sun skin). Every other app is still listed and can be linked or unlinked; it shows as
  "linked" and is never asked for data.
- **Véda's alone.** A feed may list parts under `data.veda_only` (Lifestyle: `food`). `VedaLinkProvider` removes those parts
  for every caller except Véda. **iPhone gap:** the App Group feed is one shared file that any family app can open, so on
  iPhone the food part still has to move into its own file that only Véda opens, before iPhone Link ships.
- **Véda Cycle** is listed in the other apps as "Reads only, shares nothing", with no switch.

## Véda Beauty publishes the next occasion and what is low (2026-12-24)
`LinkApp.beauty` reads only Véda's skin results (for its Skin tab, since 0.2.0+9) and publishes two things for Today, each only while its own switch is on: `data.day`, in the
same shape as Pets, with a line for each of the next 14 days that names the next occasion within 30 days ("Mehendi in 3 days"), and
`data.shopping.items`, the names of the products marked as running low. Looks, photos, notes, checklists and the diary are never in it.

## Véda Allergy publishes medicine times, dates and foods (2026-12-25)
Until version 0.2.0 `LinkApp.allergy` only read. It now publishes three things, each only while its own switch is on (Records, Show in
other apps). `data.day`, for Today, in the same shape as Pets: a line for each shot, visit or date on an auto-injector in the next 14
days, and "Medicine" with its times, never its name. `data.kitchen_foods` and `data.pantry_foods`: `{name, who}` for each food (and
each thing of no stated kind) in "My allergies", `who` only while there is more than one person. Kitchen points out a recipe that
names one and Pantry a thing on the shelves, by `foodsNamed` in `food_names.dart`; both keep nothing of it. They compare words only,
so **no app may say that a food is safe, or that nothing was found**. The diary, photos, reactions, tests, the action plan and the
names of medicines are never in the feed. It still reads only Véda's skin results.

## Véda Lifestyle publishes the workouts in mind (2026-12-25)
From version 0.10.0 `LinkApp.lifestyle` also publishes `data.day`, for Today, in the same shape as Pets and only while its own switch is
on (Fitness, Your week's plan, Show in Véda Today): a line for each of the next 14 days with something planned ("Push day planned"),
naming the person's routines. A day with a workout already logged there has none; a workout that came from the watch is not counted, for
nothing the watch supplied is ever shared. The person's own habits, body measurements, meal times and meal photos are never in the feed.
