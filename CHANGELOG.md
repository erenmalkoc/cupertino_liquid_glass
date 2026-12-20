## 0.10.0

### Features
* **`refraction`** on `CupertinoLiquidGlass`, `CupertinoLiquidGlassBottomBar` and `CupertinoLiquidGlassNavBar` (0.0–1.0): the backdrop bends along the edges of the surface like a thick lens. Off by default, so existing surfaces do not change. Needs the Impeller renderer. Web and Skia keep the plain blur. The bend is hard to see through the default blur and tint, so pair it with a low `blurSigma` and `tintOpacity`.
* It costs an extra pass per surface, about 3–4 ms of raster time each on a mid-range Android phone. Use it on a bar or a hero card or two, not on every list item.

## 0.9.0

### Features
* **`CupertinoLiquidGlassBottomBar.height`**: the bar was fixed at 52 pt. Apps with larger icons or a raised center button can now make it taller. Tab content stays centered, the selector pill and each tab's semantics node grow with the bar. Must be at least the 44 pt touch target. Defaults to 52 pt, so existing bars do not change.
* **`LiquidGlassBottomBarItem.hideSelector`**: the selector pill fades out as it reaches that tab. For a tab that shows its own selected state, such as a raised center button drawn over the bar, where the pill would sit half-hidden behind it. The label still takes the active color.

## 0.8.1

### Fixes
* **Tab tap targets meet Android's 48 dp guideline**: each bottom-bar tab's semantics node was 44 pt tall while the bar takes taps across its full 52 pt height, so `androidTapTargetGuideline` (and accessibility scanners) flagged every tab. The node now spans the full bar height. Tab content stays centered, nothing moves visually.
* **No unnamed control on the bar**: the bar-wide tap and drag recognizers exposed their own semantics node with tap and scroll actions but no label, which TalkBack announced as an unnamed control and `labeledTapTargetGuideline` flagged. They are now excluded from semantics. Each tab's node still carries its tap action.
* **`effectIntensity` also covers the selector bloom**: the bottom bar's colored glow around the selector pill stayed at full strength while every other decorative layer followed `effectIntensity`. It now scales with it too, so `effectIntensity: 0.0` gives a plain pill on a clean surface.

## 0.8.0

### Features
* **`LiquidGlassBottomBarItem.semanticsIdentifier`**: an optional `SemanticsProperties.identifier` for each tab's semantics node. Screen readers do not announce it. UI automation (Maestro, Appium, `find.bySemanticsIdentifier` in Flutter tests) can now find a tab by a stable id instead of its localized label. Tabs without it behave exactly as before.

## 0.7.2

### Fixes
* **Bottom-bar drags commit again**: the rubber-band `Transform` was only mounted while the bar was stretched, so the first stretch frame changed the tree depth, remounted the bar, disposed the drag recognizer and cancelled the drag. The `Transform` now stays mounted (an identity transform at rest) and a drag to another tab selects it.
* **System dark mode**: with no explicit `CupertinoThemeData.brightness` (the plain `CupertinoApp` default), the glass, the solid fallback, the detached button and the bottom bar's inactive color stayed light on a dark-mode device. They now resolve brightness with `CupertinoTheme.maybeBrightnessOf`, like the Cupertino widgets; an explicit theme brightness still wins.
* **RTL bottom bar**: under `TextDirection.rtl` tab 0 sits on the right, but taps, drags, flings and the selector pill still assumed left-to-right, so they selected the mirrored tab. All of them are now mirrored and `onTap` reports logical indices.
* **Tab labels read once**: each tab's semantics node carried the label and the visible text added it again, so VoiceOver and TalkBack read it twice. The hint now comes from `CupertinoLocalizations.tabSemanticsLabel`, so it is localized like `CupertinoTabBar`'s.
* **Any `Gradient` as `specularGradient`**: a `RadialGradient` or `SweepGradient` override was silently dropped, and a `LinearGradient` lost its `transform` and `tileMode`. The override is now painted as given.
* **Detached button press**: every press and release remounted the glass and its backdrop layer. The press `Transform` now stays mounted.

