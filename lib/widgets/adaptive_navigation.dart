import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import 'app_mark_brand.dart';

/// A single navigation destination shared across all navigation surfaces.
/// Following the flutter-adaptive-ui skill: "Abstract shared data before branching."
class NavDestination {
  const NavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The primary navigation destinations shown in all layouts.
const List<NavDestination> primaryDestinations = [
  NavDestination(
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard_rounded,
    label: 'Dashboard',
  ),
  NavDestination(
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long_rounded,
    label: 'Transactions',
  ),
  NavDestination(
    icon: Icons.pie_chart_outline_rounded,
    selectedIcon: Icons.pie_chart_rounded,
    label: 'Budget',
  ),
  NavDestination(
    icon: Icons.insights_outlined,
    selectedIcon: Icons.insights_rounded,
    label: 'Analytics',
  ),
  NavDestination(
    icon: Icons.campaign_outlined,
    selectedIcon: Icons.campaign_rounded,
    label: 'Marketing',
  ),
];

/// Extra destinations only shown in the expanded sidebar.
const List<NavDestination> secondaryDestinations = [
  NavDestination(
    icon: Icons.public_outlined,
    selectedIcon: Icons.public_rounded,
    label: 'Landing Page',
  ),
  NavDestination(
    icon: Icons.shield_outlined,
    selectedIcon: Icons.shield_rounded,
    label: 'Security Vault',
  ),
  NavDestination(
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
    label: 'Settings',
  ),
];

/// Adaptive navigation shell that switches between:
/// - Compact (<600): BottomNavigationBar with 5 primary destinations
/// - Medium (600–839): NavigationRail with 5 primary destinations
/// - Expanded (≥840): Full sidebar with 8 destinations (5 primary + 3 secondary)
///
/// Follows the flutter-adaptive-ui skill workflow:
/// Abstract (shared NavDestination model) → Measure (MediaQuery.sizeOf) → Branch (3 layouts)
class AdaptiveNavigation extends StatelessWidget {
  const AdaptiveNavigation({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.floatingActionButton,
    this.onLogout,
  });

  /// Currently selected destination index.
  /// For compact/medium: 0–4 (primary only).
  /// For expanded: 0–7 (primary + secondary).
  final int selectedIndex;

  /// Callback when a destination is selected.
  final ValueChanged<int> onDestinationSelected;

  /// The main content body.
  final Widget body;

  /// Optional FAB (shown on compact layout only).
  final Widget? floatingActionButton;

  /// Callback for logout action (shown in expanded sidebar).
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final windowClass = WindowClass.of(context);

    return switch (windowClass) {
      WindowClass.compact => _buildCompactLayout(context),
      WindowClass.medium => _buildMediumLayout(context),
      WindowClass.expanded => _buildExpandedLayout(context),
    };
  }

  /// Compact: BottomNavigationBar with FAB
  Widget _buildCompactLayout(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Clamp to primary range for bottom nav
    final clampedIndex = selectedIndex.clamp(0, primaryDestinations.length - 1);

    return Scaffold(
      body: body,
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: clampedIndex,
          onTap: onDestinationSelected,
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: isDark ? AppColors.primaryLight : AppColors.primary,
          unselectedItemColor:
              isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: primaryDestinations.map((d) {
            return BottomNavigationBarItem(
              icon: Icon(d.icon),
              activeIcon: Icon(d.selectedIcon),
              label: d.label,
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Medium: NavigationRail on the left
  Widget _buildMediumLayout(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final clampedIndex = selectedIndex.clamp(0, primaryDestinations.length - 1);

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: clampedIndex,
            onDestinationSelected: onDestinationSelected,
            labelType: NavigationRailLabelType.all,
            backgroundColor:
                isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
            indicatorColor: AppColors.primary.withOpacity(0.12),
            selectedIconTheme: const IconThemeData(color: AppColors.primary),
            unselectedIconTheme: IconThemeData(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
            selectedLabelTextStyle: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.primaryLight : AppColors.primary,
            ),
            unselectedLabelTextStyle: TextStyle(
              fontSize: 11,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
            destinations: primaryDestinations.map((d) {
              return NavigationRailDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: Text(d.label),
              );
            }).toList(),
          ),
          VerticalDivider(
            width: 1,
            thickness: 1,
            color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  /// Expanded: Full sidebar with branding, primary + secondary destinations, and logout
  Widget _buildExpandedLayout(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allDestinations = [...primaryDestinations, ...secondaryDestinations];
    final clampedIndex = selectedIndex.clamp(0, allDestinations.length - 1);

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.sidebarBackground
                  : const Color(0xFF0F172A),
              border: Border(
                right: BorderSide(
                  color: isDark
                      ? AppColors.sidebarBorder
                      : const Color(0xFF1E293B),
                  width: 1,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Brand header
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: AppMarkHeaderBrand(isDark: true, logoSize: 38),
                ),
                Divider(
                  color: isDark
                      ? AppColors.sidebarBorder
                      : const Color(0xFF1E293B),
                  height: 1,
                ),
                const SizedBox(height: 12),

                // Navigation items
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      // Primary section label
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                        child: Text(
                          'MAIN',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: Colors.white.withOpacity(0.4),
                          ),
                        ),
                      ),
                      ...List.generate(primaryDestinations.length, (i) {
                        final d = primaryDestinations[i];
                        return _buildSidebarItem(
                          icon: clampedIndex == i ? d.selectedIcon : d.icon,
                          label: d.label,
                          isSelected: clampedIndex == i,
                          onTap: () => onDestinationSelected(i),
                        );
                      }),
                      const SizedBox(height: 12),
                      // Secondary section label
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                        child: Text(
                          'MORE',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: Colors.white.withOpacity(0.4),
                          ),
                        ),
                      ),
                      ...List.generate(secondaryDestinations.length, (i) {
                        final globalIndex = primaryDestinations.length + i;
                        final d = secondaryDestinations[i];
                        return _buildSidebarItem(
                          icon: clampedIndex == globalIndex
                              ? d.selectedIcon
                              : d.icon,
                          label: d.label,
                          isSelected: clampedIndex == globalIndex,
                          onTap: () => onDestinationSelected(globalIndex),
                        );
                      }),
                    ],
                  ),
                ),

                // Logout
                if (onLogout != null) ...[
                  Divider(
                    color: isDark
                        ? AppColors.sidebarBorder
                        : const Color(0xFF1E293B),
                    height: 1,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: _buildSidebarItem(
                      icon: Icons.logout_rounded,
                      label: 'Logout',
                      isSelected: false,
                      onTap: onLogout!,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Main content
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget _buildSidebarItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.royalBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? Colors.white
                    : Colors.white.withOpacity(0.7),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withOpacity(0.8),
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

