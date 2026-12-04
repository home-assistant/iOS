---
name: ha-ios-concurrency
description: Asynchronous code and server networking conventions. Use when writing async/await, Tasks, actors, or Combine, deciding whether to touch PromiseKit, annotating view models with @MainActor, writing to a store the app, an extension and the watch share, holding a background task assertion, or calling the Home Assistant server via HAKit.
---

# Concurrency & Networking

## Concurrency

**Prefer Swift Concurrency (`async`/`await`, `Task`, actors, structured concurrency) for all new asynchronous code.**

- **Do not introduce new [PromiseKit](https://github.com/mxcl/PromiseKit) code.** PromiseKit is a legacy dependency that the codebase is gradually moving away from. Parts of `HomeAssistantAPI` (`HAAPI.swift`) still use it, so don't assume a full migration — but new work should use `async`/`await` instead of `Promise`/`Guarantee`.
- When touching existing PromiseKit code, migrate it to `async`/`await` where practical rather than extending the PromiseKit usage.
- Use `Combine` only where an existing reactive pattern already requires it; otherwise prefer `async`/`await` and `AsyncStream`/`AsyncSequence`.
- Annotate SwiftUI-facing view models with `@MainActor`.
- Bridge an existing `Promise` to `async` with `Promise.asyncValue()` rather than a hand-written continuation. A PromiseKit `.catch` skips cancellation errors by default; pass `policy: .allErrors` when cancelling must run the same cleanup.

## Results That Arrive Late

- **After every `await`, callback or queue hop, check that what you captured is still current**: the screen, the server, the navigation, the entity state, the token. If it may have changed, re-read it, or compare a generation token taken before the hop and drop the stale result.
- **A store that more than one process writes** (the app, an extension, the watch) or that two tasks update needs an atomic read-modify-write: one transaction, or a compare-and-swap that keeps the newer value. A separate "check" and "write" lets an older value overwrite a newer one, as with a rotated refresh token.
- **State is per scene, not per process.** The app can have several windows (iPad, Mac, Settings opened twice); observe the scene you belong to, not every scene's activation, and don't keep one window's state in a process-wide singleton.

## Background Task Assertions

Acquire the assertion before the first `await` of the work it protects. When the runner returns `nil` or `.invalid` the system refused it: start nothing, and report the work as not done rather than running it unprotected. Never end or suspend a process-wide assertion that other work may be holding.

## Networking

Use `HAKit` (the Home Assistant Swift SDK) for server communication:
- REST API calls via `HAConnection`
- WebSocket subscriptions for real-time updates
- Connection info managed through `Current.servers`
- Prefer `async`/`await` for new request flows (see Concurrency above); avoid adding new PromiseKit-based calls.
