import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

enum BottomNavItem { home, history, notifications, profile }

class AppBottomNavBar extends StatelessWidget {
  final BottomNavItem current;
  final bool hasUnreadNotifications;

  const AppBottomNavBar({
    super.key,
    required this.current,
    this.hasUnreadNotifications = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60.h,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: l10n.home,
                active: current == BottomNavItem.home,
                onTap: () => context.go(RoutePaths.home),
              ),
              _NavItem(
                icon: Icons.history_rounded,
                label: l10n.history,
                active: current == BottomNavItem.history,
                onTap: () => context.go(RoutePaths.rideHistory),
              ),
              _NavItem(
                icon: Icons.notifications_rounded,
                label: l10n.notifications,
                active: current == BottomNavItem.notifications,
                showBadge: hasUnreadNotifications,
                onTap: () => context.go(RoutePaths.notifications),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: l10n.profile,
                active: current == BottomNavItem.profile,
                onTap: () => context.go(RoutePaths.profile),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool showBadge;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 24.r),
                if (showBadge)
                  Positioned(
                    top: -2,
                    right: -4,
                    child: Container(
                      width: 8.r,
                      height: 8.r,
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.sp,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
