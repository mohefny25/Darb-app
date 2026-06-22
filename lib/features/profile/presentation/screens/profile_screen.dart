import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/constants/images.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/core/widgets/app_bottom_nav_bar.dart';
import 'package:darp_app/features/auth/data/repo/auth_repo_impl.dart';
import 'package:darp_app/features/auth/presentation/cubit/auth_cubit/auth_cubit.dart';
import 'package:darp_app/features/auth/presentation/cubit/auth_cubit/auth_states.dart';
import 'package:darp_app/features/profile/data/repo/profile_repo_impl.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_states.dart';
import 'package:darp_app/features/profile/presentation/screens/widgets/settings_item.dart';
import 'package:darp_app/features/profile/presentation/screens/widgets/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _formatJoinDate(DateTime dt, AppLocalizations l10n) {
    final months = l10n.isArabic
        ? ['يناير','فبراير','مارس','أبريل','مايو','يونيو',
           'يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر']
        : ['January','February','March','April','May','June',
           'July','August','September','October','November','December'];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProfileCubit(ProfileRepoImpl())..getProfile(),
        ),
        BlocProvider(
          create: (_) => AuthCubit(AuthRepoImpl()),
        ),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is LogoutSuccessState) {
            context.go(RoutePaths.login);
          } else if (state is LogoutErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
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
            title: Image.asset(AppImages.logo, height: 100.h),
            centerTitle: true,
            // actions: [
            //   Padding(
            //     padding:  EdgeInsets.symmetric(horizontal: 16.w),
            //     child: BlocBuilder<ProfileCubit, ProfileState>(
            //       builder: (context, state) {
            //         if (state is ProfileSuccessState) {
            //           return CircleAvatar(
            //             radius: 16.r,
            //             backgroundColor: AppColors.border,
            //             backgroundImage: state.user.avatarUrl != null
            //                 ? NetworkImage(state.user.avatarUrl!)
            //                 : null,
            //             child: state.user.avatarUrl == null
            //                 ? Icon(Icons.person_rounded,
            //                     size: 18.r, color: AppColors.textSecondary)
            //                 : null,
            //           );
            //         }
            //         return const SizedBox();
            //       },
            //     ),
            //   ),
            // ],
          ),
          body: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) {
              if (state is ProfileLoadingState) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.primary));
              }
              if (state is ProfileErrorState) {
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
                            context.read<ProfileCubit>().getProfile(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                );
              }
              if (state is ProfileSuccessState) {
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 24.h),
                  child: Column(
                    children: [
                      Column(
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: 90.r,
                                height: 90.r,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.border,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.shadow,
                                      blurRadius: 12.r,
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.hardEdge,
                                child: state.user.avatarUrl != null
                                    ? Image.network(
                                        state.user.avatarUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => Icon(
                                          Icons.person_rounded,
                                          size: 44.r,
                                          color: AppColors.textSecondary,
                                        ),
                                      )
                                    : Icon(
                                        Icons.person_rounded,
                                        size: 44.r,
                                        color: AppColors.textSecondary,
                                      ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 26.r,
                                  height: 26.r,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: AppColors.card, width: 2),
                                  ),
                                  child: Icon(Icons.star_rounded,
                                      size: 14.r,
                                      color: AppColors.textPrimary),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            state.user.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          SizedBox(height: 4.h),
                          if (state.user.createdAt != null)
                            Text(
                              '${l10n.memberSince} ${_formatJoinDate(state.user.createdAt!, l10n)}',
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              value: '${state.totalRides}',
                              label: l10n.rides,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: StatCard(
                              value:
                                  'EGP ${state.totalEarning.toStringAsFixed(0)}',
                              label: l10n.totalSpending,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      Container(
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
                            SettingsItem(
                              icon: Icons.settings_rounded,
                              label: l10n.accountSettings,
                              onTap: () =>
                                  context.push(RoutePaths.editProfile),
                            ),
                            const Divider(height: 1, indent: 72),
                            SettingsItem(
                              icon: Icons.people_rounded,
                              label: l10n.inviteFriends,
                              subtitle: 'GET 20% OFF',
                              onTap: () {},
                            ),
                            const Divider(height: 1, indent: 72),
                            SettingsItem(
                              icon: Icons.headset_mic_rounded,
                              label: l10n.settings,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24.h),

                      BlocBuilder<AuthCubit, AuthState>(
                        builder: (context, authState) => SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: authState is LogoutLoadingState
                                ? null
                                : () =>
                                    context.read<AuthCubit>().logout(),
                            icon: authState is LogoutLoadingState
                                ? SizedBox(
                                    width: 18.r,
                                    height: 18.r,
                                    child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.error))
                                : Icon(Icons.logout_rounded,
                                    color: AppColors.error, size: 20.r),
                            label: Text(
                              l10n.logout,
                              style: TextStyle(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.sp),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: AppColors.error, width: 1.5),
                              minimumSize: Size(double.infinity, 52.h),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox();
            },
          ),
          bottomNavigationBar:
              const AppBottomNavBar(current: BottomNavItem.profile),
        ),
      ),
    );
  }
}
