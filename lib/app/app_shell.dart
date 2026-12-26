import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:miko_hero/app/app_routes.dart';
import 'package:miko_hero/app/app_theme.dart';
import 'package:miko_hero/l10n/app_localizations.dart';
import 'package:miko_hero/shared/duo_icon.dart';
import 'package:miko_hero/shared/screen_layout.dart';

/// Responsive navigation frame retained around every application route.
class AppShell extends StatelessWidget {
  /// Creates a shell around the currently selected routed child.
  const AppShell({required this.location, required this.child, super.key});

  /// Current URL path used to highlight navigation state.
  final String location;

  /// Routed feature content.
  final Widget child;

  @override
  /// Keeps a drawer and bottom navigation on mobile or a top bar on desktop.
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final destinations = _destinations(text);
    final selectedIndex = _selectedIndex(location);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (isDesktopWidth(constraints.maxWidth)) {
          return _DesktopShell(
            destinations: destinations,
            selectedIndex: selectedIndex,
            child: child,
          );
        }
        return _MobileShell(
          location: location,
          destinations: destinations,
          selectedIndex: selectedIndex,
          child: child,
        );
      },
    );
  }

  /// Builds the five localized destinations in their stable route order.
  List<_NavigationDestination> _destinations(AppLocalizations text) {
    return <_NavigationDestination>[
      _NavigationDestination(
        icon: AppDuoIcon.home,
        label: text.home,
        route: '/',
      ),
      _NavigationDestination(
        icon: AppDuoIcon.create,
        label: text.create,
        route: '/create',
      ),
      _NavigationDestination(
        icon: AppDuoIcon.library,
        label: text.library,
        route: '/library',
      ),
      _NavigationDestination(
        icon: AppDuoIcon.kingdom,
        label: text.myKingdom,
        route: '/kingdom',
      ),
      _NavigationDestination(
        icon: AppDuoIcon.settings,
        label: text.settings,
        route: '/settings',
      ),
    ];
  }

  /// Highlights the parent destination for detail and editor routes.
  int _selectedIndex(String path) {
    if (path.startsWith('/create') || path.startsWith('/generation')) return 1;
    if (path.startsWith('/library') ||
        path.startsWith('/story/') ||
        path.startsWith('/narration/') ||
        path.startsWith('/review')) {
      return 2;
    }
    if (path.startsWith('/kingdom') || path.startsWith('/profile')) return 3;
    if (path.startsWith('/settings')) return 4;
    return 0;
  }
}

/// Immutable navigation label, icon, and route shared by every breakpoint.
class _NavigationDestination {
  /// Keeps drawer, rail, and bottom navigation route knowledge in one place.
  const _NavigationDestination({
    required this.icon,
    required this.label,
    required this.route,
  });

  final AppDuoIcon icon;
  final String label;
  final String route;
}

/// Mobile frame with a drawer and compact bottom routes around every screen
/// but an open book.
class _MobileShell extends StatelessWidget {
  /// Creates the mobile frame around any primary or detail route.
  const _MobileShell({
    required this.location,
    required this.destinations,
    required this.selectedIndex,
    required this.child,
  });

  final String location;
  final List<_NavigationDestination> destinations;
  final int selectedIndex;
  final Widget child;

  /// Whether the page below paints its own header, so the shell adds none.
  ///
  /// The answer is the route's own declaration, read back from [appRoutes];
  /// the shell keeps no list of paths of its own. Home, the shelf, the creation
  /// form, the reader and every Settings page each open with their own title
  /// row in the redesign, and a shell bar above one of those would be a second
  /// header on a phone.
  bool get _paintsOwnHeader => appRouteFor(location)?.paintsOwnHeader ?? false;

  @override
  /// Keeps the menu button visible inside profile editors and the review queue.
  ///
  /// The app bar carries no exit of its own: the reader prints its own close
  /// beside the hero, so a second one here would be the same command twice.
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _paintsOwnHeader
          ? null
          : AppBar(title: const _Brand(compact: true, mascotSize: 46)),
      drawer: _AppDrawer(
        destinations: destinations,
        selectedIndex: selectedIndex,
      ),
      body: child,
      // An open book has its own close button and needs the room for its
      // picture; a small hand also cannot leave it by accident.
      bottomNavigationBar: location.startsWith('/story/')
          ? null
          : _BottomNavigation(
              destinations: destinations,
              selectedIndex: selectedIndex,
            ),
    );
  }
}

/// Bar across the bottom of a phone-shaped window.
///
/// Every destination is a large 3D picture. The current one sits in a pill
/// washed in the active child's colour and is the only one that prints its
/// name, so five destinations fit a narrow phone without shrinking the
/// pictures; the others keep their names for screen readers and hover text.
class _BottomNavigation extends StatelessWidget {
  /// Creates the bar from the same destinations the top bar uses.
  const _BottomNavigation({
    required this.destinations,
    required this.selectedIndex,
  });

  final List<_NavigationDestination> destinations;
  final int selectedIndex;

