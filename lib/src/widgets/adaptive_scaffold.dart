import 'package:adaptive_platform_ui/src/widgets/ios26/ios26_native_tab_bar.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../platform/platform_info.dart';
import '../style/sf_symbol.dart';
import 'adaptive_app_bar.dart';
import 'adaptive_badge.dart';
import 'adaptive_bottom_navigation_bar.dart';
import 'adaptive_button.dart';
import 'ios26/ios26_scaffold.dart';
import '../toolbar/toolbar_backdrop.dart';
import '../toolbar/toolbar_chrome_scope.dart';
import '../toolbar/toolbar_registry.dart';

/// Navigation destination for bottom navigation
class AdaptiveNavigationDestination {
  const AdaptiveNavigationDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.isSearch = false,
    this.badgeCount,
    this.badgeText,
    this.badgeColor,
    this.badgeTextColor,
    this.addSpacerAfter = false,
  });

  /// Icon to display.
  ///
  /// Supported values include:
  /// - SF Symbol name `String` for iOS native paths
  /// - `IconData`
  /// - `Widget`
  /// - `ImageProvider` such as `AssetImage`, `FileImage`, or `NetworkImage`
  final dynamic icon;

  /// Label text for the destination
  final String label;

  /// Optional selected state icon.
  ///
  /// Accepts the same value types as [icon], including an SF Symbol name
  /// `String` (e.g. `magazine.fill`) which the iOS 26+ native tab bar applies
  /// when the destination is selected. Falls back to [icon] when null.
  final dynamic selectedIcon;

  /// Whether this is a search tab (iOS 26+)
  /// Search tabs are visually separated and transform into a search field
  final bool isSearch;

  /// Badge count to display on the tab (null means no badge)
  /// On iOS 26+: Uses native UITabBarItem.badgeValue
  /// On iOS <26 and Android: Uses AdaptiveBadge widget
  final int? badgeCount;

  /// Arbitrary badge text, such as "NEW", "!" or a glyph. Takes precedence
  /// over [badgeCount] when non-null.
  ///
  /// - iOS 26+: `UITabBarItem.badgeValue`
  /// - iOS <26 and Android: the label of the [AdaptiveBadge] drawn on the icon
  ///
  /// Tip: combine `badgeText: "●"` with a transparent [badgeColor] and a
  /// [badgeTextColor] to render a dot indicator without a pill background.
  final String? badgeText;

  /// Badge background color. Null means the platform default (system red).
  /// A transparent color removes the pill background, e.g. for a dot.
  ///
  /// - iOS 26+: `UITabBarItem.badgeColor`
  /// - iOS <26 and Android: [AdaptiveBadge.backgroundColor]
  final Color? badgeColor;

  /// Badge text color. Null means the platform default (white).
  ///
  /// - iOS 26+: the badge's text attributes
  /// - iOS <26 and Android: [AdaptiveBadge.textColor]
  final Color? badgeTextColor;

  /// Whether this destination shows a badge on any platform.
  bool get hasBadge =>
      (badgeText != null && badgeText!.isNotEmpty) ||
      (badgeCount != null && badgeCount! > 0);

  /// [child] with this destination's badge drawn on it, for the iOS <26 and
  /// Android tab bars. The native iOS 26+ bar draws its own badge.
  Widget wrapWithBadge(Widget child) => AdaptiveBadge(
    label: badgeText,
    count: badgeText == null ? badgeCount : null,
    backgroundColor: badgeColor,
    textColor: badgeTextColor,
    child: child,
  );

  /// Add flexible space after this tab item (iOS 26+ only)
  /// Useful for creating grouped tabs (e.g., left group and right group)
  /// Only applies to iOS 26+ native tab bar
  final bool addSpacerAfter;
}

/// Tab bar minimize behavior for iOS 26+
enum TabBarMinimizeBehavior {
  /// Never minimize the tab bar
  never,

  /// Minimize when scrolling down
  onScrollDown,

  /// Minimize when scrolling up
  onScrollUp,

  /// Let the system decide
  automatic,
}

/// An adaptive scaffold that renders platform-specific navigation
class AdaptiveScaffold extends StatefulWidget {
  const AdaptiveScaffold({
    super.key,
    this.appBar,
    this.bottomNavigationBar,
    this.body,
    this.resizeToAvoidBottomInset,
    this.floatingActionButton,
    this.minimizeBehavior = TabBarMinimizeBehavior.automatic,
    this.enableBlur = true,
    this.enableToolbarGradient = true,
    this.extendBodyBehindAppBar = false,
    this.extendBody = false,
    this.backgroundColor,
    this.drawer,
    this.endDrawer,
    this.drawerScrimColor,
    this.onDrawerChanged,
    this.onEndDrawerChanged,
    this.drawerEnableOpenDragGesture = true,
    this.endDrawerEnableOpenDragGesture = true,
    this.scaffoldKey,
    this.useHeroBackButton = true,
    this.useFixedToolbar = true,
    this.tabBarHidden = false,
  });

  /// App bar configuration
  /// If null, no app bar or toolbar will be shown
  final AdaptiveAppBar? appBar;

  /// Bottom navigation bar configuration
  /// If null, no bottom navigation will be shown
  final AdaptiveBottomNavigationBar? bottomNavigationBar;

  /// Body widget
  final Widget? body;

  /// Whether the scaffold should resize when the on-screen keyboard appears.
  ///
  /// When null, each platform path uses its existing default behavior.
  /// Set to `false` to keep bottom navigation pinned while the keyboard
  /// overlays content, such as on iOS tab-based layouts.
  final bool? resizeToAvoidBottomInset;

  /// Floating action button (Material only)
  final Widget? floatingActionButton;

