import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/widgets/app_bottom_nav_bar.dart';
import 'package:darp_app/features/notifications/data/repo/notification_repo_impl.dart';
import 'package:darp_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:darp_app/features/notifications/presentation/cubit/notifications_states.dart';
import 'package:darp_app/features/notifications/presentation/screens/widgets/notification_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) =>
          NotificationsCubit(NotificationRepoImpl())..getNotifications(),
      child: Scaffold(
        appBar: AppBar(
          leading: const SizedBox(),
          title: Text(l10n.notifications),
          centerTitle: true,
          actions: [
          ],
        ),
        body: Column(
          children: [
            BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) => TextButton(
                onPressed: state is NotificationsSuccessState
                    ? () => context
                    .read<NotificationsCubit>()
                    .markAllAsRead()
                    : null,
                child: Text('Mark all as read',
                    style: TextStyle(fontSize: 13.sp)),
              ),
            ),
            Spacer(),

            BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                if (state is NotificationsLoadingState ||
                    state is MarkReadLoadingState) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary));
                }
                if (state is NotificationsErrorState) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message,
                            style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textSecondary)),
                        SizedBox(height: 16.h),
                        TextButton(
                          onPressed: () => context
                              .read<NotificationsCubit>()
                              .getNotifications(),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  );
                }
                if (state is NotificationsSuccessState) {
                  if (state.notifications.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off_rounded,
                              size: 64.r, color: AppColors.textSecondary),
                          SizedBox(height: 12.h),
                          Text(l10n.noRatingsYet,
                              style: TextStyle(
                                  fontSize: 14.sp,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    );
                  }

                  final recent = state.notifications
                      .where((n) => n.createdAt.isAfter(
                          DateTime.now().subtract(const Duration(days: 1))))
                      .toList();
                  final earlier = state.notifications
                      .where((n) => n.createdAt.isBefore(
                          DateTime.now().subtract(const Duration(days: 1))))
                      .toList();

                  return ListView(
                    padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                    children: [
                      if (recent.isNotEmpty) ...[
                        Text(
                          'Recent Updates',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ...recent.map((n) => NotificationCard(notification: n)),
                        SizedBox(height: 20.h),
                      ],
                      if (earlier.isNotEmpty) ...[
                        Text(
                          'Earlier',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        ...earlier.map((n) => NotificationCard(notification: n)),
                      ],
                    ],
                  );
                }
                return const SizedBox();
              },
            ),
            Spacer(),

          ],
        ),
        bottomNavigationBar: const AppBottomNavBar(
            current: BottomNavItem.notifications),
      ),
    );
  }
}
