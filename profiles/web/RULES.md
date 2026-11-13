# Web traps

**Four entries. That is honest rather than complete** — this profile is young, and a thin file that
names its gaps beats a padded one the next session will trust.

---

## A DOM assertion proves an attribute exists; only the render proves it did anything

**The incident.** A control was asserted present with the right attributes and passed, while on
screen it painted into the wrong container — behind another element, outside the scroll area. The
markup was correct and the screen was wrong. The failure shape is *true in source, false on screen*,
and it recurred.

**How to apply.** For anything positional, visible or layered, **assert on geometry**: bounding
boxes, computed visibility, stacking. Reserve attribute assertions for attributes. This is the single
highest-yield web assertion habit, and the one that took longest to adopt.

## The built artifact is not the source

**The incident.** A browser round was driven against a stale export and the reading was believed; the
bundler had kept a previous entry chunk.

**How to apply.** **Check the artifact's modification time and grep its bundle for the change you
expect** before you trust a browser reading. Clear the output directory before a re-gate.

## Untrusted text that is rendered as markup needs a proven sanitizer

**The incident.** A viewer rendered markdown that came from a transcript it did not control. The
sanitizer was added up front, which was right — and the part that mattered was the **fixture**: one
document containing a script tag, an image with an error handler, and a `javascript:` link, with an
end-to-end arm asserting all three absent, no dialog raised and no console error.

**How to apply.** Sanitize at the render boundary, forbid images and link targets outright, and force
`rel="noopener noreferrer"` in a post-sanitize hook so an author-supplied value cannot survive.
**Then pin it with a hostile fixture** — a sanitizer with no adversarial input is the spine's
vacuous control wearing a security hat.

## Persistent browser storage does not clear the way you expect

**The incident.** A corrupted local database left an app unable to start, and the obvious recoveries
all failed: the data lived in origin-private storage that a reload does not touch, and clearing site
data by hand is not something a user can be walked through reliably.

**How to apply.** If the app stores anything locally that it cannot rebuild, **write the recovery
path before you need it** and put it in `STATE.md` — including which obvious attempts do *not* work.
Then make the app detect the unrecoverable state and offer the one action that does.