### Deprecations
* `LiquidGlassBloom.radius` has had no effect since 0.7.0 (the bloom is a radial gradient sized by `spread`). It is deprecated and will be removed in 1.0.0.

### Compatibility
* The Dart SDK constraint is lowered from `^3.11.3` to `^3.8.0`, so the documented Flutter 3.32 minimum can actually be used. CI now also analyzes and tests the package on Flutter 3.32.8.

### Documentation
* The README shows the current example app: a new demo animation and four screenshots replace the GIF of the pre-0.7 demo.

### Example
* Android build moved to the Flutter 3.47 template toolchain (Gradle 9.3.1, AGP 9.1.1, Kotlin 2.4.10), iOS deployment target raised to 15.0, `cupertino_icons` 2.0.0 and refreshed dependencies, and a real README.

### Tests & CI
* Regression tests for every fix above, plus coverage for haptics, Reduce Motion, `iconBuilder`, the solid fallback, the detached button and nav-bar header semantics.
* CI runs the example's test, uses a read-only token and cancels superseded runs.

## 0.7.1

* **Tab strip clears the rounded ends**: the bar's corner arc curves inwards exactly where the first and last tab's label sits, so a wide label (or a velocity-stretched selector pill) visibly crossed the border. The strip is now inset horizontally by a fraction of the corner radius — new `itemInset` parameter overrides it, and a square-cornered bar still uses the full width. Taps keep the full-width gesture box, so the inset margins belong to their neighbouring tabs.
* **Labels fit the selector pill**: a label wider than the pill spilled past its edge while its tab was selected (long words in non-English locales hit this constantly). The bar now measures the labels at their selected weight and, if the widest one overflows, shrinks *every* label by the same factor — one consistent size for the bar, and no jump when the selection moves. The shrink stops at 7.5 pt, below which labels ellipsize as before. The pill itself is also slightly wider (0.82 → 0.88 of a tab).
* **Custom tab icons**: new `LiquidGlassBottomBarItem.iconBuilder(context, color, size)` replaces the icon glyph with any widget, e.g. a live user avatar that cannot be an `IconData`. It receives the tab's current tint (interpolated between inactive and active) and the 25 pt icon size, so custom content follows the selection styling.

## 0.7.0

Performance & pixel-fidelity release: eliminates the transition stutter and per-device pixel artifacts reported on mid/low-end hardware, bringing the rendering pipeline much closer to native iOS materials.

