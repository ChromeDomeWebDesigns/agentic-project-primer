# Profile — web

**For:** a browser application with no native target. A bundler, a component framework, a typed
client against an API, a browser end-to-end suite.

**This profile is thinner than `native-mobile/` and says so deliberately.** It carries what two real
projects proved about the web target; where it is silent, the spine is the whole answer and the
first trap that costs you an hour becomes the next entry in `RULES.md`.

---

## The gate

```sh
<install> && <typecheck> && <test> && <lint> && <build>
<e2e against the BUILT bundle, not the dev server>
```

Fill in the verbs for your toolchain. What is not negotiable:

- **The build is part of the gate.** It is the artifact you ship.
- **The end-to-end suite runs against the built bundle**, served the way production serves it. A
  suite that only ever runs against the dev server has never tested the thing you deploy.
- **Serve it with the same script the end-to-end suite uses.** Then the tested configuration and the
  shipped one cannot drift apart — and if your storage or crypto APIs need a secure context, that one
  script is where it is guaranteed.
- **Report the e2e as green / red / NOT-RUN with its arm counts.** See `spine/GATES.md`.

## What integration drives

The **built bundle in a real browser**, at the paths production will serve it from. It asserts on
what *painted*, not on what the DOM contains, and it reads the console — **a clean console is part of
the gate**.

Integration is the sole owner of the browser session.

## Lane rules

- **A browser suite holds ports.** Most runners refuse to reuse a server that is already listening,
  so two worktrees cannot share one: give the second its own ports through environment variables, and
  make those variables exist from the first iteration rather than when you first need them.
- **The lane is still CPU.** A unit suite binds no port and is invisible to a port check.
- **Wrap a long headless run against machine sleep.** On macOS an idle machine suspends the browser
  and the run reports a multi-minute hang that looks exactly like a product defect — one project lost
  an afternoon to this before wrapping its runs in `caffeinate -s -i`.

## Deployment shape — decide at kickoff

These are cheap at It.0 and expensive later:

- **Where will the bundle be served from?** If it may live under a sub-path as well as at the root,
  set a **relative base** and use **hash routing**, and the same bundle works in both with no
  server-side fallback to configure. Retrofitting this means touching every route and asset
  reference.
- **How does the client find the API?** Resolve a **relative** path against the document base, with
  one override point. An absolute URL compiled into the bundle is a second deployment artifact.
- **Mock the API as a separate process, not inside the browser.** The real API is a separate process;
  an in-browser mock hides the proxy and the base-path story, which are exactly the two things that
  break on first deploy. One flag flips the client between the mock and the real thing.
