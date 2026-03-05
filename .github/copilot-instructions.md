# Copilot Instructions

## Apple Documentation

This project uses macOS/Apple APIs. When answering questions about Apple frameworks, APIs, or platform behavior, always use the **apple-docs MCP** tools to look up accurate, official documentation before responding.

- Use `search_apple_docs` to find relevant APIs or guides
- Use `get_apple_doc_content` to read full API details
- Use `search_wwdc_content` for implementation examples and best practices
- Prefer official Apple documentation over general knowledge when there is any ambiguity

## Private macOS APIs

This project may also use private/undocumented macOS APIs from the **SkyLight** (`SLS*`) and **CoreGraphics** private interfaces, as seen in projects like [yabai](https://github.com/koekeishiya/yabai). Key private APIs include:

- `SLSMainConnectionID()` — get the main SkyLight connection ID
- `SLSGetWindowBounds(cid, wid, &frame)` — get window position and size
- `SLSMoveWindow(cid, wid, &point)` — move a window
- `SLSSetWindowTransform(cid, wid, transform)` — apply affine transform to a window
- `SLSOrderWindow(cid, wid, mode, rel_wid)` — change window stacking order
- `SLSCopySpacesForWindows(cid, selector, window_list)` — get spaces for windows
- `SLSCopyManagedDisplays(cid)` — list all displays
- `SLSCopyWindowsWithOptionsAndTags(cid, owner, spaces, options, set_tags, clear_tags)` — query windows
- `_AXUIElementGetWindow(ref, &wid)` — get the SkyLight window ID from an AXUIElement
- `SLSTransactionCreate/Commit` — batch window operations atomically

These are declared as `extern` in C and linked against the private `SkyLight` framework (`/System/Library/PrivateFrameworks/SkyLight.framework`). They are not App Store safe but work for local tooling.
