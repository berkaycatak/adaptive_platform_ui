# Contributors

Who did what, release by release, so that nobody is left out of the changelog
and the credits. Names are GitHub handles. The "Unreleased" section collects
everything merged since the last release and is folded into CHANGELOG.md when
the release is cut.

## Unreleased

| Who | What | Where |
| --- | --- | --- |
| @monster-echo | Found that a two-pane detail pane inside the tab scaffold lost the tab bar, and pinpointed the owner lookup to fix | #173 |
| @keithcheehui | `badgeCount` on toolbar actions, drawn by the Duo capsule, and on iOS 18 and Android | #174 |
| @pento | `showSelectedIcon` on `AdaptiveSegmentedControl`, to drop the Android check mark | #188 |
| @itsatifsiddiqui | Found why a tap never reached a tappable child of the iOS 26 context menu (the platform view joined the gesture arena first) and fixed the hit test order | #191 |
| @luflow | Found that plain text stayed black in dark mode below a plain `CupertinoPageScaffold`, and set the default text style from the applied theme | #180 |
| @Anderzzon | Long toolbar titles ran under the automatic back button on iOS 26; the native bar now reserves the button's width | #195 |
| @furbina-saludai | Found that Display Zoom made an iPhone pass for a windowed iPad, which shifted the back button 62 points | #182 |
| @furbina-saludai | `badgeCount` on the horizontal iOS 26 toolbar, as the item's own `UIBarButtonItem.badge` | #183 |
| @furbina-saludai | `iconImage` on toolbar actions: a round picture, such as a profile photo, in place of the symbol | #184 |
| @LRSHRS | `onOpened` and `onClosed` on `AdaptivePopupMenuButton`, so an app can tell when the native iOS 26 menu is up | #200 |
| @xuxiaocheng0201 | Asked for and wrote `AdaptiveAlertDialog.showWithResult<T>`, which returns the value an action pops with | #178, #179 |
| @pento | Move to the standalone `material_ui` and `cupertino_ui` packages (Flutter 3.47), with the README migration guide | #145 |
| @Crucialjun | The same `material_ui` / `cupertino_ui` migration, proposed in parallel | #146 |
| @robert-virkus | The same `material_ui` / `cupertino_ui` migration, proposed in parallel | #168 |
| @bryandelgado99 | Proposed updating the example's Android build toolchain for current Flutter | #160 |
| @itsatifsiddiqui | Open Duo, portrait: the top toolbar shares the status capsule's row (iOS 27.1 bar layout guide) | #205 |
| @itsatifsiddiqui | Material alert dialog: left-aligned message, scrollable content at large font sizes | #203 |
| @itsatifsiddiqui | Duo vertical bar capsules stay round when their menu closes | #202 |
| @Anderzzon | `AdaptiveAppBar.scrollEdgeEffectStyle`: soft, hard and none backdrops for the iOS 26+ toolbar, with blur and hairline like the native scroll edge effect | #196 |
| @MuhammadAbdullahIqbal23 | `AdaptiveBottomSheet` with detents: Liquid Glass sheet on iOS 26+, page sheet and opaque sheet on iOS 18, Material 3 sheet on Android | #176 |
| @aykuttasil | Quick taps on the iOS 26 native tab bar: the "do not block" gesture policy of Flutter 3.47 | #175 |
| @primer03 | Diagnosed the dropped quick taps on the iOS 26 tab bar and proposed a fix | #141 |
| @DFelten | Diagnosed the dropped quick taps on the iOS 26 tab bar and proposed a fix | #162 |

## 1.0.2

| Who | What | Where |
|---|---|---|
| @Danilo-Mota | Found and fixed `resizeToAvoidBottomInset` being ignored on the plain iOS page branch and in the drawer wrapper, with exact measurements | #158, #159 |
| @sergi-labhouse | iPhone Duo: vertical bar on the left in the leading Split View pane, via `UITraitCollection.verticalBarEdge`; the system reserves no strip there, so the host adds it | #169 |
| @luflow | Radio drawn as a ring with an inner dot; `borderColor` and `borderWidth` on `AdaptiveCard`; example app on the UIScene lifecycle | #154, #153, #151 |
| @goalbypro, @bryandelgado99 | Android JVM 17 target for the plugin module (report, and the fix taken from the larger tooling PR) | #119, #160 |
| @Anderzzon | 44-point circular back button in the fixed toolbar, matching the native one | #171 |
| @itsatifsiddiqui | Native Liquid Glass context menu on iOS 26+ | #161 |
| @DFelten | Native menus on app bar actions, in the fixed toolbar and the Duo capsule as well | #163 |
| @luflow | Section titles in menus on all three platforms; example app on Swift Package Manager | #149, #150 |
| @gem85247 | `selected` checkmark on popup menu items; child-mode button sizing fix | #147 |
| @KhalidSaud | Tab bar layout direction trait for the selected item | #140 |
| @terrykang90 | Badge text and colors on tab bar destinations, iOS 26 native plus Cupertino and Material | #127 |
| @Qian-Samuel | Alert dialog primary button tint from `CupertinoTheme.primaryColor` | #121 |
| @DFelten | Fixed toolbar showing the wrong tab's bar while a route is dragged back, with `IndexedStack` tabs | #164 |
| @Anderzzon | Found the semantics assertion when a back swipe is reversed under the fixed toolbar, and traced it to `FadeTransition` dropping semantics at zero opacity | #166, fixed in #170 |

### Held for 2.0

| Who | What | Where |
|---|---|---|
| @primer03, @DFelten | Taps not reaching the iOS 26 native tab bar; needs Flutter 3.47's gesture blocking policy | #141, #162 |
| @pento, @Crucialjun, @robert-virkus | Migration to `material_ui` / `cupertino_ui` (Flutter 3.47); three PRs for the same change | #145, #146, #168, #167 |

## 1.0.1

| Who | What | Where |
|---|---|---|
| Community reviewers on X | Pointed out that the iPhone Duo tab bar belonged in the vertical bar, and that content ran under it | 1.0.1 |

## 1.0.0

| Who | What | Where |
|---|---|---|
| @erkamyaman | Reported stale reserved regions after a hinge move in `foldable`, which the Duo bar depends on | foldable 1.0.2 |

## 0.1.111 and earlier

See CHANGELOG.md; credits are inline there.