  /// Tab bar minimize behavior (iOS 26+ only)
  /// Controls how the tab bar minimizes when scrolling
  final TabBarMinimizeBehavior minimizeBehavior;

  /// Enable Liquid Glass blur effect behind tab bar (iOS 26+ only)
  /// When enabled, content behind the tab bar will be blurred
  final bool enableBlur;

  /// @deprecated No longer used. iOS 26+ uses native scroll edge effects.
  /// This parameter is kept for backwards compatibility but has no effect.
  final bool enableToolbarGradient;

  /// Whether to extend the body behind the app bar (iOS only)
  /// When true, the body will extend behind the app bar, allowing for
  /// immersive content. When false, the body will start below the app bar.
  final bool extendBodyBehindAppBar;

  /// Whether the body extends under [bottomNavigationBar] on Android and on
  /// iOS 18 and below, like [Scaffold.extendBody]. Set it when the bar is
  /// a custom floating one with margins, so the body shows through them
  /// instead of the scaffold background (#144). On iOS 26+ the body already
  /// sits under the native tab bar. On the open iPhone Duo it also lets the
  /// body run under the strip that holds the vertical bar; the strip stays
  /// in the body's `MediaQuery.padding`, so a `SafeArea` still avoids it
  /// (#190).
  final bool extendBody;

  /// Background colour of the page on every platform. Null keeps the
  /// platform default: the Material or Cupertino theme's scaffold colour
  /// (#60, #95). An opaque colour also sets the status bar style to
  /// contrast with it, so a dark page in a light theme keeps a readable
  /// status bar (#77).
  final Color? backgroundColor;

  /// A panel displayed to the side of the body, often hidden on mobile.
  /// On Android, passed directly to the Material Scaffold.
  /// On iOS/iOS 26+, wrapped with a transparent Material Scaffold for drawer behavior.
  /// Open programmatically via `Scaffold.of(context).openDrawer()`.
  final Widget? drawer;

  /// A panel displayed on the opposite side of the drawer.
  /// Open programmatically via `Scaffold.of(context).openEndDrawer()`.
  final Widget? endDrawer;

  /// The color to use for the scrim that obscures the content behind the drawer.
  final Color? drawerScrimColor;

  /// Called when the drawer is opened or closed.
  final DrawerCallback? onDrawerChanged;

  /// Called when the end drawer is opened or closed.
  final DrawerCallback? onEndDrawerChanged;

  /// Whether to enable the drag gesture to open the drawer.
  final bool drawerEnableOpenDragGesture;

  /// Whether to enable the drag gesture to open the end drawer.
  final bool endDrawerEnableOpenDragGesture;

  /// A key to use for the internal [Scaffold] that provides drawer behavior.
  /// Use this to open the drawer programmatically via
  /// `scaffoldKey.currentState?.openDrawer()`.
  final GlobalKey<ScaffoldState>? scaffoldKey;

  /// Whether to use Hero animation for the back button on iOS 26+
  /// When true, the back button stays pinned during page transitions.
  /// Only affects iOS 26+. Defaults to true.
  final bool useHeroBackButton;

  /// Whether this page hands its app bar to the fixed toolbar that
  /// [AdaptiveApp] keeps above the navigator on iOS 26+ (see
  /// [AdaptiveToolbarHost]). Defaults to true.
  ///
  /// Set it to false for a scaffold that does not fill the screen from the
  /// top, such as one pane of a side by side layout: the fixed toolbar sits at
  /// the top of the app, so such a page should keep drawing a toolbar of its
  /// own, where it is. Scaffolds shown in a sheet, dialog or popup (any route
  /// that is not a page) do this automatically.
  final bool useFixedToolbar;

  /// Whether to hide the native tab bar (iOS 26+ only).
  /// Use this to hide the tab bar when showing modal bottom sheets
  /// to prevent native platform views from bleeding through.
  final bool tabBarHidden;

  @override
  State<AdaptiveScaffold> createState() => _AdaptiveScaffoldState();
}

class _AdaptiveScaffoldState extends State<AdaptiveScaffold> {
  final GlobalKey<_MinimizableTabBarState> _tabBarKey =
      GlobalKey<_MinimizableTabBarState>();

  /// The fixed toolbar chrome this page publishes its app bar to, if an
  /// [AdaptiveToolbarHost] is installed above the navigator.
  ToolbarRegistry? _toolbarRegistry;

  // Remember the scrollable on layout so a newly selected hard style can
  // read its current offset, even when the body uses its own controller.
  WeakReference<ScrollableState>? _scrollable;
  bool _scrolledUnder = false;
  bool get _usesHardEdge =>
      widget.appBar?.scrollEdgeEffectStyle ==
      AdaptiveScrollEdgeEffectStyle.hard;

  bool _contentUnderTop(ScrollMetrics metrics) =>
      switch (metrics.axisDirection) {
        AxisDirection.down => metrics.extentBefore > 0,
        AxisDirection.up => metrics.extentAfter > 0,
        _ => false,
      };

  bool _onScrollMetrics(ScrollMetricsNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final source = notification.context;
    if (source.findAncestorStateOfType<_AdaptiveScaffoldState>() != this) {
      return false;
    }
    final scrollable = source.findAncestorStateOfType<ScrollableState>();
    _scrollable = scrollable == null ? null : WeakReference(scrollable);
    if (_usesHardEdge) _updateScrolledUnder(notification.metrics);
    return false;
  }

  bool _onScrollUpdate(ScrollUpdateNotification notification) {
    if (notification.depth == 0 &&
        notification.metrics.axis == Axis.vertical &&
        notification.context
                ?.findAncestorStateOfType<_AdaptiveScaffoldState>() ==
            this) {
      _updateScrolledUnder(notification.metrics);
    }
    return false;
  }

