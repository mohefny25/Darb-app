import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/widgets/app_bottom_nav_bar.dart';
import 'package:darp_app/features/rides/data/repo/ride_repo_impl.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_cubit.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_states.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/history_filter_chip.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/ride_history_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RideHistoryScreen extends StatefulWidget {
  const RideHistoryScreen({super.key});

  @override
  State<RideHistoryScreen> createState() => _RideHistoryScreenState();
}

class _RideHistoryScreenState extends State<RideHistoryScreen> {
  String _filter = 'all';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (context) => RideCubit(RideRepoImpl())..getRideHistory(),
      child: Scaffold(
        appBar: AppBar(
          leading: const SizedBox(),
          title: Text(l10n.rideHistory),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                  color: AppColors.card,
                ),
                child: Icon(Icons.person_rounded,
                    color: AppColors.textSecondary, size: 20.r),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 0),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Search by the driver's name",
                  prefixIcon: Icon(Icons.search_rounded, size: 20.r),
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: 18.w, vertical: 14.h),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  HistoryFilterChip(
                    label: 'All',
                    active: _filter == 'all',
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  SizedBox(width: 8.w),
                  HistoryFilterChip(
                    label: l10n.statusCompleted,
                    active: _filter == 'completed',
                    onTap: () => setState(() => _filter = 'completed'),
                  ),
                  SizedBox(width: 8.w),
                  HistoryFilterChip(
                    label: l10n.statusCancelled,
                    active: _filter == 'cancelled',
                    onTap: () => setState(() => _filter = 'cancelled'),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: BlocBuilder<RideCubit, RideState>(
                builder: (context, state) {
                  if (state is RideHistoryLoadingState) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary));
                  }
                  if (state is RideHistoryErrorState) {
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
                            onPressed: () =>
                                context.read<RideCubit>().getRideHistory(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    );
                  }
                  if (state is RideHistorySuccessState) {
                    final filtered = state.rides.where((r) {
                      if (_filter != 'all' && r.status != _filter) {
                        return false;
                      }
                      final q = _searchController.text.toLowerCase();
                      if (q.isNotEmpty &&
                          !r.pickupAddress.toLowerCase().contains(q) &&
                          !r.destinationAddress.toLowerCase().contains(q)) {
                        return false;
                      }
                      return true;
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.history_rounded,
                                size: 64.r, color: AppColors.textSecondary),
                            SizedBox(height: 12.h),
                            Text(l10n.noRidesYet,
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: 12.h),
                      itemBuilder: (_, i) =>
                          RideHistoryItem(ride: filtered[i]),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar:
            const AppBottomNavBar(current: BottomNavItem.history),
      ),
    );
  }
}
