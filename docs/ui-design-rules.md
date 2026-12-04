# UI design rules

These are general rules for building a web UI here. They come from the two apps Amit built in
November 2026, Lekha (`openteams-ai/lekha`) and Pustak (`openteams-ai/pustak`), and from what
Dharhas has asked for in Slack. The fullest source is `docs/design.md` in the Lekha repo.

Give this file to the agent that builds the UI, and keep a copy in the project as its own
`docs/design.md`. When the code changes a rule, change the file in the same commit.

## How to work

1. **Start from a product people already know.** Pick the closest well-liked product and copy its
   structure: the screens, the order of the sidebar, the proportions. Do not invent a layout.
   Before building, list that product's features and mark each one as done, planned or not planned.
2. **Write the design down in the repo.** The design file records what the code does today, and it
   ends with a list of what not to do.
3. **Keep every visual value in one tokens file.** Colours, font sizes, radii, shadows and timings
   are set there and nowhere else. A value that is used twice becomes a token.
4. **Let tests hold the look.** A test fails the build when text contrast drops below 4.5:1, when
   the dark theme's two blocks differ, or when a banned pattern appears.
5. **Screenshot every screen.** Playwright captures each screen and each state in light and dark,
   at desktop and phone width. The agent looks at the images before it says a screen is done.

## Screens

6. **Every screen has four states: loading, empty, error and loaded.** Loading is a skeleton in the
   shape of the content. Empty says what the screen is for and offers the action that fills it.
   Error names what could not load and has a "Try again" button.
7. **A failed request never looks like an empty list.**
8. **One page frame for every screen.** The title sits at the left, the actions sit at the right of
   the title row, and every screen has the same left edge. A screen never sets its own width or
   padding.
9. **One of each pattern.** There is one table, one empty state, one toast, one dialog and one date
   picker. Add a new component only when two screens need it, and never use the browser's own date
   or file control.
10. **List the places in the app once.** The sidebar and the command menu read the same list, so a
    new screen is added in one place.

## Look

11. **Use one font family and a short type scale.** Eight sizes in whole pixels and four weights
    are enough. Host the font files in the app.
12. **Use neutral grounds and one accent colour.** A dark "ink" colour fills the primary button and
    the current nav row. The accent is kept for focus rings, links and selection, so it still reads
    as a signal.
13. **Red appears only in the confirmation.** Row actions such as Remove are quiet buttons, and the
    red button is inside the dialog that follows.
14. **Each status colour has three forms:** the plain colour for icons and borders, a darker one
    for words, and a soft one for the fill behind them.
15. **Borders are 1px and shadows are small.** A large shadow is only for a dialog, a drawer or a
    toast.
16. **Numbers line up.** Use tabular figures, and right-align number columns.
17. **Spacing comes from a short set of values.** Use the nearest one and do not add a new one.
18. **Motion is short and small.** Nothing lasts longer than about 220ms, only `transform` and
    `opacity` move, and all of it turns off under `prefers-reduced-motion`.

## Access and devices

19. **Light and dark from the first screen.** The stored choice is applied before the first paint,
    so the page never flashes the wrong theme.
20. **The keyboard works everywhere.** There is a visible focus ring, a command menu on Ctrl K, and
    Escape closes whatever is open. Every icon-only button has a label, and every form control has
    a label and a place for its error.
21. **The phone is designed, not left over.** The sidebar becomes a drawer, a dialog becomes a
    sheet at the bottom, and every row you can tap is 44px tall.

## Words

22. **One wording for each error.** The message comes from the API, and the UI does not write a
    second version.
23. **Use the right kind of message.** A toast confirms something that happened, a banner shows a
    condition that persists, and a field error belongs to one input.
24. **Demo data is fake.** Use people like "Alice Example" and addresses on `example.com`.

## What Dharhas has asked for

His comments in Slack are about the product more than the look. A UI built for him should have
these from the start:

- Roles and access are built in, with sign-in through Google. He wants roles managed in one
  place through Nebari. For now roles live in the app and can later be inherited from Nebari;
  see [backend-design-rules.md](backend-design-rules.md).
- The app has an API and an MCP server, so agents can use it as well as people.
- The app is one modular piece that works with other apps. It does not try to do everything.
- The app runs on the internal platform as a Nebari software pack, on a `.app` domain.
- Dependencies have a clean license. He avoids AGPL.
- Brand and design guidance is published in one place that everyone can find.

## Starting values

These are the values Amit's two apps share. They are a reasonable default.

| What | Value |
| --- | --- |
| Stack | React, Vite, Radix, Lucide icons, plain CSS (no Tailwind) |
| Font | Fira Sans, with Fira Code for code |
| Type scale | 12, 13, 14, 15, 20, 24, 30 and 40px |
| Accent | `#3d63dd` in light |
| Radius | 12px for cards, 8px for small items |
| Control height | 36px, with 30px for small |
| Screenshot sizes | 1440 by 900 for desktop, 390 by 844 for phone |