  void _updateScrolledUnder(ScrollMetrics metrics) {
    final scrolledUnder = _contentUnderTop(metrics);
    if (_scrolledUnder == scrolledUnder) return;
    setState(() => _scrolledUnder = scrolledUnder);
    _syncToolbarEntry();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncToolbarEntry();
  }

  @override
  void didUpdateWidget(AdaptiveScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appBar?.scrollEdgeEffectStyle !=
        widget.appBar?.scrollEdgeEffectStyle) {
      final scrollable = _scrollable?.target;
      _scrolledUnder =
          _usesHardEdge &&
          scrollable != null &&
          scrollable.mounted &&
          scrollable.position.hasContentDimensions &&
          _contentUnderTop(scrollable.position);
    }
    if (oldWidget.appBar != widget.appBar ||
        oldWidget.backgroundColor != widget.backgroundColor ||
        oldWidget.useFixedToolbar != widget.useFixedToolbar ||
        oldWidget.tabBarHidden != widget.tabBarHidden ||
        oldWidget.bottomNavigationBar != widget.bottomNavigationBar) {
      _syncToolbarEntry();
    }
  }

  @override
  void dispose() {
    _toolbarRegistry?.remove(this);
    super.dispose();
  }

  /// Publishes this page's app bar to the fixed toolbar chrome.
  ///
  /// Reading [ModalRoute.of], `TickerMode.of` and [Visibility.of] here
  /// registers dependencies on the route's live status and on the page's
  /// visibility, so this re-runs exactly when the page stops (or starts) being
  /// the current route, or is hidden/shown by a tab switch: the moments the
  /// chrome has to pick another page's items. No-op when no host is installed.
  ///
  /// Both visibility signals are needed because tab containers hide pages
  /// differently: GoRouter's `StatefulShellRoute.indexedStack` and
  /// `CupertinoTabScaffold` use `Offstage` + a disabled [TickerMode], while a
  /// plain [IndexedStack] uses [Visibility.maintain], which keeps tickers
  /// enabled and is only observable through [Visibility.of].
  /// Whether this scaffold's toolbar belongs in the fixed chrome: it asked
  /// for it and it is a page. A sheet or dialog is not at the top of the
  /// screen, so a scaffold inside one keeps its own toolbar.
  bool _usesFixedToolbar(BuildContext context) {
    if (!widget.useFixedToolbar) return false;
    final route = ModalRoute.of(context);
    return route == null || route is PageRoute;
  }

  /// The tab bar the fixed chrome may draw in the iPhone Duo trailing bar:
  /// only the native one. A custom `CupertinoTabBar` or bottom widget
  /// (`useNativeBottomBar: false`) is the app's own and stays where it is.
  AdaptiveBottomNavigationBar? get _tabBarForChrome {
    final bar = widget.bottomNavigationBar;
    if (bar == null || widget.tabBarHidden || !bar.useNativeBottomBar) {
      return null;
    }
    if (bar.items == null || bar.selectedIndex == null || bar.onTap == null) {
      return null;
    }
    return bar;
  }

  bool _tabsInTrailingBar(BuildContext context) =>
      _usesFixedToolbar(context) &&
      (ToolbarChromeScope.maybeOf(context)?.hostsDuoControls ?? false);

  void _syncToolbarEntry() {
    final registry = ToolbarRegistry.maybeOf(context);
    if (registry == null) return;
    if (!_usesFixedToolbar(context)) {
      _toolbarRegistry?.remove(this);
      _toolbarRegistry = null;
      return;
    }
    _toolbarRegistry = registry;
    final navigator = Navigator.maybeOf(context);
    // Routes of the navigators around this page's own one (tabs, shell
    // routes). `Navigator.maybeOf` would hand a navigator's context straight
    // back to itself, so step to its ancestor explicitly.
    final enclosingRoutes = <ModalRoute<Object?>>[];
    var outer = navigator?.context;
    while (outer != null) {
      final route = ModalRoute.of(outer);
      if (route == null) break;
      enclosingRoutes.add(route);
      outer = outer.findAncestorStateOfType<NavigatorState>()?.context;
    }
    registry.upsert(
      ToolbarEntry(
        id: this,
        appBar: widget.appBar,
        scrolledUnder: _scrolledUnder,
        softEdgeSurface:
            widget.appBar?.scrollEdgeEffectStyle ==
                AdaptiveScrollEdgeEffectStyle.soft
            ? resolveToolbarSurface(context, widget.backgroundColor)
            : null,
        hardEdge: _usesHardEdge
            ? resolveHardEdge(context, widget.backgroundColor)
            : null,
        route: ModalRoute.of(context),
        navigator: navigator,
        enclosingRoutes: enclosingRoutes,
        titleOverlay: _buildIOS26TitleOverlay(),
        // `TickerMode.valuesOf` replaces this, but only exists in Flutter
        // releases after 3.35; `of` works on every supported version.
        // ignore: deprecated_member_use
        visible: TickerMode.of(context) && Visibility.of(context),
        shownInPlace: Visibility.of(context),
        tabBar: _tabBarForChrome,
      ),
    );
  }

  /// Builds the app bar title area, optionally with a subtitle below it.
  ///
  /// Returns [AdaptiveAppBar.titleWidget] verbatim when provided; otherwise a
  /// title (plus subtitle when set). When [nativeTitleFallback] is true the
  /// plain-title case returns null so the iOS 26 native toolbar can render the
  /// title itself; the other paths return a plain `Text` instead.
  Widget? _buildAppBarTitle({
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    TextStyle? titleStyle,
    double subtitleFontSize = 12,
    Color? subtitleColor,
    bool nativeTitleFallback = false,
  }) {
    if (widget.appBar?.titleWidget != null) return widget.appBar!.titleWidget;
    final title = widget.appBar?.title;
    if (title == null) return null;
    final subtitle = widget.appBar?.subtitle;
    if (subtitle == null || subtitle.isEmpty) {
      return nativeTitleFallback ? null : Text(title, style: titleStyle);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(title, style: titleStyle),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: subtitleFontSize,
            fontWeight: FontWeight.normal,
            color: subtitleColor,
          ),
        ),
      ],
    );
  }

  /// iOS 26+ native toolbar title overlay. The native title is a plain string,
  /// so a subtitle (or custom widget) is drawn as a Flutter overlay instead.
  /// Colors resolve from the ambient brightness so the overlay matches the
  /// native title in light and dark mode.
  Widget? _buildIOS26TitleOverlay() {
    return _buildAppBarTitle(
      nativeTitleFallback: true,
      titleStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: CupertinoColors.label.resolveFrom(context),
      ),
      subtitleColor: CupertinoColors.secondaryLabel.resolveFrom(context),
    );
  }

  Widget _wrapWithDrawerIfNeeded(Widget child) {
    if (widget.drawer == null && widget.endDrawer == null) {
      return child;
    }
    return Scaffold(
      key: widget.scaffoldKey,
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      body: child,
      drawer: widget.drawer,
      endDrawer: widget.endDrawer,
      drawerScrimColor: widget.drawerScrimColor,
      onDrawerChanged: widget.onDrawerChanged,
      onEndDrawerChanged: widget.onEndDrawerChanged,
      drawerEnableOpenDragGesture: widget.drawerEnableOpenDragGesture,
      endDrawerEnableOpenDragGesture: widget.endDrawerEnableOpenDragGesture,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget page = _buildPage(context);
    if (widget.appBar?.useNativeToolbar == true &&
        PlatformInfo.isIOS26OrHigher()) {
      page = NotificationListener<ScrollMetricsNotification>(
        onNotification: _onScrollMetrics,
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: _usesHardEdge ? _onScrollUpdate : null,
          child: page,
        ),
      );
    }
    final bg = widget.backgroundColor;
    if (bg == null || bg.a < 0.5) return page;
    // A page that sets its own background keeps the status bar legible
    // over it, whatever the app theme says: light icons on a dark page and
    // dark icons on a light one. Pages without a colour follow the theme
    // through AdaptiveApp, and an inner AnnotatedRegion still wins (#77).
    final dark = ThemeData.estimateBrightnessForColor(bg) == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: page,
    );
  }

  Widget _buildPage(BuildContext context) {
    final useNativeToolbar = widget.appBar?.useNativeToolbar ?? false;
    final useNativeBottomBar =
        widget.bottomNavigationBar?.useNativeBottomBar ?? true;

    // iOS 26+ with native toolbar enabled - Use IOS26Scaffold
    if (PlatformInfo.isIOS26OrHigher() && useNativeToolbar) {
      // The body is the app's own tab switcher (an `IndexedStack`, a
      // `StatefulNavigationShell`, `pages[index]`...), so it is mounted
      // exactly once. Earlier versions built one copy per tab, which ran
      // every page's `initState` once per destination (#76).
      List<Widget> childrenList = [widget.body ?? const SizedBox.shrink()];

      // Wrap children with Stack if floatingActionButton is provided
      if (widget.floatingActionButton != null) {
        final hasBottomNav =
            widget.bottomNavigationBar?.items != null &&
            widget.bottomNavigationBar!.items!.isNotEmpty;
        childrenList = childrenList.map((child) {
          return Stack(
            children: [
              child,
              Positioned(
                right: 16,
                bottom: hasBottomNav ? 96 : 96, // Add space for native tab bar
                child: widget.floatingActionButton!,
              ),
            ],
          );
        }).toList();
      }

      return _wrapWithDrawerIfNeeded(
        IOS26Scaffold(
          bottomNavigationBar: widget.bottomNavigationBar,
          title: widget.appBar?.title,
          actions: widget.appBar?.actions,
          leading: widget.appBar?.leading,
          tintColor: widget.appBar?.tintColor,
          backdropStyle: visibleToolbarBackdrop(
            widget.appBar!.scrollEdgeEffectStyle,
            scrolledUnder: _scrolledUnder,
          ),
          titleWidget: _buildIOS26TitleOverlay(),
          minimizeBehavior: widget.minimizeBehavior,
          enableBlur: widget.enableBlur,
          backgroundColor: widget.backgroundColor,
          useHeroBackButton: widget.useHeroBackButton,
          useFixedToolbar: _usesFixedToolbar(context),
          tabBarHidden: widget.tabBarHidden,
          resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
          extendBody: widget.extendBody,
          children: childrenList,
        ),
      );
    }

    // iOS <26 (iOS 18 and below) OR iOS 26+ with useNativeToolbar: false
    // Use CupertinoPageScaffold with CupertinoTabBar if destinations provided
    if (PlatformInfo.isIOS) {
      Widget? effectiveLeading = widget.appBar?.leading;

      if (widget.bottomNavigationBar?.items != null &&
          widget.bottomNavigationBar!.items!.isNotEmpty &&
          widget.bottomNavigationBar!.selectedIndex != null &&
          widget.bottomNavigationBar!.onTap != null) {
        // Tab-based navigation

        // Determine which navigation bar to use
        ObstructingPreferredSizeWidget? navigationBar;

        // Priority 1: Custom CupertinoNavigationBar (if provided and useNativeToolbar is false)
        if (widget.appBar?.cupertinoNavigationBar != null) {
          navigationBar =
              widget.appBar!.cupertinoNavigationBar
                  as ObstructingPreferredSizeWidget;
        }
        // Priority 2: Build from title, actions, leading (if appBar has content)
        else if (widget.appBar != null &&
            (widget.appBar!.title != null ||
                (widget.appBar!.actions != null &&
                    widget.appBar!.actions!.isNotEmpty) ||
                effectiveLeading != null ||
                (Navigator.maybeOf(context)?.canPop() ?? false))) {
          navigationBar = CupertinoNavigationBar(
            automaticallyImplyLeading:
                PlatformInfo.isIOS26OrHigher() && useNativeToolbar
                ? false
                : true, // Let CupertinoNavigationBar handle back button naturally
            middle: _buildAppBarTitle(),
            trailing:
                widget.appBar!.actions != null &&
                    widget.appBar!.actions!.isNotEmpty
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: widget.appBar!.actions!.map((action) {
                      Widget actionChild;
                      if (action.title != null) {
                        actionChild = Text(action.title!);
                      } else if (action.iconWidget != null) {
                        actionChild = action.iconWidget!;
                      } else if (action.imageWidget != null) {
                        actionChild = action.imageWidget!;
                      } else if (action.icon != null) {
                        actionChild = Icon(action.icon!);
                      } else {
                        actionChild = const Icon(CupertinoIcons.circle);
                      }
                      actionChild = action.wrapWithBadge(actionChild);
                      return Builder(
                        builder: (context) => CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => action.press(context),
                          child: actionChild,
                        ),
                      );
                    }).toList(),
                  )
                : null,
            leading: effectiveLeading,
          );
        }

        // Determine which tab bar to use based on platform and configuration
        Widget? tabBar;

        // iOS 26+ with useNativeBottomBar=true -> Use native tab bar
        if (PlatformInfo.isIOS26OrHigher() && useNativeBottomBar) {
          tabBar = _MinimizableTabBar(
            key: _tabBarKey,
            selectedIndex: widget.bottomNavigationBar!.selectedIndex!,
            onTap: widget.bottomNavigationBar!.onTap!,
            destinations: widget.bottomNavigationBar!.items!,
            minimizeBehavior: widget.minimizeBehavior,
            enableBlur: widget.enableBlur,
            selectedItemColor: widget.bottomNavigationBar!.selectedItemColor,
            unselectedItemColor:
                widget.bottomNavigationBar!.unselectedItemColor,
            hidden: widget.tabBarHidden,
          );
        }
        // iOS 26+ with useNativeBottomBar=false OR iOS <26
        else {
          // Priority 1: Custom CupertinoTabBar (if provided)
          if (widget.bottomNavigationBar!.cupertinoTabBar != null) {
            tabBar = widget.bottomNavigationBar!.cupertinoTabBar;
          }
          // Priority 2: Build from items
          else {
            final unselectedColor =
                widget.bottomNavigationBar!.unselectedItemColor;

            tabBar = CupertinoTabBar(
              currentIndex: widget.bottomNavigationBar!.selectedIndex!,
              onTap: widget.bottomNavigationBar!.onTap!,
              activeColor: widget.bottomNavigationBar!.selectedItemColor,
              items: widget.bottomNavigationBar!.items!.map((dest) {
                Widget iconWidget = _buildNavigationIconWidget(
                  rawIcon: dest.icon,
                  color: unselectedColor,
                  platform: TargetPlatform.iOS,
                );

                Widget activeIconWidget = _buildNavigationIconWidget(
                  rawIcon: dest.selectedIcon ?? dest.icon,
                  platform: TargetPlatform.iOS,
                );

                if (dest.hasBadge) {
                  iconWidget = dest.wrapWithBadge(iconWidget);
                  activeIconWidget = dest.wrapWithBadge(activeIconWidget);
                }

                return BottomNavigationBarItem(
                  icon: iconWidget,
                  activeIcon: activeIconWidget,
                  label: dest.label,
                );
              }).toList(),
            );
          }
        }

        // Wrap body with Stack if floatingActionButton is provided
        Widget bodyWidget = Column(
          children: [
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  // Forward scroll notifications to _MinimizableTabBar state (iOS 26+ native only)
                  if (PlatformInfo.isIOS26OrHigher() && useNativeBottomBar) {
                    _tabBarKey.currentState?.handleScrollNotification(
                      notification,
                    );
                  }
                  return false; // Let it bubble up
                },
                child: PlatformInfo.isIOS26OrHigher() && useNativeBottomBar
                    ? Stack(
                        children: [
                          widget.body ?? const SizedBox.shrink(),
                          // On iPhone Duo the fixed chrome shows the tabs at
                          // the bottom of the trailing bar instead, so the
                          // bottom bar is not built at all.
                          if (!_tabsInTrailingBar(context))
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: tabBar!,
                            ),
                        ],
                      )
                    : widget.body ?? const SizedBox.shrink(),
              ),
            ),
            // Show tab bar at bottom for non-native cases
            if (!PlatformInfo.isIOS26OrHigher() || !useNativeBottomBar) tabBar!,
          ],
        );

        if (widget.floatingActionButton != null) {
          bodyWidget = Stack(
            children: [
              bodyWidget,
              Positioned(
                right: 16,
                bottom: (!PlatformInfo.isIOS26OrHigher() || !useNativeBottomBar)
                    ? 96
                    : 16, // Add space for tab bar if not native
                child: widget.floatingActionButton!,
              ),
            ],
          );
        }

        // Wrap body with DefaultTextStyle to ensure proper text color based on brightness
        final brightness = MediaQuery.platformBrightnessOf(context);
        final textColor = brightness == Brightness.dark
            ? CupertinoColors.white
            : CupertinoColors.black;

        bodyWidget = DefaultTextStyle(
          style: TextStyle(
            color: textColor,
            fontSize: 17, // iOS default
          ),
          child: bodyWidget,
        );

        // When the native tab bar is rendered via Stack + Positioned(bottom:0),
        // disable resizeToAvoidBottomInset so the keyboard covers the tab bar
        // instead of pushing it above.
        final hasNativeTabBar =
            PlatformInfo.isIOS26OrHigher() &&
            useNativeBottomBar &&
            tabBar != null;

        return _wrapWithDrawerIfNeeded(
          CupertinoPageScaffold(
            resizeToAvoidBottomInset:
                widget.resizeToAvoidBottomInset ?? !hasNativeTabBar,
            navigationBar: navigationBar,
            child: bodyWidget,
          ),
        );
      }

      // Simple page without tabs

      // Determine which navigation bar to use
      ObstructingPreferredSizeWidget? navigationBar;

      // Priority 1: Custom CupertinoNavigationBar (if provided and useNativeToolbar is false)
      if (widget.appBar?.cupertinoNavigationBar != null) {
        navigationBar =
            widget.appBar!.cupertinoNavigationBar
                as ObstructingPreferredSizeWidget;
      }
      // Priority 2: Build from title, actions, leading (if appBar has content)
      else if (widget.appBar != null &&
          (widget.appBar!.title != null ||
              widget.appBar!.titleWidget != null ||
              (widget.appBar!.actions != null &&
                  widget.appBar!.actions!.isNotEmpty) ||
              effectiveLeading != null ||
              (Navigator.maybeOf(context)?.canPop() ?? false))) {
        navigationBar = CupertinoNavigationBar(
          automaticallyImplyLeading:
              PlatformInfo.isIOS26OrHigher() && useNativeToolbar
              ? false
              : true, // Let CupertinoNavigationBar handle back button naturally
          middle: _buildAppBarTitle(),
          trailing:
              widget.appBar!.actions != null &&
                  widget.appBar!.actions!.isNotEmpty
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: widget.appBar!.actions!.map((action) {
                    Widget actionChild;
                    if (action.title != null) {
                      actionChild = Text(action.title!);
                    } else if (action.iconWidget != null) {
                      actionChild = action.iconWidget!;
                    } else if (action.imageWidget != null) {
                      actionChild = action.imageWidget!;
                    } else if (action.icon != null) {
                      actionChild = Icon(action.icon!);
                    } else {
                      actionChild = const Icon(CupertinoIcons.circle);
                    }
                    actionChild = action.wrapWithBadge(actionChild);
                    return Builder(
                      builder: (context) => CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => action.press(context),
                        child: actionChild,
                      ),
                    );
                  }).toList(),
                )
              : null,
          leading: effectiveLeading,
        );
      }

      // Wrap body with Stack if floatingActionButton is provided
      Widget body = widget.body ?? const SizedBox.shrink();
      if (widget.floatingActionButton != null) {
        body = Stack(
          children: [
            body,
            Positioned(
              right: 16,
              bottom: 16,
              child: widget.floatingActionButton!,
            ),
          ],
        );
      }

      // Wrap body with DefaultTextStyle to ensure proper text color based on brightness
      final brightness = MediaQuery.platformBrightnessOf(context);
      final textColor = brightness == Brightness.dark
          ? CupertinoColors.white
          : CupertinoColors.black;

      body = DefaultTextStyle(
        style: TextStyle(
          color: textColor,
          fontSize: 17, // iOS default
        ),
        child: body,
      );

      // Always use CupertinoPageScaffold to ensure proper background color
      return _wrapWithDrawerIfNeeded(
        CupertinoPageScaffold(
          resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset ?? true,
          navigationBar: navigationBar,
          child: body,
        ),
      );
    }

    // Android - Use NavigationBar if destinations provided
    if (widget.bottomNavigationBar?.items != null &&
        widget.bottomNavigationBar!.items!.isNotEmpty &&
        widget.bottomNavigationBar!.selectedIndex != null &&
        widget.bottomNavigationBar!.onTap != null) {
      // Tab-based navigation

      // Determine which app bar to use
      PreferredSizeWidget? appBar;

      // Priority 1: Custom AppBar (if provided)
      if (widget.appBar?.appBar != null) {
        appBar = widget.appBar!.appBar;
      }
      // Priority 2: Build from title, actions, leading (if appBar has content)
      else if (widget.appBar != null &&
          (widget.appBar!.title != null ||
              widget.appBar!.titleWidget != null ||
              (widget.appBar!.actions != null &&
                  widget.appBar!.actions!.isNotEmpty) ||
              widget.appBar!.leading != null)) {
        appBar = AppBar(
          title: _buildAppBarTitle(
            crossAxisAlignment: CrossAxisAlignment.start,
            subtitleFontSize: 13,
            subtitleColor: Theme.of(
              context,
            ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
          ),
          centerTitle: widget.appBar!.titleWidget != null,
          actions: widget.appBar!.actions?.map((action) {
            if (action.title != null) {
              return Builder(
                builder: (context) => TextButton(
                  onPressed: () => action.press(context),
                  child: Text(action.title!),
                ),
              );
            }
            return Builder(
              builder: (context) => IconButton(
                icon: action.wrapWithBadge(
                  action.iconWidget ??
                      action.imageWidget ??
                      (action.icon != null
                          ? Icon(action.icon!)
                          : const Icon(Icons.circle)),
                ),
                tooltip: action.effectiveLabel,
                onPressed: () => action.press(context),
              ),
            );
          }).toList(),
          leading: widget.appBar!.leading,
        );
      }

      // Determine which bottom navigation bar to use
      Widget? bottomNavBar;

      // Priority 1: Custom BottomNavigationBar (if provided)
      if (widget.bottomNavigationBar!.bottomNavigationBar != null) {
        bottomNavBar = widget.bottomNavigationBar!.bottomNavigationBar;
      }
      // Priority 2: Build from items
      else {
        bottomNavBar = NavigationBar(
          selectedIndex: widget.bottomNavigationBar!.selectedIndex!,
          onDestinationSelected: widget.bottomNavigationBar!.onTap!,
          indicatorColor: widget.bottomNavigationBar!.selectedItemColor,
          destinations: widget.bottomNavigationBar!.items!.map((dest) {
            Widget iconWidget = _buildNavigationIconWidget(
              rawIcon: dest.icon,
              platform: TargetPlatform.android,
            );

            Widget selectedIconWidget = _buildNavigationIconWidget(
              rawIcon: dest.selectedIcon ?? dest.icon,
              platform: TargetPlatform.android,
            );

            if (dest.hasBadge) {
              iconWidget = dest.wrapWithBadge(iconWidget);
              selectedIconWidget = dest.wrapWithBadge(selectedIconWidget);
            }

            return NavigationDestination(
              icon: iconWidget,
              selectedIcon: selectedIconWidget,
              label: dest.label,
            );
          }).toList(),
        );
      }

      return Scaffold(
        key: widget.scaffoldKey,
        appBar: appBar,
        body: widget.body ?? const SizedBox.shrink(),
        resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
        bottomNavigationBar: bottomNavBar,
        floatingActionButton: widget.floatingActionButton,
        extendBodyBehindAppBar: widget.extendBodyBehindAppBar,
        extendBody: widget.extendBody,
        backgroundColor: widget.backgroundColor,
        drawer: widget.drawer,
        endDrawer: widget.endDrawer,
        drawerScrimColor: widget.drawerScrimColor,
        onDrawerChanged: widget.onDrawerChanged,
        onEndDrawerChanged: widget.onEndDrawerChanged,
        drawerEnableOpenDragGesture: widget.drawerEnableOpenDragGesture,
        endDrawerEnableOpenDragGesture: widget.endDrawerEnableOpenDragGesture,
      );
    }

    // Simple page without tabs

    // Determine which app bar to use
    PreferredSizeWidget? appBar;

    // Priority 1: Custom AppBar (if provided)
    if (widget.appBar?.appBar != null) {
      appBar = widget.appBar!.appBar;
    }
    // Priority 2: Build AppBar if widget.appBar is provided (even if empty - for automatic back button)
    else if (widget.appBar != null) {
      appBar = AppBar(
        title: _buildAppBarTitle(
          crossAxisAlignment: CrossAxisAlignment.start,
          subtitleFontSize: 13,
          subtitleColor: Theme.of(
            context,
          ).textTheme.bodySmall?.color?.withValues(alpha: 0.7),
        ),
        centerTitle: widget.appBar!.titleWidget != null,
        actions: widget.appBar!.actions?.map((action) {
          if (action.title != null) {
            return Builder(
              builder: (context) => TextButton(
                onPressed: () => action.press(context),
                child: Text(action.title!),
              ),
            );
          }
          return Builder(
            builder: (context) => IconButton(
              icon: action.wrapWithBadge(
                action.iconWidget ??
                    action.imageWidget ??
                    (action.icon != null
                        ? Icon(action.icon!)
                        : const Icon(Icons.circle)),
              ),
              tooltip: action.effectiveLabel,
              onPressed: () => action.press(context),
            ),
          );
        }).toList(),
        leading: widget.appBar!.leading,
        // automaticallyImplyLeading defaults to true, so back button will show automatically
      );
    }

    // Always use Scaffold to ensure Material context
    return Scaffold(
      key: widget.scaffoldKey,
      appBar: appBar,
      body: widget.body ?? const SizedBox.shrink(),
      resizeToAvoidBottomInset: widget.resizeToAvoidBottomInset,
      floatingActionButton: widget.floatingActionButton,
      extendBodyBehindAppBar: widget.extendBodyBehindAppBar,
      extendBody: widget.extendBody,
      backgroundColor: widget.backgroundColor,
      drawer: widget.drawer,
      endDrawer: widget.endDrawer,
      drawerScrimColor: widget.drawerScrimColor,
      onDrawerChanged: widget.onDrawerChanged,
      onEndDrawerChanged: widget.onEndDrawerChanged,
      drawerEnableOpenDragGesture: widget.drawerEnableOpenDragGesture,
      endDrawerEnableOpenDragGesture: widget.endDrawerEnableOpenDragGesture,
    );
  }

  IconData _sfSymbolToCupertinoIcon(String sfSymbol) {
    const iconMap = {
      'house': CupertinoIcons.house,
      'house.fill': CupertinoIcons.house_fill,
      'magnifyingglass': CupertinoIcons.search,
      'heart': CupertinoIcons.heart,
      'heart.fill': CupertinoIcons.heart_fill,
      'person': CupertinoIcons.person,
      'person.fill': CupertinoIcons.person_fill,
      'gear': CupertinoIcons.settings,
      'star': CupertinoIcons.star,
      'star.fill': CupertinoIcons.star_fill,
      'bell': CupertinoIcons.bell,
      'bell.fill': CupertinoIcons.bell_fill,
      'bag': CupertinoIcons.bag,
      'bag.fill': CupertinoIcons.bag_fill,
      'bookmark': CupertinoIcons.bookmark,
      'bookmark.fill': CupertinoIcons.bookmark_fill,
      'info.circle': CupertinoIcons.info_circle,
      'info.circle.fill': CupertinoIcons.info_circle_fill,
      'plus.circle': CupertinoIcons.add_circled,
      'plus': CupertinoIcons.add,
      'checkmark.circle': CupertinoIcons.checkmark_circle,
    };
    return iconMap[sfSymbol] ?? CupertinoIcons.circle;
  }

  Widget _buildNavigationIconWidget({
    required dynamic rawIcon,
    Color? color,
    required TargetPlatform platform,
  }) {
    if (rawIcon is Widget) {
      return color != null && rawIcon is ImageIcon
          ? ImageIcon(rawIcon.image, color: color)
          : rawIcon;
    }

    if (rawIcon is ImageProvider) {
      return _NavigationImageIcon(image: rawIcon);
    }

    final IconData iconData;
    if (rawIcon is String) {
      iconData = platform == TargetPlatform.iOS
          ? _sfSymbolToCupertinoIcon(rawIcon)
          : Icons.circle;
    } else {
      iconData = rawIcon as IconData;
    }

    return color != null ? Icon(iconData, color: color) : Icon(iconData);
  }
}

