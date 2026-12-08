---
name: ux
description: Design and review user experiences across web, mobile, and desktop. Use when working on typography, layout, visual hierarchy, or interaction design.
---

# UX

## Accessibility

- Make pointer targets at least 24 × 24 CSS pixels.
- Keep visible labels compact while enlarging their clickable areas.
- Make controls operable with a keyboard.
- Show a visible focus indicator.
- Maintain at least 4.5:1 contrast for normal text.
- Maintain at least 3:1 contrast for large text and meaningful controls.
- Respect `prefers-reduced-motion`.

## Typography

- Establish a clear hierarchy between headings, body text, and supporting text.
- Choose a base size and a ratio for the type scale.
- Calculate each size as `base × ratio^step`.
- Use higher steps for headings and lower steps for supporting text.
- Derive related sizes from the same base so they change together.
- Set body text flush left with a ragged right edge.
- Aim for 50–80 characters or 8–15 words per line.
- Adjust line height by eye for the typeface, font size, and line length.
- Verify typography at each supported screen size.
