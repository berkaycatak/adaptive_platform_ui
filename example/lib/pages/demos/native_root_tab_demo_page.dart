import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';

/// Shows the system tab bar that holds the whole app (iOS 27+). On iPhone Duo
/// it moves into the vertical bar. Leaving the page hides it again. Elsewhere
/// the page shows the usual adaptive bottom bar instead.
class NativeRootTabDemoPage extends StatefulWidget {
  const NativeRootTabDemoPage({super.key});

  @override
  State<NativeRootTabDemoPage> createState() => _NativeRootTabDemoPageState();
}

class _NativeRootTabDemoPageState extends State<NativeRootTabDemoPage> {
  static const _destinations = [
    AdaptiveNavigationDestination(
      icon: 'house',
      selectedIcon: 'house.fill',
      label: 'Home',
    ),
    AdaptiveNavigationDestination(icon: 'bell', label: 'Alerts', badgeCount: 3),
    AdaptiveNavigationDestination(
      icon: 'person.crop.circle',
      label: 'Profile',
      badgeText: 'New',
      badgeColor: CupertinoColors.systemGreen,
      badgeTextColor: CupertinoColors.white,
    ),
  ];

  var _selectedIndex = 0;
  var _createCount = 0;
  var _usesCustomColors = false;

  void _selectTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final isSupported = NativeRootTabBar.isSupported;
    // A pink theme, so the bar visibly takes the app's colour, not iOS blue.
    return CupertinoTheme(
      data: CupertinoTheme.of(
        context,
      ).copyWith(primaryColor: CupertinoColors.systemPink),
      child: AdaptiveScaffold(
        appBar: AdaptiveAppBar(title: 'Native Root Tab Bar'),
        bottomNavigationBar: isSupported
            ? null
            : AdaptiveBottomNavigationBar(
                items: _destinations,
                selectedIndex: _selectedIndex,
                onTap: _selectTab,
              ),
        body: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isSupported
                        ? '${_destinations[_selectedIndex].label} tab\nCreate tapped $_createCount times'
                        : '${_destinations[_selectedIndex].label} tab\nThe system tab bar needs iOS 27 or later',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  AdaptiveButton(
                    label: _usesCustomColors
                        ? 'Use theme colours'
                        : 'Use custom colours',
                    onPressed: () =>
                        setState(() => _usesCustomColors = !_usesCustomColors),
                  ),
                ],
              ),
            ),
            if (isSupported)
              NativeRootTabBar(
                destinations: _destinations,
                selectedIndex: _selectedIndex,
                onTap: _selectTab,
                selectedItemColor: _usesCustomColors
                    ? CupertinoColors.systemOrange
                    : null,
                unselectedItemColor: _usesCustomColors
                    ? CupertinoColors.systemTeal
                    : null,
                action: NativeTabAction(
                  sfSymbol: 'plus',
                  label: 'Create',
                  onPressed: () => setState(() => _createCount++),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