class _NavigationImageIcon extends StatelessWidget {
  const _NavigationImageIcon({required this.image});

  final ImageProvider image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 26,
      height: 26,
      child: ClipOval(
        child: Image(
          image: image,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(CupertinoIcons.person_crop_circle),
        ),
      ),
    );
  }
}

/// Minimizable tab bar wrapper for iOS 26+ (used when useNativeToolbar: false)
/// Just handles animation, scroll notification is handled by parent
class _MinimizableTabBar extends StatefulWidget {
  const _MinimizableTabBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.destinations,
    required this.minimizeBehavior,
    required this.enableBlur,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.hidden = false,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;
  final List<AdaptiveNavigationDestination> destinations;
  final TabBarMinimizeBehavior minimizeBehavior;
  final bool enableBlur;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final bool hidden;

  @override
  State<_MinimizableTabBar> createState() => _MinimizableTabBarState();
}

class _MinimizableTabBarState extends State<_MinimizableTabBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isMinimized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Called from parent's NotificationListener
  void handleScrollNotification(ScrollNotification notification) {
    if (widget.minimizeBehavior == TabBarMinimizeBehavior.never) {
      return;
    }

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      final metrics = notification.metrics;

      // Check if we're in overscroll territory (pull-to-refresh or bottom bounce)
      // When pixels < minScrollExtent, user is pulling down beyond top (overscroll)
      // When pixels > maxScrollExtent, user is pulling up beyond bottom (overscroll)
      // Add tolerance (50px) to make it more stable - ignore scroll events near boundaries
      const overscrollTolerance = 50.0;
      final isOverscrolling =
          metrics.pixels < (metrics.minScrollExtent + overscrollTolerance) ||
          metrics.pixels > (metrics.maxScrollExtent - overscrollTolerance);

      // Ignore scroll events during overscroll to prevent tab bar animation during bounce
      if (isOverscrolling) {
        return;
      }

      if (widget.minimizeBehavior == TabBarMinimizeBehavior.onScrollDown ||
          widget.minimizeBehavior == TabBarMinimizeBehavior.automatic) {
        // Minimize when scrolling down (positive delta)
        if (delta > 0 && !_isMinimized) {
          _minimizeTabBar();
        } else if (delta < 0 && _isMinimized) {
          _expandTabBar();
        }
      } else if (widget.minimizeBehavior == TabBarMinimizeBehavior.onScrollUp) {
        // Minimize when scrolling up (negative delta)
        if (delta < 0 && !_isMinimized) {
          _minimizeTabBar();
        } else if (delta > 0 && _isMinimized) {
          _expandTabBar();
        }
      }
    }
  }

  void _minimizeTabBar() {
    if (!_isMinimized && mounted) {
      _isMinimized = true;
      _controller.forward();
    }
  }

  void _expandTabBar() {
    if (_isMinimized && mounted) {
      _isMinimized = false;
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Calculate minimized state
        // value: 0.0 = expanded (full size), 1.0 = minimized (70% size, 50% opacity)
        final minimizeProgress = _animation.value;
        final scale = 1.0 - (minimizeProgress * 0.3); // 1.0 → 0.7
        final opacity = 1.0 - (minimizeProgress * 0.5); // 1.0 → 0.5

        return Transform.scale(
          scale: scale,
          alignment: Alignment.bottomCenter,
          child: Opacity(opacity: opacity, child: child),
        );
      },
      child: IOS26NativeTabBar(
        destinations: widget.destinations,
        selectedIndex: widget.selectedIndex,
        onTap: widget.onTap,
        tint:
            widget.selectedItemColor ?? CupertinoTheme.of(context).primaryColor,
        unselectedItemTint: widget.unselectedItemColor,
        minimizeBehavior: widget.minimizeBehavior,
        hidden: widget.hidden,
      ),
    );
  }
}

/// Animated back button for iOS 26+
/// Fades out when pressed
class _AnimatedBackButton extends StatefulWidget {
  const _AnimatedBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_AnimatedBackButton> createState() => _AnimatedBackButtonState();
}

class _AnimatedBackButtonState extends State<_AnimatedBackButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  bool _isPopping = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _opacityAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handlePressed() {
    if (_isPopping) return;

    setState(() {
      _isPopping = true;
    });

    // Start animation and pop immediately (parallel)
    _controller.forward();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacityAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _isPopping ? 0.0 : _opacityAnimation.value,
          child: IgnorePointer(ignoring: _isPopping, child: child),
        );
      },
      child: SizedBox(
        height: 38,
        width: 38,
        child: AdaptiveButton.sfSymbol(
          onPressed: _handlePressed,
          sfSymbol: SFSymbol("chevron.left", size: 20),
        ),
      ),
    );
  }
}