### Jank fixes
* **Value-equal themes, correct `shouldRepaint`**: `LiquidGlassThemeData` now implements `==`/`hashCode`, `light()`/`dark()` return canonical const instances, and `copyWith()`/`lerp()` short-circuit no-op calls. The glass painters compare themes by value instead of `identical()`, so the full glass stack (tint, specular, inner shadow, noise, border) no longer re-rasterizes on every ancestor rebuild — previously the single biggest jank source during any transition.
* **Pre-baked noise grain**: the grain is rendered once into a small repeating `ui.Image` tile (per DPR, via `toImageSync`) and drawn with an `ImageShader` — one textured quad instead of regenerating and drawing up to 5000 random round points per repaint. Grains are snapped to whole physical pixels, so the texture renders identically on Impeller and Skia at every DPR.
* **Vibrancy moved into the backdrop pass**: the `BlendMode.overlay` vibrancy layer is replaced by a saturation `ColorFilter` composed with the blur (`ImageFilter.compose`) — UIKit's actual saturate-then-blur recipe — removing an advanced-blend offscreen pass per frame.
* **No more per-frame Gaussians in the tab bar**: the selector bloom and the icon glow/specular halos now use concentric fills and radial gradients instead of `MaskFilter.blur`, eliminating 3–5 offscreen blur passes per animation frame; the selector's highlight shader and paints are cached instead of allocated per frame.
* **Scoped tab rebuilds**: each tab subscribes to its own quantized proximity notifier — tabs more than one index from the selector no longer rebuild at all during drags and spring settles.
* **No per-frame text relayout**: tab-label weight switches once at the selection threshold instead of `FontWeight.lerp` per frame, which snapped through discrete weights (visible label jitter) and forced a full paragraph relayout every frame.
* **Detached button press**: the `Opacity` wrapper (a per-frame saveLayer over the backdrop filter) is replaced by a scrim painted inside the glass; the press animation early-outs at rest.
* **Shared backdrop readbacks**: `CupertinoLiquidGlass` uses `BackdropFilter.grouped`, so multiple glass surfaces under a `BackdropGroup` (see the example's gallery list) share a single backdrop snapshot per frame. Requires Flutter 3.32+.

### Pixel-artifact fixes
* **Edge fringe eliminated**: the backdrop blur no longer forces `TileMode.decal`, which mixed transparent black into the blur kernel near every edge and produced a dark/washed vignette (up to ~3·sigma wide) that rendered differently on Impeller vs Skia. The engine now picks the artifact-free backdrop tile mode.
* **Permanently-blurry bar after first drag fixed**: the rubber-band spring settles within tolerance, never at exactly 1.0, so a lingering ~0.999 `Transform` kept resampling the whole bar (soft labels, shimmering hairlines). The scale now snaps to identity near rest and the controller is pinned to 1.0 on completion; the settle simulation also uses a tighter explicit tolerance so it stops as soon as motion is imperceptible.
* **Double-antialiasing halo removed**: flat glass layers (tint, specular) are painted full-bleed and shaped by the ancestor clip alone, removing the ~1px halo along rounded corners caused by two independently antialiased edges.
* **Physical-pixel hairline border**: the edge-light stroke width is snapped to a whole number of physical pixels per DPR (0.75pt mapped to e.g. 1.97px on DPR 2.625 and looked ropey around corners).
* **Clean glass, no baked-in shadow**: drop shadows and glow are now painted with the glass footprint punched out, so the backdrop blur no longer samples the widget's own shadow (which darkened/muddied the surface, worst in dark mode).
* **Inner shadow accuracy**: the punch-out rect is inflated by 4× the blur radius so the outer edge's blur tail can't bleed a faint band back into the surface.
* **Selector overflow clamp**: a velocity-stretched pill can no longer slide under the bar's rounded clip at edge tabs during fast flings (it was visibly sliced flat).

### Visual tuning — toward native materials
* **New `effectIntensity` parameter** (0.0–1.0) on `CupertinoLiquidGlass`, `CupertinoLiquidGlassBottomBar`, `CupertinoLiquidGlassNavBar`, and `LiquidGlassDetachedButton`: scales all *decorative* layers (specular sheen, edge lighting, inner shadow, noise grain, vibrancy, iridescent sweep) without touching the material itself (blur, tint, shape, drop shadow). `0.0` yields a clean iOS `systemMaterial`-style frosted surface; `1.0` is the full liquid-glass treatment. Backed by the new public `LiquidGlassThemeData.scaleEffects()`.
* **Restrained default decoration**: the presets previously read as "fake glass" over rich content — real iOS materials have no diagonal sheen and only a barely-there edge treatment. Specular opacity roughly halved (light 0.30 → 0.14, dark 0.22 → 0.10), edge-light alpha reduced (~35%), inner shadow softened (light `0x18` → `0x0F`, dark `0x30` → `0x1C`), noise grain thinned (0.02/0.03 → 0.012/0.018), vibrancy eased (0.10/0.15 → 0.08/0.10). The detached button's iridescent sweep is roughly halved (0.12/0.10 → 0.07/0.06) and now also scales with `effectIntensity`.
* **Example app**: new *effectIntensity* slider on the Effects page to compare plain-frost vs full-glass live.

### Gesture & animation tuning
* **Touch-down response**: the selector pill starts moving toward the pressed tab on touch **down** (like `UITabBar`), not on release; the selection is still committed on tap-up/drag-end, and a safety net reverts the pill if the gesture is stolen by a parent recognizer before committing.
* **Drag-cross haptics**: while dragging, a selection tick fires once per crossed tab boundary (like `UISegmentedControl`), with no double-tick on release.
* **Tighter rubber band**: the elastic spring is stiffened (settle ~0.3s instead of ~0.45s) — while it runs, a `Transform` above the bar's `BackdropFilter` forces a full backdrop re-blur per frame, so a shorter settle directly cuts the widget's most expensive per-frame window.
* **Snappier button release**: `LiquidGlassDetachedButton` springs back in ~260ms with a single overshoot (`easeOutBack`) instead of a 420ms `elasticOut` tail that kept the per-frame backdrop re-blur alive after motion stopped being perceptible.
* **O(1) velocity window**: drag velocity samples are pruned from a `Queue` instead of `List.removeAt(0)`.

### Native-feel & accessibility
* **Selection haptics**: the bottom bar fires `HapticFeedback.selectionClick()` when the selection changes (like `UISelectionFeedbackGenerator`); opt out with `enableHaptics: false`.
* **Reduce Motion**: when `MediaQuery.disableAnimationsOf` is true, the selector jumps without springs/overshoot, rubber banding is skipped, and the detached button uses a short non-elastic release.
* **Screen readers**: tab items expose proper semantics (button, selected state, label, "Tab X of N" hint, tap action); `LiquidGlassDetachedButton` gains `semanticLabel`; nav-bar titles are announced as headers.
* **Dynamic Type safety**: tab-bar labels clamp text scaling (native iOS tab bars don't scale labels), preventing clipped/overflowing pixels at accessibility text sizes.
* **Monotonic velocity clock**: drag velocity sampling latches a single clock domain per gesture (no more mixing `sourceTimeStamp` with wall-clock time, which corrupted the stretch effect on some devices).
* **Scoped MediaQuery**: the nav bar uses `MediaQuery.viewPaddingOf` instead of `MediaQuery.of`, so keyboard-inset animations no longer rebuild the glass bar every frame.
* **Example app**: tabs live in an `IndexedStack` (state preserved, no full-page re-raster mid transition), one shared background, `BackdropGroup` around the page content, aspect-scoped MediaQuery accessors.

## 0.6.0

* **Smooth drag (perf)**: Bottom-bar drag is no longer fighting a running spring simulation. The controller now stops at drag start, position and velocity moved into `ValueNotifier`s and the selector painter subscribes via `repaint:` — no `setState` per frame. Glass surface + selector painter are isolated by a `RepaintBoundary` so backdrop blur and noise grain are not re-rasterized while dragging.
* **Velocity smoothing**: 90 ms sliding-window with a sub-pixel jitter filter feeds the selector's stretch effect, replacing the per-frame `delta * 60` estimate. The fling velocity at drag end is forwarded into the spring as `initialVelocity`, so the snap preserves gesture momentum.
* **Stuck rubber-band fix**: `GestureDetector` is wrapped in a `Listener` watchdog. If a parent recognizer reclaims the gesture arena mid-drag, an OS gesture interrupts the pointer or the app backgrounds, `onHorizontalDragEnd` can be swallowed and the bar previously stayed at 1.08× scale. The watchdog detects orphaned drags via raw `pointerUp` / `pointerCancel` and forces a cancel so the elastic spring returns to 1.0.
* **Glass effect toggle**: New `enableGlass` parameter on `CupertinoLiquidGlassBottomBar`, `CupertinoLiquidGlassNavBar` and `LiquidGlassDetachedButton` (forwarded to a new `enabled` flag on `CupertinoLiquidGlass`). When false, the `BackdropFilter` and decorative layers (vibrancy, specular, inner shadow, noise grain, edge light, iridescent sweep) are skipped and the surface falls back to a solid Cupertino `systemGrey6` background — useful as a low-power fallback or design opt-out. Optional `disabledColor` overrides the solid color.
* **Android safe-area fix**: Bottom bar now uses `MediaQuery.viewPadding.bottom` (immune to parent SafeArea/Scaffold consumers) and adds a 6 dp default clearance on Android, where the gesture-handle area (~16 dp) is much thinner than iOS's home-indicator zone. New `bottomSpacing` parameter exposes the override.
* **Tighter dimensions (HIG)**: Bar height 56 → 52, icon 28 → 25, label 11 → 10, min hit target 48 → 44 (Apple HIG minimum). Default `LiquidGlassDetachedButton.size` 56 → 52 so it stays symmetrical when slotted into the bottom bar.
* **Toned-down selected-tab glow**: Icon outer halo alpha 0.22 → 0.16 with a tighter blur radius; inner specular highlight alpha 0.18 → 0.12 (the main source of glare); selector pill bloom alpha 0.18 → 0.13 and blur 10 → 8.
* **Example app**: New _Glass Effect_ toggle in the Theme tab that flips `enableGlass` on the nav bar, bottom bar and detached buttons in unison. Refactored toggle row into a reusable `_ToggleRow`.

## 0.5.0

* **`LiquidGlassDetachedButton`**: New circular floating glass button widget for the iOS 26 detached-action pattern (Apple News-style). Includes prismatic iridescent sweep, custom theme override, and a tap press animation (scale + opacity with elastic release).
* **Detached button slot on bars**: `CupertinoLiquidGlassNavBar` and `CupertinoLiquidGlassBottomBar` now accept a `detachedButton` widget rendered to the right of the main bar. Rubber banding on the bottom bar applies only to the main strip — the detached button stays fixed during drag.
* **Nav bar height alignment**: Standardised on a 44 pt content height (`_kNavBarContentHeight`) so the nav bar and detached button sit on the same baseline.
* **Example app**: Restructured into a multi-page demo (Gallery, Effects, Theme) with a colorful animated background that better showcases backdrop blur. Both bars now demonstrate the detached button slot.
* **Docs**: Added `LiquidGlassDetachedButton` API reference and `detachedButton` parameter docs to README.

## 0.4.1

* **Docs**: Updated README showcase with animated GIF, removed unused image assets.

## 0.4.0

* **Bottom Bar Overhaul**: Increased bar height to 56 pt, icon size to 28 pt, touch targets to 48 pt for better usability.
* **Rubber Banding**: Bottom bar scales up 8% elastically during horizontal drag and springs back on release.
* **Glass Icon Effect**: Dock-style magnification (18% scale) and glass refraction glow on icons during selector proximity.
* **Theme Tuning**: Light mode tint opacity adjusted to 65%, dark mode to 55%, blur sigma values aligned with `UIBlurEffect.systemChromeMaterial`.
* **Dark Mode Toggle**: Example app now includes a light/dark theme switcher in the nav bar.
* **pub.dev Fix**: Shortened package description to comply with 180-character limit (150/160 points → 160/160).
* **Bug Fix**: Added missing `cupertino_icons` dependency to example app.

## 0.3.0

* **Sliding Fluid Interaction**: Added spring physics and velocity-based stretching to the bottom bar.
* **Visual Overhaul**: Implemented edge lighting, inner shadows, and microscopic noise grain.
* **LiquidGlassBloom**: New widget for soft colored glows (bloom effects).
* **Performance**: Optimized rendering with CustomPainter and RepaintBoundary.


## 0.2.0

* **Edge Lighting**: Gradient border with `edgeLightColor` / `edgeShadowColor` replacing flat `borderColor` — simulates directional light catching the glass edge.
* **Inner Shadow**: Carved-glass depth effect via `innerShadowColor` and `innerShadowBlurRadius`.
* **Noise Grain Overlay**: Microscopic texture controlled by `noiseOpacity` to prevent banding.
* **Vibrancy / Saturation Boost**: `vibrancyIntensity` overlay that perceptually enhances blurred backdrop colors.
* **LiquidGlassBloom**: New widget for soft colored glow behind child elements (active tab bloom).
* **CupertinoLiquidGlassBottomBar**: Active tab now renders bloom glow automatically.
* **CupertinoLiquidGlass**: Added `glowColor` / `glowRadius` for whole-surface bloom.
* Multi-layer rendering via `CustomPainter` with efficient `shouldRepaint` guards.

## 0.1.0

* Initial release.
* `CupertinoLiquidGlass` — core widget with real-time backdrop blur, specular highlight, and dynamic theme support.
* `LiquidGlassThemeData` — light and dark presets matching iOS system materials, with `copyWith` and `lerp` support.
* `CupertinoLiquidGlassNavBar` — floating frosted-glass navigation bar with safe-area handling.
* `CupertinoLiquidGlassBottomBar` — floating frosted-glass tab bar with safe-area handling.
* `RepaintBoundary` optimization for smooth 120 Hz ProMotion performance.
