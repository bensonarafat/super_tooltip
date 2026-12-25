# [3.0.0] - Unreleased
- **Breaking:** Migrate from `package:flutter/material.dart` to `package:material_ui`. The tooltip now reads its theme from `material_ui`; see "Migrating to 3.0.0" in the README if your app still uses `package:flutter/material.dart`
- **Breaking:** Require Flutter 3.47.0 and Dart 3.13.0 or later

# [2.1.2] - Unreleased
- Add `gradient` support to `TooltipStyle` (takes precedence over `backgroundColor`)
- Add `useRootOverlay` to choose between the nearest `Overlay` (default, `false`) and the root `Overlay` (`true`)
- Add `touchThroughAreaBuilder`, which receives the target's global rect and returns the pass-through area
- Tooltips now anchor to the matching edge of the target (top/bottom/left/right) instead of its center
- Default `ArrowConfiguration` adjusted for edge anchoring (`length: 8`, `baseWidth: 16`, `tipDistance: 4`)
- Deprecate `touchThroughArea` in favor of `touchThroughAreaBuilder` (removal planned for 3.0.0)
- Deprecate `PositionConfiguration.verticalOffset`, which never had an effect (removal planned for 3.0.0)
- Fix tooltip position in nested overlays that don't start at the screen origin
- Fix stale overlay entries when `useRootOverlay` changes while a tooltip is visible
- Fix internal controller being recreated on every rebuild when no controller is passed
- Fix `showTooltip()` before the first layout marking the tooltip as visible without showing it
- Fix `CurvedAnimation` leak and post-dispose work after show/hide animations
- Fix `SuperTooltipController.complete()` throwing before any show/hide call
- Fix hovering or long-pressing the close button throwing in debug mode when `CloseButtonConfiguration.tooltip` is set; the label is now only exposed to screen readers

# [2.1.1] - 13.02.2016
- Update README to use new update 
- Update example code 
- Update Flutter SDK to 3.32.0 and Dart SDK to 3.8.0
- Fixed conflict with Flutter's TooltipPositionDelegate (Flutter 3.4+)
- Add Option to hide Tooltio onScroll
- Add Hover Timer (wait/exit/showduration) and mouseCursor support 
- Add TooltipDirection Auto with safe resolved direction handling

# [2.1.0] - 10.07.2025
- Fixed BoxConstraints negative height issue in TooltipPositionDelegate
- Improved constraint validation to prevent layout errors

# [2.0.9] - 27.10.2024
- Fix hide tooltip doesn't work when tap arrow
- Arrow tip radius
- Update code base documentation

# [2.0.8] - 13.07.2024
- Added toggleOnTap option to toggle tooltip 
- Remove un-use method 
- Fix showClosButton and hideToolTip on Barrier Tap 
- expose showowOffset 

# [2.0.7] - 28.09.2023
* Fix custom decoration
# [2.0.6] - 28.09.2023
* Fix custom decoration and hide tooltip on tab

# [2.0.5] - 10.08.2023
* Feature - add blur (imageFilter)
# [2.0.4] - 28.06.2023

# [2.0.3] - 23.06.2023
# [2.0.2] - 25.05.2023

* Update LICENSE
* 
# [2.0.1] - 25.05.2023

* Update Screenshot path on doc
  
# [2.0.0] - 25.05.2023

* Release of version 2
  
## [1.0.1] - 15.3.2021

* Allow to change the icon of the close button

## [1.0.0] - 13.3.2021

* Null safe version, this will be probably the last version of SuperTooltip with this API. We are working on a new better one.

## [0.9.6] - 14.10.2020

* Adds properties to disable dismiss on tap outside and to exclude the barrier at all.
* Thanks to PR [https://github.com/escamoteur/super_tooltip/pull/11] by @castrors

## [0.9.5] - 23.7.2020

* Adds properties to customize the shadow.
* Updated Example to latest Flutter version
  
## [0.9.0] - 8.7.2018

* Initial release.
