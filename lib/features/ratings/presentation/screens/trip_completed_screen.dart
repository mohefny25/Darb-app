import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/core/widgets/custom_button.dart';
import 'package:darp_app/features/ratings/data/repo/rating_repo_impl.dart';
import 'package:darp_app/features/ratings/presentation/cubit/rating_cubit.dart';
import 'package:darp_app/features/ratings/presentation/cubit/rating_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class TripCompletedScreen extends StatefulWidget {
  final String rideId;
  final String driverId;
  final String driverName;
  final double fare;

  const TripCompletedScreen({
    super.key,
    required this.rideId,
    required this.driverId,
    required this.driverName,
    required this.fare,
  });

  @override
  State<TripCompletedScreen> createState() => _TripCompletedScreenState();
}

class _TripCompletedScreenState extends State<TripCompletedScreen> {
  int _rating = 0;
  final _commentController = TextEditingController();
  final _selectedTags = <String>{};

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  List<String> _tags(AppLocalizations l10n) => [
        l10n.tagCleanVehicle,
        l10n.tagGreatRoute,
        l10n.tagFriendlyService,
        l10n.tagSafeDriver,
        l10n.tagProfessional,
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tags = _tags(l10n);
    return BlocProvider(
      create: (_) => RatingCubit(RatingRepoImpl()),
      child: BlocListener<RatingCubit, RatingState>(
        listener: (context, state) {
          if (state is SubmitRatingSuccessState) {
            context.go(RoutePaths.home);
          } else if (state is SubmitRatingErrorState) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ));
          }
        },
        child: Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Text(l10n.tripCompleted),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.go(RoutePaths.home),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 100.h),
            child: Column(
              children: [
                // ── Fare summary ──────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.all(24.r),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.finalFare,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'EGP ${widget.fare.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 36.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextButton.icon(
                        onPressed: () {},
                        icon: Icon(Icons.receipt_rounded, size: 18.r),
                        label: Text(l10n.viewReceipt),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),

                // ── Driver card ───────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 64.r,
                        height: 64.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.border,
                          border:
                              Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: Icon(Icons.person_rounded,
                            color: AppColors.textSecondary, size: 30.r),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.driverName.isNotEmpty
                                  ? widget.driverName
                                  : l10n.driver,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16.sp,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Toyota Camry • 4.9 ★',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                // ── Star rating ───────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h)),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.rateYourRide,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          5,
                          (i) => GestureDetector(
                            onTap: () => setState(() => _rating = i + 1),
                            child: Padding(
                              padding:
                                  EdgeInsets.symmetric(horizontal: 6.w),
                              child: Icon(
                                i < _rating
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: AppColors.primary,
                                size: 44.r,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),

                // ── Feedback chips ────────────────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.whatWentWell,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: tags.map((tag) {
                          final selected = _selectedTags.contains(tag);
                          return GestureDetector(
                            onTap: () => setState(() {
                              if (selected) {
                                _selectedTags.remove(tag);
                              } else {
                                _selectedTags.add(tag);
                              }
                            }),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 16.w, vertical: 10.h),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.scaffoldBackground,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: selected
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 16.h),

                // ── Comment ───────────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 8.r,
                          offset: Offset(0, 2.h)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.addComment,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.sp,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextField(
                        controller: _commentController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: l10n.writeFeedbackHint,
                          filled: false,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomSheet: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
            child: BlocBuilder<RatingCubit, RatingState>(
              builder: (context, state) => CustomButton(
                text: l10n.submitRating,
                icon: Icons.send_rounded,
                isLoading: state is SubmitRatingLoadingState,
                onPressed: _rating == 0
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(l10n.selectRatingFirst),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r)),
                        ));
                      }
                    : () {
                        context.read<RatingCubit>().submitRating(
                              rideId: widget.rideId,
                              toUserId: widget.driverId,
                              rating: _rating,
                              comment: _commentController.text.trim().isEmpty
                                  ? null
                                  : _commentController.text.trim(),
                              tags: _selectedTags.toList(),
                            );
                      },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
