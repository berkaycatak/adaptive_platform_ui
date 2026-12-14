# Adaptive Platform UI

[![CI](https://github.com/berkaycatak/adaptive_platform_ui/workflows/CI/badge.svg)](https://github.com/berkaycatak/adaptive_platform_ui/actions)
[![Release](https://github.com/berkaycatak/adaptive_platform_ui/workflows/Release/badge.svg)](https://github.com/berkaycatak/adaptive_platform_ui/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.47.0-blue.svg)](https://flutter.dev)

A Flutter package that provides adaptive platform-specific widgets with native iOS 26+ designs, traditional Cupertino widgets for older iOS versions, and Material Design for Android.

> **Upgrading from 0.1.x?** Read [Migrating to 1.0.0](#migrating-to-100) first: the iOS deployment target is now 15.0, and on iOS 26+ the toolbar is fixed above the navigator.

## Contents

- **[Migrating to 1.0.0](#migrating-to-100)**
- **[Migrating to material_ui / cupertino_ui](#migrating-to-material_ui--cupertino_ui)**
- [Installation](#installation)
- [Quick Start](#quick-start)
- [Fixed Liquid Glass Toolbar, iPhone Duo Ready](#fixed-liquid-glass-toolbar-iphone-duo-ready)
- [iOS 26+ Native Toolbar & Tab Bar](#ios-26-native-toolbar--tab-bar)
- [Features](#features)
- [Widget Showcase](#widget-showcase)
- [Usage](#usage)
- [Platform Detection](#platform-detection)
- [iOS 26 Native Features](#ios-26-native-features)
- [Example App](#example-app)
- [Widget Catalog](#widget-catalog)
- [iOS Version Support](#ios-version-support)
- [Requirements](#requirements)
- [Contributing](#contributing)

  <img src="https://github.com/berkaycatak/adaptive_platform_ui/blob/main/img/highlight-img.png?raw=true" alt="iOS 26 Native Toolbar">

## Fixed Liquid Glass Toolbar, iPhone Duo Ready

<p align="center">
  <img src="https://github.com/berkaycatak/adaptive_platform_ui/raw/main/img/duo_trailing_bar.gif" alt="Toolbar and tab bar in the trailing bar of iPhone Duo, in portrait and landscape" width="560"/>
</p>
<p align="center">
  <img src="https://github.com/berkaycatak/adaptive_platform_ui/raw/main/img/iphone_fixed_toolbar.gif" alt="Fixed Liquid Glass toolbar on iPhone" width="300"/>
</p>

One toolbar stays in place while pages slide underneath it, and only its items change, in step with the page transition and with a back swipe. On iPhone Duo the toolbar and the tab bar move to the vertical bar on the side, as native Liquid Glass capsules, in every rotation; items that do not fit move into the system overflow menu. Works with any router, with nothing to set up.

## iOS 26+ Native Toolbar & Tab Bar

  <img src="https://github.com/berkaycatak/adaptive_platform_ui/blob/main/img/bottom_nav2_p.png?raw=true" alt="iOS 26 Native Tab Bar">

Native iOS 26 UIToolbar and UITabBar with Liquid Glass blur effects, minimize behavior, and native gesture handling.

## Features

**AdaptiveApp** - Unified app configuration for all platforms:
- Separate themes for Material (Android) and Cupertino (iOS)
- Full theme mode support (light, dark, system)
- Router support via `AdaptiveApp.router()`
- Zero configuration required

**iOS 26+ Native Designs** - Modern iOS 26 components with:
- **Native UIToolbar** - Liquid Glass blur effects with native iOS 26 design
- **Native UITabBar** - Tab bar with minimize behavior and smooth animations
- **Native UIButton** - Button styles with spring animations and haptic feedback
- **Native UISegmentedControl** - Segmented controls with SF Symbol support
- **Native UISwitch & UISlider** - Switches and sliders with native animations
- Native corner radius and shadows
- Smooth spring animations
- Dynamic color system (light/dark mode)
- Multiple component styles

**iOS Legacy Support** - Traditional Cupertino widgets for iOS 18 and below

**Material Design** - Full Material 3 support for Android

**Automatic Platform Detection** - Zero configuration required

**Version-Aware Rendering** - Automatically selects appropriate widget based on iOS version

## Widget Showcase

### Important: Localization Setup

⚠️ **For proper localization support (automatic translations for date/time pickers, buttons, etc.), you must add localization delegates to your `AdaptiveApp`:**

```dart
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

AdaptiveApp(
  // GlobalMaterialLocalizations.delegates bundles the material, cupertino,
  // and widgets delegates — no other localization package import needed.
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  supportedLocales: [
    Locale('en', ''), // English
    Locale('de', ''), // German
    Locale('tr', ''), // Turkish
    // Add more locales as needed
  ],
  // ... rest of your app configuration
)
```

Without these delegates, date/time pickers and other widgets will show English text regardless of system language.

### AdaptiveScaffold with AdaptiveAppBar

<img src="https://github.com/berkaycatak/adaptive_platform_ui/blob/main/img/toolbar_p.png?raw=true" alt="iOS 26 Native Toolbar">

**Basic Usage:**
```dart
AdaptiveScaffold(
  appBar: AdaptiveAppBar(
    title: 'My App',
    actions: [
      AdaptiveAppBarAction(
        onPressed: () {},
        iosSymbol: 'gear',
        icon: Icons.settings,
      ),
    ],
  ),
  bottomNavigationBar: AdaptiveBottomNavigationBar(
    items: [
      AdaptiveNavigationDestination(
        icon: 'house.fill',
        label: 'Home',
      ),
      AdaptiveNavigationDestination(
        icon: 'person.fill',
        label: 'Profile',
      ),
    ],
    selectedIndex: 0,
    onTap: (index) {},
  ),
  body: YourContent(),
)
```

**iOS 26 Native Toolbar:**
```dart
AdaptiveScaffold(
  appBar: AdaptiveAppBar(
    title: 'My App',
    useNativeToolbar: true, // Enable native iOS 26 UIToolbar with Liquid Glass effects
    actions: [...],
  ),
  body: YourContent(),
)
```

**iOS 26 Native Bottom Bar:**
```dart
AdaptiveScaffold(
  bottomNavigationBar: AdaptiveBottomNavigationBar(
    useNativeBottomBar: true, // Enable native iOS 26 UITabBar with Liquid Glass effects (default)
    items: [...],
    selectedIndex: 0,
    onTap: (index) {},
  ),
  body: YourContent(),
)
```
**Toolbar menu:**

Give an action `menuItems` instead of `onPressed` and tapping it opens a menu,
like the "more" button of a system app. On iOS 26+ it is a native `UIMenu`
shown at the bar button; on iOS <26 an action sheet; on Android a popup menu
at the button.

```dart
AdaptiveAppBarAction(
  iosSymbol: 'ellipsis',
  icon: Icons.more_horiz,
  label: 'More',
  menuItems: const [
    AdaptivePopupMenuItem(label: 'Share', icon: 'square.and.arrow.up'),
    AdaptivePopupMenuItem(label: 'Hide', icon: 'eye.slash'),
    AdaptivePopupMenuDivider(),
    AdaptivePopupMenuItem(label: 'Delete', icon: 'trash', isDestructive: true),
  ],
  onMenuItemSelected: (index, item) => handle(item.label),
)
```

`index` is the entry's position in `menuItems`, dividers included. When an
entry changes, e.g. "Hide" turning into "Show", the bar picks it up on the
next build.

**No AppBar or Bottom Navigation:**
```dart
// If appBar and bottomNavigationBar are null, neither will be shown
AdaptiveScaffold(
  body: YourContent(),
)
```

**Key Features:**
- 🎨 **AdaptiveAppBar**: Centralized app bar configuration
- 📱 **AdaptiveBottomNavigationBar**: Centralized bottom navigation configuration
- 🔧 **Custom Navigation Bars**: Provide your own navigation components
- 🌟 **Native iOS 26 Components**: Optional Liquid Glass effects with native UIKit
- 🎯 **Priority System**: Custom bars take priority over auto-generated ones
- 🔄 **Flexible**: Null parameters hide components

Adaptive Bottom Navigation Bar (Destinations):
<p align="center">
  <img src="https://raw.githubusercontent.com/berkaycatak/adaptive_platform_ui/refs/heads/main/img/bottom_nav_p.png" alt="Native Toolbar"/>
</p>


### Fixed Liquid Glass toolbar and iPhone Duo

On iOS 26+ the native toolbar is not part of a page. `AdaptiveApp` keeps one
toolbar above the navigator, the way a `UINavigationController` does: pages
slide underneath it, the bar stays where it is, and only its items change.

- **Nothing to set up.** Use `AdaptiveApp` (or `AdaptiveApp.router`) and give
  your pages an `AdaptiveAppBar(useNativeToolbar: true)`. Each
  `AdaptiveScaffold` publishes its app bar when it appears and withdraws it
  when it leaves.
- **Any router.** It relies on the widget tree only, not on a
  `NavigatorObserver`, so it works with `Navigator`, GoRouter (including
  `StatefulShellRoute`), auto_route, nested navigators and tabs.
- **Items follow the page transition.** The outgoing page's items fade out
  and the incoming page's fade in, driven by the route's own animation, so it lasts exactly as
  long as the page transition, follows a back swipe under the finger and
  reverses when the swipe is cancelled. Switching tabs crossfades. The back
  button appears when the page can go back and pops that page's own
  navigator.
- **Dialogs and sheets** leave the bar in place, dimmed and not tappable.
- **iPhone Duo.** On the cover display, and on the inner display in
  landscape, iOS reserves a strip along one side for vertical controls. The
  package lays that strip out the way the system does, from the top: the
  status cluster, the back button, the toolbar items (each group in one
  Liquid Glass capsule), and at the bottom the tab bar as a capsule of icons.
  The title moves to the leading edge and the page body stays clear of the
  strip. It follows the hardware through every rotation, including the one
  that puts the strip on the left, and keeps clear of the camera wherever
  the rotation puts it. In Split View, an app in the left pane gets the bar
  on its left edge, like native apps, even though the system reserves no
  strip there; the page body and `SafeArea` stay clear of it. On the inner
  display in portrait the bars stay horizontal, as they do in UIKit.
- **Overflow.** When the strip runs out of room, toolbar items move, from the
  bottom up, into the system overflow menu, and the tab bar stays whole.
  Give every icon action a `label` so it has a name there:

```dart
AdaptiveAppBarAction(
  iosSymbol: 'arrow.uturn.backward',
  icon: Icons.undo,
  label: 'Undo', // overflow menu, VoiceOver, Android tooltip
  onPressed: undo,
)
```

  Unlike `title`, a `label` never replaces the icon with text.
- **Badges.** A toolbar item can carry a count. The iPhone Duo strip draws it
  in the same red badge as the tabs ("99+" above 99), the horizontal iOS 26
  toolbar sets the item's own `UIBarButtonItem.badge` (new in iOS 26), and
  iOS 18 and Android draw it on the icon:

```dart
AdaptiveAppBarAction(
  iosSymbol: 'bell',
  label: 'Notifications',
  badgeCount: unreadCount, // null or 0: no badge
  onPressed: openNotifications,
)
```

- **Pictures.** `iconImage` (PNG or JPEG bytes) shows a picture, such as a
  profile photo, in place of the symbol: round and as it is (not tinted) on the
  iOS 26 toolbar, a round `Image.memory` elsewhere. The native item decodes it
  at the size it draws, and falls back to `iosSymbol` if the bytes do not
  decode. Keep the bytes small: they cross the platform channel on every
  change. Give the action a `label`, which is what VoiceOver reads:

```dart
AdaptiveAppBarAction(
  iosSymbol: 'person.crop.circle', // until the photo is ready
  iconImage: photoBytes,
  label: 'My profile',
  onPressed: openProfile,
)
```

Not using `AdaptiveApp`? Install the host yourself, around the navigator
(see [Migrating to 1.0.0](#migrating-to-100)):

```dart
MaterialApp(
  builder: (context, child) => AdaptiveToolbarHost(child: child!),
  // ...
);
```

Without a host every page draws its own toolbar, as before.


### AdaptiveButton

<img src="https://raw.githubusercontent.com/berkaycatak/adaptive_platform_ui/refs/heads/main/img/buttons_p.png" alt="iOS 26 Native Toolbar">


```dart
// Basic button with label
AdaptiveButton(
  onPressed: () {},
  label: 'Click Me',
)

// Button with custom child
AdaptiveButton.child(
  onPressed: () {},
  child: Row(
    children: [
      Icon(Icons.add),
      Text('Add Item'),
    ],
  ),
)

// Icon button
AdaptiveButton.icon(
  onPressed: () {},
  icon: Icons.favorite,
)

// Fully circular icon button: a square box plus a capsule corner style
// (useSmoothRectangleBorder: false) on iOS 26, borderRadius elsewhere
SizedBox(
  width: 44,
  height: 44,
  child: AdaptiveButton.sfSymbol(
    onPressed: () {},
    sfSymbol: const SFSymbol('plus', size: 20),
    useSmoothRectangleBorder: false,
    borderRadius: BorderRadius.circular(22),
  ),
)
```

### AdaptiveAlertDialog
<img src="https://raw.githubusercontent.com/berkaycatak/adaptive_platform_ui/refs/heads/main/img/alert_p.png" alt="iOS 26 Native Toolbar">


```dart
// Basic alert dialog
AdaptiveAlertDialog.show(
  context: context,
  title: 'Confirm',
  message: 'Are you sure?',
  icon: 'checkmark.circle.fill',
  actions: [
    AlertAction(
      title: 'Cancel',
      style: AlertActionStyle.cancel,
      onPressed: () {},
    ),
    AlertAction(
      title: 'Confirm',
      style: AlertActionStyle.primary,
      onPressed: () {
        // Do something
      },
    ),
  ],
);

// Alert dialog with text input
final result = await AdaptiveAlertDialog.inputShow(
  context: context,
  title: 'Enter Your Name',
  message: 'Please provide your name',
  icon: 'person.fill',
  input: AdaptiveAlertDialogInput(
    placeholder: 'Your name',
    initialValue: '',
    keyboardType: TextInputType.text,
  ),
  actions: [
    AlertAction(
      title: 'Cancel',
      style: AlertActionStyle.cancel,
      onPressed: () {},
    ),
    AlertAction(
      title: 'Submit',
      style: AlertActionStyle.primary,
      onPressed: () {},
    ),
  ],
);

// result contains the text entered by the user
if (result != null) {
  print('User entered: $result');
}
```

### AdaptiveBottomSheet

<p align="center">
  <img src="img/bottom-sheet-ios26.jpg" alt="iOS 26 Liquid Glass bottom sheet at medium height" width="250"/>
  <img src="img/bottom-sheet-ios26-large.jpg" alt="iOS 26 Liquid Glass bottom sheet at full height" width="250"/>
  <img src="img/bottom-sheet-ios18.jpg" alt="iOS 18 opaque bottom sheet at medium height" width="250"/>
</p>

```dart
// A sheet that opens at half height and can be dragged to full height
final choice = await AdaptiveBottomSheet.show<String>(
  context: context,
  detents: const [AdaptiveSheetDetent.medium, AdaptiveSheetDetent.large],
  builder: (context) => ListView(
    children: [
      AdaptiveListTile(
        title: const Text('Share'),
        onTap: () => Navigator.of(context).pop('share'),
      ),
    ],
  ),
);

// A fixed-height sheet that only closes from a button inside it
await AdaptiveBottomSheet.show<void>(
  context: context,
  detents: const [AdaptiveSheetDetent.fraction(0.35)],
  isDismissible: false,
  builder: (context) => const MyCheckoutSummary(),
);
```

The contents are your own widgets, so they share the app's theme, providers and navigator. The sheet rests at its `detents`, snaps between them, and dismisses when dragged down past the smallest one (unless `isDismissible` is `false`).

**iOS, full height only** (`detents: [AdaptiveSheetDetent.large]`): the system page sheet, `showCupertinoSheet`; the page behind it recedes.
**iOS 26+, other detents**: A floating Liquid Glass sheet on a native `UIVisualEffectView` background; it meets the screen edges at full height.
**iOS <26, other detents**: the opaque edge-to-edge iOS sheet.
**Android**: Material 3 `showModalBottomSheet` with a drag handle.

Dragging the handle or any non-scrolling part of the contents moves the sheet. When the contents scroll, pass `scrollableBuilder` instead of `builder` and give its controller to your scroll view: scrolling up then grows the sheet to the next detent before the list moves, and scrolling down at the top shrinks or dismisses it, as iOS and Material sheets do.

```dart
await AdaptiveBottomSheet.show<void>(
  context: context,
  scrollableBuilder: (context, controller) => ListView(
    controller: controller,
    children: const [Text('Terms of Service')],
  ),
);
```

### AdaptiveContextMenu

<p align="center">
  <img src="img/context-menu-ios26.jpg" alt="iOS 26 Liquid Glass context menu" width="250"/>
  <img src="img/context-menu-ios18.jpg" alt="iOS 18 Cupertino context menu" width="250"/>
  <img src="img/context-menu-android.jpg" alt="Android Material context menu" width="250"/>
</p>

```dart
AdaptiveContextMenu(
  actions: [
    AdaptiveContextMenuAction(
      title: 'Edit',
      icon: PlatformInfo.isIOS ? CupertinoIcons.pencil : Icons.edit,
      onPressed: () {
        print('Edit pressed');
      },
    ),
    AdaptiveContextMenuAction(
      title: 'Share',
      icon: PlatformInfo.isIOS ? CupertinoIcons.share : Icons.share,
      onPressed: () {
        print('Share pressed');
      },
    ),
    AdaptiveContextMenuAction(
      title: 'Delete',
      icon: PlatformInfo.isIOS ? CupertinoIcons.trash : Icons.delete,
      isDestructive: true,
      onPressed: () {
        print('Delete pressed');
      },
    ),
  ],
  child: Container(
    padding: EdgeInsets.all(16),
    child: Text('Long press me'),
  ),
)
```

**iOS 26+**: Native context menu with Liquid Glass.
**iOS**: Uses `CupertinoContextMenu` with preview and native animations.
**Android**: Uses `PopupMenuButton` with Material Design styling.

### AdaptivePopupMenuButton

<p align="center">
<img src="https://raw.githubusercontent.com/berkaycatak/adaptive_platform_ui/refs/heads/main/img/popup_p.png" alt="iOS 26 Native Popup">
</p>

```dart
// Text button with popup menu
AdaptivePopupMenuButton.text<String>(
  label: 'Options',
  items: [
    AdaptivePopupMenuItem(
        label: 'Edit',
        icon:  PlatformInfo.isIOS26OrHigher() ?  'pencil' : Icons.edit,
        value: 'edit',
      ),
      AdaptivePopupMenuItem(
        label: 'Delete',
        icon: PlatformInfo.isIOS26OrHigher() ?  'trash' : Icons.delete,
        value: 'delete',
      ),
      AdaptivePopupMenuDivider(),
      AdaptivePopupMenuItem(
        label: 'Share',
        icon: PlatformInfo.isIOS26OrHigher() ? 'square.and.arrow.up' : Icons.share,
        value: 'share',
      ),
  ],
  onSelected: (index, item) {
    print('Selected: ${item.value}');
  },
)

// Icon button with popup menu
AdaptivePopupMenuButton.icon<String>(
  icon: 'ellipsis.circle',
  iconSize: 28, // glyph size; the button stays `size` wide
  items: [...],
  onSelected: (index, item) { },
  buttonStyle: PopupButtonStyle.glass,
)

// Custom widget with popup menu
AdaptivePopupMenuButton.widget<String>(
  items: [
    AdaptivePopupMenuItem(label: 'Option 1', value: 'opt1'),
    AdaptivePopupMenuItem(label: 'Option 2', value: 'opt2'),
  ],
  onSelected: (index, item) {
    print('Selected: ${item.value}');
  },
  child: Container(
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.blue.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.menu),
        SizedBox(width: 8),
        Text('Custom Button'),
      ],
    ),
  ),
)

// Single-select menu — mark the current value with `selected: true`.
// iOS 14+ native menus show the system trailing checkmark; Material menus and
// the iOS <26 action-sheet fallback show a leading checkmark.
AdaptivePopupMenuButton.text<String>(
  label: currentValue,
  items: [
    for (final option in options)
      AdaptivePopupMenuItem(
        label: option,
        value: option,
        selected: option == currentValue,
      ),
  ],
  onSelected: (index, item) => setState(() => currentValue = item.value!),
)
```

### AdaptiveSegmentedControl

<p align="center">
  <img src="https://github.com/berkaycatak/adaptive_platform_ui/raw/main/img/segmented_control.gif" alt="Segmented Control" width="300"/>
</p>

```dart
AdaptiveSegmentedControl(
  labels: ['One', 'Two', 'Three'],
  selectedIndex: 0,
  onValueChanged: (index) {
    print('Selected: $index');
  },
)

// With icons (SF Symbols on iOS)
AdaptiveSegmentedControl(
  labels: [],
  sfSymbols: [
    'house.fill',
    'person.fill',
    'gear',
  ],
  selectedIndex: 0,
  onValueChanged: (index) {},
  iconColor: CupertinoColors.systemBlue,
)
```

### AdaptiveSwitch

<p align="center">
  <img src="https://github.com/berkaycatak/adaptive_platform_ui/raw/main/img/switch.gif" alt="Adaptive Switch" width="300"/>
</p>

```dart
AdaptiveSwitch(
  value: true,
  onChanged: (value) {
    print('Switch: $value');
  },
)
```

### AdaptiveSlider

<p align="center">
  <img src="https://github.com/berkaycatak/adaptive_platform_ui/raw/main/img/slider.gif" alt="Adaptive Slider" width="300"/>
</p>

```dart
AdaptiveSlider(
  value: 0.5,
  onChanged: (value) {
    print('Slider: $value');
  },
  min: 0.0,
  max: 1.0,
)
```

### AdaptiveCheckbox

```dart
AdaptiveCheckbox(
  value: true,
  onChanged: (value) {
    print('Checkbox: $value');
  },
)

// Tristate checkbox
AdaptiveCheckbox(
  value: null, // Can be true, false, or null
  tristate: true,
  onChanged: (value) {
    print('Checkbox: $value');
  },
)
```

### AdaptiveRadio

```dart
enum Options { option1, option2, option3 }
Options? _selectedOption = Options.option1;

AdaptiveRadio<Options>(
  value: Options.option1,
  groupValue: _selectedOption,
  onChanged: (Options? value) {
    setState(() {
      _selectedOption = value;
    });
  },
)
```

### AdaptiveCard

```dart
AdaptiveCard(
  padding: EdgeInsets.all(16),
  child: Text('Card Content'),
)

// Card with custom styling
AdaptiveCard(
  padding: EdgeInsets.all(16),
  color: Colors.blue.withValues(alpha: 0.1),
  borderRadius: BorderRadius.circular(20),
  elevation: 8, // Android only
  child: Column(
    children: [
      Text('Custom Card'),
      Text('With multiple elements'),
    ],
  ),
)
```

### AdaptiveBadge

```dart
AdaptiveBadge(
  count: 5,
  child: Icon(Icons.notifications),
)

// Badge with text label
AdaptiveBadge(
  label: 'NEW',
  backgroundColor: Colors.red,
  child: Icon(Icons.mail),
)

// Large badge
AdaptiveBadge(
  count: 99,
  isLarge: true,
  child: Icon(Icons.message),
)
```

### AdaptiveTooltip

```dart
AdaptiveTooltip(
  message: 'This is a tooltip',
  child: Icon(Icons.info),
)

// Tooltip positioned above
AdaptiveTooltip(
  message: 'Tooltip appears above',
  preferBelow: false,
  child: Icon(Icons.help),
)
```

### AdaptiveSnackBar

```dart
// Basic snackbar
AdaptiveSnackBar.show(
  context,
  message: 'Operation completed successfully!',
  type: AdaptiveSnackBarType.success,
)

// Snackbar with action button
AdaptiveSnackBar.show(
  context,
  message: 'File deleted',
  type: AdaptiveSnackBarType.info,
  action: 'Undo',
  onActionPressed: () {
    // Undo action
  },
)

// Custom duration
AdaptiveSnackBar.show(
  context,
  message: 'This will stay longer',
  duration: Duration(seconds: 8),
)

// Different types
AdaptiveSnackBar.show(context, message: 'Info', type: AdaptiveSnackBarType.info);
AdaptiveSnackBar.show(context, message: 'Success', type: AdaptiveSnackBarType.success);
AdaptiveSnackBar.show(context, message: 'Warning', type: AdaptiveSnackBarType.warning);
AdaptiveSnackBar.show(context, message: 'Error', type: AdaptiveSnackBarType.error);
```

**iOS**: Banner-style notification at the top with slide/fade animations, tap to dismiss, and icon indicators.
**Android**: Material SnackBar at the bottom with standard Material Design appearance.

### AdaptiveDatePicker

```dart
// Basic date picker
final selectedDate = await AdaptiveDatePicker.show(
  context: context,
  initialDate: DateTime.now(),
);

// Date picker with range
final selectedDate = await AdaptiveDatePicker.show(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(2020),
  lastDate: DateTime(2025),
);

// Date and time picker (iOS)
final selectedDateTime = await AdaptiveDatePicker.show(
  context: context,
  initialDate: DateTime.now(),
  mode: CupertinoDatePickerMode.dateAndTime,
);

if (selectedDate != null) {
  print('Selected: ${selectedDate.toString()}');
}
```

**iOS**: Uses `CupertinoDatePicker` in a modal bottom sheet with Cancel/Done buttons.
**Android**: Uses Material `DatePickerDialog`.

### AdaptiveTimePicker

```dart
// 12-hour format
final selectedTime = await AdaptiveTimePicker.show(
  context: context,
  initialTime: TimeOfDay.now(),
  use24HourFormat: false,
);

// 24-hour format
final selectedTime = await AdaptiveTimePicker.show(
  context: context,
  initialTime: TimeOfDay.now(),
  use24HourFormat: true,
);

if (selectedTime != null) {
  print('Selected: ${selectedTime.format(context)}');
}
```

**iOS**: Uses `CupertinoDatePicker` in time mode in a modal bottom sheet.
**Android**: Uses Material `TimePickerDialog`.

### AdaptiveListTile

```dart
// Basic list tile
AdaptiveListTile(
  title: Text('Profile'),
  subtitle: Text('View your profile'),
  hideBottomDivider: false, // Hide bottom border, useful for last item (iOS only)
  onTap: () {
    // Handle tap
  },
)

// List tile with leading and trailing
AdaptiveListTile(
  leading: Icon(Icons.person),
  title: Text('Profile'),
  subtitle: Text('View your profile'),
  trailing: Icon(Icons.chevron_right),
  onTap: () {
    // Handle tap
  },
)

// Selectable list tile
AdaptiveListTile(
  leading: Icon(Icons.star),
  title: Text('Favorite'),
  selected: true,
  trailing: Icon(Icons.check_circle),
  onTap: () {
    // Handle tap
  },
)

// List tile with custom trailing widget
AdaptiveListTile(
  title: Text('Enable Feature'),
  subtitle: Text('Toggle to enable'),
  trailing: AdaptiveSwitch(
    value: switchValue,
    onChanged: (value) {
      // Handle change
    },
  ),
)
```

**iOS**: Uses CupertinoListTile-like styling with bottom border separator.
**Android**: Uses Material `ListTile`.

### AdaptiveTextField

```dart
// Basic text field
AdaptiveTextField(
  placeholder: 'Enter your name',
  onChanged: (value) {
    print('Text: $value');
  },
)

// Text field with icons
AdaptiveTextField(
  placeholder: 'Search',
  prefixIcon: Icon(
    PlatformInfo.isIOS ? CupertinoIcons.search : Icons.search,
  ),
  suffixIcon: IconButton(
    icon: Icon(
      PlatformInfo.isIOS ? CupertinoIcons.clear : Icons.clear,
    ),
    onPressed: () {
      // Clear text
    },
  ),
)

// Password field
AdaptiveTextField(
  placeholder: 'Enter password',
  obscureText: true,
  prefixIcon: Icon(
    PlatformInfo.isIOS ? CupertinoIcons.lock : Icons.lock,
  ),
)

// Multiline text field
AdaptiveTextField(
  placeholder: 'Enter description',
  maxLines: 5,
  minLines: 3,
  keyboardType: TextInputType.multiline,
)
```

**iOS**: Uses `CupertinoTextField` with tertiarySystemBackground color and rounded corners.
**Android**: Uses Material `TextField` with outlined border.

### AdaptiveTextFormField

```dart
// Form with validation
Form(
  key: _formKey,
  child: Column(
    children: [
      AdaptiveTextFormField(
        placeholder: 'Email',
        keyboardType: TextInputType.emailAddress,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please enter your email';
          }
          if (!value.contains('@')) {
            return 'Please enter a valid email';
          }
          return null;
        },
        onSaved: (value) => _email = value,
      ),
      AdaptiveButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            _formKey.currentState!.save();
            // Process form
          }
        },
        label: 'Submit',
      ),
    ],
  ),
)
```

**iOS**: Uses custom `FormField` wrapper with `CupertinoTextField` for proper validation with error display.
**Android**: Uses Material `TextFormField`.

### AdaptiveFloatingActionButton

```dart
// Basic floating action button
AdaptiveFloatingActionButton(
  onPressed: () {},
  child: Icon(Icons.add),
)

// Mini FAB
AdaptiveFloatingActionButton(
  onPressed: () {},
  mini: true,
  child: Icon(Icons.edit),
)

// Custom colors
AdaptiveFloatingActionButton(
  onPressed: () {},
  backgroundColor: Colors.red,
  foregroundColor: Colors.white,
  child: Icon(Icons.favorite),
)
```

**iOS**: Circular button with custom shadow effects.
**Android**: Material `FloatingActionButton` with elevation.

### AdaptiveFormSection

```dart
// Basic form section
AdaptiveFormSection(
  header: Text('Personal Information'),
  footer: Text('Please provide accurate information'),
  children: [
    CupertinoFormRow(
      prefix: Text('Name'),
      child: AdaptiveTextField(placeholder: 'Enter name'),
    ),
    CupertinoFormRow(
      prefix: Text('Email'),
      child: AdaptiveTextField(placeholder: 'Enter email'),
    ),
  ],
)

// Inset grouped style
AdaptiveFormSection.insetGrouped(
  header: Text('Settings'),
  children: [
    CupertinoFormRow(
      prefix: Text('Notifications'),
      child: AdaptiveSwitch(value: true, onChanged: (v) {}),
    ),
  ],
)
```

**iOS**: Uses `CupertinoFormSection` with native iOS styling.
**Android**: Uses Material `Card` with similar grouped layout.

### AdaptiveExpansionTile

```dart
// Basic expansion tile
AdaptiveExpansionTile(
  title: Text('Settings'),
  children: [
    ListTile(title: Text('Option 1')),
    ListTile(title: Text('Option 2')),
  ],
)

// With leading and subtitle
AdaptiveExpansionTile(
  leading: Icon(Icons.settings),
  title: Text('Advanced Settings'),
  subtitle: Text('Configure advanced options'),
  initiallyExpanded: true,
  children: [
    ListTile(title: Text('Option 1')),
    ListTile(title: Text('Option 2')),
  ],
)

// With custom colors
AdaptiveExpansionTile(
  title: Text('Premium Features'),
  backgroundColor: Colors.amber.withValues(alpha: 0.1),
  iconColor: Colors.amber,
  onExpansionChanged: (expanded) {
    print('Expanded: $expanded');
  },
  children: [
    ListTile(title: Text('Feature 1')),
    ListTile(title: Text('Feature 2')),
  ],
)
```

**iOS**: Modern custom design with rounded corners, smooth shadows, animated chevron, and gradient separator.
**Android**: Material `ExpansionTile` with InkWell effects.

### AdaptiveTabBarView

Horizontal swipeable tab view with tabs at the top.

```dart
// Tab bar view at the top
AdaptiveTabBarView(
  tabs: ['Latest', 'Popular', 'Trending'],
  children: [
    LatestPage(),
    PopularPage(),
    TrendingPage(),
  ],
  onTabChanged: (index) {
    print('Tab changed to: $index');
  },
)
```

**iOS**: Uses `CupertinoSlidingSegmentedControl` for tab selection.
**Android**: Uses Material `TabBar` + `TabBarView`.

## Usage

### Button Styles

```dart
// Filled button (primary action)
AdaptiveButton(
  onPressed: () {},
  style: AdaptiveButtonStyle.filled,
  label: 'Filled',
)

// Tinted button (secondary action)
AdaptiveButton(
  onPressed: () {},
  style: AdaptiveButtonStyle.tinted,
  label: 'Tinted',
)

// Gray button (neutral action)
AdaptiveButton(
  onPressed: () {},
  style: AdaptiveButtonStyle.gray,
  label: 'Gray',
)

// Bordered button
AdaptiveButton(
  onPressed: () {},
  style: AdaptiveButtonStyle.bordered,
  label: 'Bordered',
)

// Plain text button
AdaptiveButton(
  onPressed: () {},
  style: AdaptiveButtonStyle.plain,
  label: 'Plain',
)
```

### Button Sizes

```dart
// Small button (28pt height on iOS)
AdaptiveButton(
  onPressed: () {},
  size: AdaptiveButtonSize.small,
  label: 'Small',
)

// Medium button (36pt height on iOS) - default
AdaptiveButton(
  onPressed: () {},
  size: AdaptiveButtonSize.medium,
  label: 'Medium',
)

// Large button (44pt height on iOS)
AdaptiveButton(
  onPressed: () {},
  size: AdaptiveButtonSize.large,
  label: 'Large',
)
```

### Custom Styling

```dart
AdaptiveButton(
  onPressed: () {},
  label: 'Custom Button',
  color: Colors.red,
  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
  borderRadius: BorderRadius.circular(16),
  minSize: Size(200, 50),
)
```

### Disabled State

```dart
AdaptiveButton(
  onPressed: () {},
  label: 'Disabled',
  enabled: false,
)
```

## Platform Detection

Use the `PlatformInfo` utility class to check platform and iOS version:

```dart
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';

// Check platform
if (PlatformInfo.isIOS) {
  print('Running on iOS');
}

if (PlatformInfo.isAndroid) {
  print('Running on Android');
}

// Check iOS version
if (PlatformInfo.isIOS26OrHigher()) {
  print('Using iOS 26+ features');
}

if (PlatformInfo.isIOS18OrLower()) {
  print('Using legacy iOS widgets');
}

// Get iOS version number
int version = PlatformInfo.iOSVersion; // e.g., 26

// Check version range
if (PlatformInfo.isIOSVersionInRange(24, 26)) {
  print('iOS version is between 24 and 26');
}

// Get platform description
String description = PlatformInfo.platformDescription; // e.g., "iOS 26"
```

## Installation

See [Requirements](#requirements) for the Flutter/Dart versions and iOS deployment target this
package needs.

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  adaptive_platform_ui: ^1.1.0
```

Then run:

```bash
flutter pub get
```

iOS needs a deployment target of 15.0 or higher. In `ios/Podfile`:

```ruby
platform :ios, '15.0'
```

## Migrating to 1.0.0

Most apps need two small steps, or none.

**1. Raise the iOS deployment target to 15.0.** Set `platform :ios, '15.0'` in
`ios/Podfile`, set the Runner target's iOS Deployment Target to 15.0 in Xcode,
then run `pod install`. Xcode 27 does not build below 15.0.

**2. Let the fixed toolbar in.** On iOS 26+ the native toolbar now lives above
the navigator instead of inside each page.

- If you use `AdaptiveApp` or `AdaptiveApp.router`, there is nothing to do.
- If you use `MaterialApp` or `CupertinoApp` directly, add the host once:

```dart
MaterialApp(
  builder: (context, child) => AdaptiveToolbarHost(child: child!),
  // ...
);
```

Without the host every page keeps drawing its own toolbar, exactly as before
1.0.0, so nothing breaks; you just do not get the fixed toolbar, and on iPhone
Duo the tab bar of a tab layout stays at the bottom instead of moving into
the vertical bar.

**Check these if they apply to you:**

- **Custom `leading`, `titleWidget` or `iconWidget`.** They are now built above
  the navigator. A widget that calls `Navigator.of(context)` with *its own*
  context no longer finds the page's navigator. Use the page's context:

```dart
// Before: a widget that looks the navigator up from its own context.
leading: const MyCloseButton(),

// After: capture the page's context in the callback.
leading: CupertinoButton(
  onPressed: () => Navigator.of(context).pop(), // the page's context
  child: const Icon(CupertinoIcons.xmark),
),
```

- **A scaffold that does not start at the top of the screen**, such as one
  pane of a side by side layout, should keep its own toolbar:

```dart
AdaptiveScaffold(
  useFixedToolbar: false,
  appBar: AdaptiveAppBar(title: 'Detail', useNativeToolbar: true),
  body: ...,
);
```

  Scaffolds inside a sheet, dialog or popup do this automatically.

- **`useHeroBackButton`** has no effect with the fixed toolbar: the back button
  already stays in place between pages.
- **Pages pushed without an `AdaptiveScaffold`** (a full screen image viewer,
  for example) show no toolbar, because no page owns it while they are in
  front.

## Migrating to material_ui / cupertino_ui

This package is now built on the standalone `material_ui` and `cupertino_ui` packages instead of
the Flutter SDK's built-in Material and Cupertino libraries (see [Requirements](#requirements)).
To upgrade:

- **Rewrite your Material and Cupertino imports.** Replace
  `import 'package:flutter/material.dart'` with `import 'package:material_ui/material_ui.dart'`,
  and `import 'package:flutter/cupertino.dart'` with `import 'package:cupertino_ui/cupertino_ui.dart'`.
  The two packages' types are not interchangeable with the SDK's, so a mixed import produces
  type errors at the boundary.
- **Pass `material_ui` / `cupertino_ui` types to `AdaptiveApp`.** `materialLightTheme` and
  `materialDarkTheme` take a `material_ui` `ThemeData`, `cupertinoLightTheme` and
  `cupertinoDarkTheme` take a `cupertino_ui` `CupertinoThemeData`, and `themeMode` takes the
  `material_ui` `ThemeMode`.
- **Use `localizationsDelegates: GlobalMaterialLocalizations.delegates`** (from `material_ui`) on
  `AdaptiveApp` — see [Important: Localization Setup](#important-localization-setup). It bundles
  the material, cupertino, and widgets delegates, so you no longer need to import
  `package:flutter_localizations/flutter_localizations.dart`. This replaces the
  `flutter_localizations` delegates: those register the SDK's localization types, which
  `material_ui` / `cupertino_ui` widgets don't read, so an app still relying on them finds no
  `MaterialLocalizations` for a non-English locale and throws.
- **Raise your Flutter SDK** to the floor in [Requirements](#requirements): the release in which
  Flutter officially introduced the opt-in to the standalone `material_ui` / `cupertino_ui`
  packages.

See Flutter's own
[breaking-change guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
for the full background on this split.

## Quick Start

### AdaptiveApp - Platform-Specific App Configuration

Use `AdaptiveApp` to automatically configure your app for each platform:

```dart
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveApp(
      title: 'My App',
      themeMode: ThemeMode.system,
      materialLightTheme: ThemeData.light(),
      materialDarkTheme: ThemeData.dark(),
      cupertinoLightTheme: const CupertinoThemeData(
        brightness: Brightness.light,
      ),
      cupertinoDarkTheme: const CupertinoThemeData(
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
    );
  }
}
```

**With Router Support (GoRouter, etc.):**

```dart
AdaptiveApp.router(
  routerConfig: router,
  title: 'My App',
  themeMode: ThemeMode.system,
  materialLightTheme: ThemeData.light(),
  materialDarkTheme: ThemeData.dark(),
  cupertinoLightTheme: const CupertinoThemeData(
    brightness: Brightness.light,
  ),
  cupertinoDarkTheme: const CupertinoThemeData(
    brightness: Brightness.dark,
  ),
)
```

**Key Features:**
- 🎨 Separate themes for Material (Android) and Cupertino (iOS)
- 🌓 Full theme mode support (light, dark, system)
- 🔄 Automatic platform detection
- 🚀 Router support via `AdaptiveApp.router()`
- 🛠️ Platform-specific callbacks for advanced configuration


## iOS 26 Native Features

When running on iOS 26+, widgets automatically use **native UIKit platform views** with Liquid Glass design:

### Platform Architecture
- **Native UIKit Views**: Uses `UiKitView` to render actual iOS 26 UIKit components
- **Platform Channels**: Bidirectional communication between Flutter and native iOS code
- **Liquid Glass Design**: Authentic iOS 26 visual effects rendered by UIKit
- **Zero Overhead**: No custom painting or emulation - pure native rendering

### Visual Features
- **Modern corner radius**: Native iOS 26 design language
- **Dynamic shadows**: Subtle multi-layer shadows
- **Spring animations**: Smooth spring damping with 0.95x scale on press
- **Native color system**: Uses iOS system colors with proper light/dark mode support
- **Liquid Glass effects**: Native iOS 26 translucency and blur effects
- **SF Symbols**: Native SF Symbol rendering with hierarchical color support

### Interaction
- **Press states**: Visual feedback with scale animation
- **Gesture handling**: Native UIKit gesture recognizers
- **Haptic feedback**: Medium impact feedback on interactions
- **Disabled states**: Proper opacity and interaction blocking

### Typography
- **SF Pro font**: Native iOS system font with proper weights
- **Dynamic Type**: Respects system font size settings
- **Weight**: Appropriate font weights for each component

## Example App

Run the example app to see all widgets in action:

```bash
cd example
flutter run
```

The example app includes:
- Platform information display
- All widget types showcase
- Interactive demos
- Style and size comparisons
- Dark mode support

### IOS26NativeSearchTabBar (EXPERIMENTAL) (Do not confuse it with a different widget, AdaptiveBottomNavigationBar.)

⚠️ **WARNING: This is a highly experimental feature with significant limitations. Only use for prototyping and demos.**

Native iOS 26+ search tab bar with UITabBarController that transforms the tab bar into a search bar when the search tab is selected.

```dart
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';

// Enable native search tab bar
await IOS26NativeSearchTabBar.enable(
  tabs: [
    const NativeTabConfig(
      title: 'Home',
      sfSymbol: 'house.fill',
    ),
    const NativeTabConfig(
      title: 'Search',
      sfSymbol: 'magnifyingglass',
      isSearchTab: true, // This tab transforms into search
    ),
    const NativeTabConfig(
      title: 'Profile',
      sfSymbol: 'person.fill',
    ),
  ],
  selectedIndex: 0,
  onTabSelected: (index) {
    print('Tab selected: $index');
  },
  onSearchQueryChanged: (query) {
    print('Search query: $query');
  },
  onSearchSubmitted: (query) {
    print('Search submitted: $query');
  },
  onSearchCancelled: () {
    print('Search cancelled');
  },
);

// Disable when done
await IOS26NativeSearchTabBar.disable();

// Programmatically show search
await IOS26NativeSearchTabBar.showSearch();
```

**Features:**
- ✨ Native UITabBarController integration
- 🔍 Search tab transforms into UISearchController
- 💎 iOS 26+ Liquid Glass effects
- 🎯 Method channel communication
- 📱 Native animations and gestures

**Known Issues & Limitations:**

This feature replaces Flutter's root view controller with a native UITabBarController, which creates fundamental architectural conflicts:

1. **Widget Lifecycle**: `initState`, `dispose`, and other lifecycle methods may not work correctly
2. **Navigation Stack**: `Navigator.pop()` and related methods become unreliable
3. **State Management**: Provider, Riverpod, Bloc, etc. may lose state or behave unpredictably
4. **Hot Reload**: Does not work properly - requires full app restart
5. **Memory Leaks**: Potential memory management issues between Flutter and UIKit
6. **Gesture Conflicts**: Native and Flutter gestures may interfere with each other
7. **Frame Synchronization**: Potential visual stuttering during transitions

**Why These Issues Occur:**

The feature attempts to merge two incompatible architectural philosophies:
- **Flutter**: Single-threaded, declarative, expects to own entire screen
- **UIKit**: Multi-threaded, imperative, view controller-based

When UITabBarController becomes root, Flutter engine still believes it owns the screen, creating a parent-child relationship neither framework was designed to handle.

**Recommendation:**
- ✅ Use for prototyping and concept validation
- ✅ Use for demos and presentations
- ❌ Do NOT use in production apps
- ❌ Do NOT rely on Flutter navigation when active
- ❌ Do NOT expect hot reload to work

For production apps, use Flutter's built-in `TabBar` or implement search within the existing navigation structure.

See the example app's Native Search Tab demo page for detailed technical explanation.

### NativeRootTabBar (iOS 27+)

A system tab bar: the whole Flutter view goes inside a real `UITabBarController`, so iOS draws and places the bar. You get the native Liquid Glass bar at the bottom, and on iPhone Duo the bar moves into the vertical bar with the native selection animation. It is opt-in and does not change `AdaptiveBottomNavigationBar` or `IOS26NativeSearchTabBar`.

`NativeRootTabBar` draws nothing in Flutter. Put it anywhere in the tab page, and show a Flutter tab bar where `NativeRootTabBar.isSupported` is false (Android, iOS before 27):

```dart
AdaptiveScaffold(
  bottomNavigationBar: NativeRootTabBar.isSupported
      ? null
      : AdaptiveBottomNavigationBar(
          items: destinations,
          selectedIndex: index,
          onTap: (value) => setState(() => index = value),
        ),
  body: Stack(
    children: [
      pages[index],
      if (NativeRootTabBar.isSupported)
        NativeRootTabBar(
          destinations: destinations,
          selectedIndex: index,
          onTap: (value) => setState(() => index = value),
          // Optional: a button beside the tabs, such as Create
          action: NativeTabAction(
            sfSymbol: 'plus',
            label: 'Create',
            onPressed: () {},
          ),
        ),
    ],
  ),
)
```

- Icons: SF Symbols (with `selectedIcon`), Flutter assets, and file or network images (shown as round avatars).
- Badges: `badgeText`, or `badgeCount` (99+ above 99), with `badgeColor` and `badgeTextColor`, like `AdaptiveBottomNavigationBar`.
- Colours: the selected tab takes the app's `CupertinoTheme` primary colour, or `selectedItemColor`. `unselectedItemColor` colours the other tabs' icons. Both follow light and dark mode.
- The bar hides while another route (page, sheet or dialog) covers the tab page.
- Do not use it together with `IOS26NativeSearchTabBar`: both put a tab bar controller at the window root.

---

## Widget Catalog

Currently available adaptive widgets:

- ✅ **AdaptiveApp** - Platform-specific app configuration with theme support and router
- ✅ **AdaptiveAppBar** - Centralized app bar configuration with custom navigation bar support
- ✅ **AdaptiveBottomNavigationBar** - Centralized bottom navigation configuration with custom tab bar support
- ✅ **AdaptiveScaffold** - Scaffold with optional native iOS 26 toolbar and tab bar
- ✅ **AdaptiveButton** - Buttons with iOS 26+ native designs
- ✅ **AdaptiveSegmentedControl** - Native segmented controls
- ✅ **AdaptiveSwitch** - Native switches
- ✅ **AdaptiveSlider** - Native sliders
- ✅ **AdaptiveCheckbox** - Checkboxes with adaptive styling
- ✅ **AdaptiveRadio** - Radio button groups with adaptive styling
- ✅ **AdaptiveCard** - Cards with platform-specific styling
- ✅ **AdaptiveBadge** - Notification badges with adaptive styling
- ✅ **AdaptiveTooltip** - Platform-specific tooltips
- ✅ **AdaptiveSnackBar** - Platform-specific notification snackbars
- ✅ **AdaptiveAlertDialog** - Native alert dialogs with text input support
- ✅ **AdaptiveBottomSheet** - Modal bottom sheets with detents, Liquid Glass on iOS 26+
- ✅ **AdaptiveContextMenu** - Long-press context menus, Liquid Glass `UIMenu` on iOS 26+
- ✅ **AdaptivePopupMenuButton** - Native popup menus
- ✅ **AdaptiveDatePicker** - Platform-specific date selection dialogs
- ✅ **AdaptiveTimePicker** - Platform-specific time selection dialogs
- ✅ **AdaptiveListTile** - Platform-specific list item tiles
- ✅ **AdaptiveTextField** - Platform-specific text input fields
- ✅ **AdaptiveTextFormField** - Platform-specific form fields with validation
- ✅ **AdaptiveFloatingActionButton** - Platform-specific circular action buttons
- ✅ **AdaptiveFormSection** - Grouped form sections with headers and footers
- ✅ **AdaptiveExpansionTile** - Modern expandable/collapsible content
- ✅ **AdaptiveTabBarView** - Horizontal swipeable tab bar view
- ⚠️ **IOS26NativeSearchTabBar** - EXPERIMENTAL native search tab bar (iOS 26+ only)

## Design Philosophy

This package follows Apple's Human Interface Guidelines for iOS and Material Design guidelines for Android. The goal is to provide:

1. **Native Look & Feel**: Widgets that feel at home on each platform
2. **Zero Configuration**: Automatic platform detection and adaptation
3. **Version Awareness**: Leverage new platform features while maintaining backward compatibility
4. **Consistency**: Unified API across platforms
5. **Customization**: Allow overrides when needed

## iOS Version Support

- **iOS 26+**: Modern native iOS 26 designs
- **iOS 18 and below**: Traditional Cupertino widgets
- **Automatic fallback**: Seamless degradation for older versions

## Requirements

- Flutter SDK: `>=3.47.0`
- Dart SDK: `^3.12.0`
- iOS deployment target: 15.0 or higher

This package is built on the standalone `material_ui` and `cupertino_ui` packages (Flutter 3.47
decoupled the Material and Cupertino design systems from the SDK). Your app must import Material
and Cupertino widgets from `package:material_ui/material_ui.dart` and
`package:cupertino_ui/cupertino_ui.dart` rather than `package:flutter/material.dart` and
`package:flutter/cupertino.dart`. Those are distinct Dart types despite the identical names, so
mixing them produces type errors at the boundary. See Flutter's
[breaking-change guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
for details.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Inspired by cupertino_native
- Design guidelines from Apple's Human Interface Guidelines
- Material Design guidelines from Google

## Contributors

Thanks to all contributors who helped improve this package!

<a href="https://github.com/berkaycatak/adaptive_platform_ui/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=berkaycatak/adaptive_platform_ui" />
</a>

## Author

Berkay Çatak

## Support

- 💬 **[Discussions](https://github.com/berkaycatak/adaptive_platform_ui/discussions)** - Ask questions, share ideas, and showcase your projects
- 🐛 **[Issues](https://github.com/berkaycatak/adaptive_platform_ui/issues)** - Report bugs and request features
- 📖 **[Contributing Guide](.github/CONTRIBUTING.md)** - Learn how to contribute