  @override
  /// Lets the current pill take whatever width the four pictures leave.
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    return Container(
      key: const ValueKey<String>('bottom-navigation'),
      decoration: BoxDecoration(
        color: surfaces.sunken.withValues(alpha: 0.96),
        border: Border(top: BorderSide(color: surfaces.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                for (var index = 0; index < destinations.length; index++)
                  if (index == selectedIndex)
                    Flexible(
                      child: _DestinationButton(
                        destination: destinations[index],
                        selected: true,
                        alwaysLabelled: false,
                        keyPrefix: 'bottom-nav',
                      ),
                    )
                  else
                    _DestinationButton(
                      destination: destinations[index],
                      selected: false,
                      alwaysLabelled: false,
                      keyPrefix: 'bottom-nav',
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One destination: its 3D picture, and its name when there is room for it.
///
/// Shared by both bars so the phone and the desktop mark the current page the
/// same way: a pill whose colour is the app's accent, fading across its width
/// so it follows whichever theme and colour the child picked.
class _DestinationButton extends StatelessWidget {
  /// Creates the button; [keyPrefix] names it `<prefix>-<route>` for tests.
  const _DestinationButton({
    required this.destination,
    required this.selected,
    required this.alwaysLabelled,
    required this.keyPrefix,
  });

  final _NavigationDestination destination;
  final bool selected;

  /// Whether the name is printed even when this is not the current page.
  final bool alwaysLabelled;
  final String keyPrefix;

  @override
  /// Announces the destination once, whether or not its name is printed.
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final showLabel = alwaysLabelled || selected;
    void open() => context.go(destination.route);
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey<String>('$keyPrefix-${destination.route}'),
        borderRadius: BorderRadius.circular(999),
        onTap: open,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          padding: showLabel
              ? const EdgeInsetsDirectional.fromSTEB(8, 6, 16, 6)
              : const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: <Color>[
                accent.withValues(alpha: selected ? 0.4 : 0),
                accent.withValues(alpha: selected ? 0.16 : 0),
              ],
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              DuoIcon(destination.icon, size: 36),
              if (showLabel) ...<Widget>[
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      softWrap: false,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected ? AppTheme.light : AppTheme.muted,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      label: destination.label,
      button: true,
      selected: selected,
      onTap: open,
      excludeSemantics: true,
      child: showLabel
          ? button
          : Tooltip(message: destination.label, child: button),
    );
  }
}

/// Drawer opened by the persistent mobile app-bar menu button.
class _AppDrawer extends StatelessWidget {
  /// Creates a drawer from the same destinations used by the bottom bar.
  const _AppDrawer({required this.destinations, required this.selectedIndex});

  final List<_NavigationDestination> destinations;
  final int selectedIndex;

  @override
  /// Closes before routing so the next screen never inherits an open drawer.
  Widget build(BuildContext context) {
    return NavigationDrawer(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        Navigator.of(context).pop();
        context.go(destinations[index].route);
      },
      children: <Widget>[
        const SafeArea(bottom: false, child: _Brand()),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Divider(),
        ),
        ...destinations.map((destination) {
          return NavigationDrawerDestination(
            icon: DuoIcon(destination.icon, size: 28),
            label: Text(destination.label),
          );
        }),
      ],
    );
  }
}

/// Desktop shell with a navigation bar across the top of the window.
class _DesktopShell extends StatelessWidget {
  /// Creates the top bar using already-localized destination labels.
  const _DesktopShell({
    required this.destinations,
    required this.selectedIndex,
    required this.child,
  });

  final List<_NavigationDestination> destinations;
  final int selectedIndex;
  final Widget child;

  @override
  /// Retains navigation while content scrolls or opens a detail route.
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          _TopNavigation(
            destinations: destinations,
            selectedIndex: selectedIndex,
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Bar across the top of a desktop window: the brand, then every destination.
class _TopNavigation extends StatelessWidget {
  /// Creates the bar from the same destinations the phone bar uses.
  const _TopNavigation({
    required this.destinations,
    required this.selectedIndex,
  });

  final List<_NavigationDestination> destinations;
  final int selectedIndex;

  @override
  /// Scrolls sideways rather than overflowing when long labels meet a
  /// narrow window.
  Widget build(BuildContext context) {
    final surfaces = AppSurfaces.of(context);
    return Container(
      key: const ValueKey<String>('top-navigation'),
      decoration: BoxDecoration(
        color: surfaces.sunken,
        border: Border(bottom: BorderSide(color: surfaces.hairline)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
          child: Row(
            children: <Widget>[
              const _Brand(compact: true),
              const SizedBox(width: 16),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  reverse: true,
                  child: Row(
                    children: <Widget>[
                      for (var index = 0; index < destinations.length; index++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 6),
                          child: _DestinationButton(
                            destination: destinations[index],
                            selected: index == selectedIndex,
                            alwaysLabelled: true,
                            keyPrefix: 'top-nav',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mascot and wordmark shared by the drawer, the desktop bar and phone titles.
class _Brand extends StatelessWidget {
  /// Creates the lockup; [compact] drops the drawer's padding and size.
  const _Brand({this.compact = false, this.mascotSize = 60});

  /// Whether the lockup sits inside a bar that already pads it.
  final bool compact;

  /// Width of the mascot; the wordmark is sized to match.
  final double mascotSize;

  @override
  /// Lets the mascot stand free, large enough to recognize, beside the name.
  Widget build(BuildContext context) {
    return Padding(
      padding: compact
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(24, 24, 16, 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Image.asset(
            'assets/brand/generated/brand_logo.png',
            width: mascotSize,
            height: mascotSize,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text.rich(
              const TextSpan(
                text: 'Iam ',
                children: <InlineSpan>[
                  TextSpan(
                    text: 'hero',
                    style: TextStyle(color: AppTheme.greetingGold),
                  ),
                ],
              ),
              semanticsLabel: 'Iam - hero',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.light,
                fontSize: mascotSize * 0.4,
                fontWeight: FontWeight.w800,
                fontVariations: const <FontVariation>[
                  FontVariation('wght', 800),
                ],
                letterSpacing: -0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
