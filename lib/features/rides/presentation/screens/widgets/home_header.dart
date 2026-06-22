import 'package:darp_app/core/cache/cache_helper.dart';
import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../main.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  void _openMenu(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _HomeMenuSheet(l10n: l10n),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => _openMenu(context),
              child: Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.card,
                  boxShadow: [
                    BoxShadow(color: AppColors.shadow, blurRadius: 8.r),
                  ],
                ),
                child: Icon(Icons.menu_rounded,
                    color: AppColors.textPrimary, size: 20.r),
              ),
            ),
            SizedBox(width: 12.w),
            const Spacer(),
            GestureDetector(
              onTap: () => context.push(RoutePaths.profile),
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  final avatarUrl = state is ProfileSuccessState
                      ? state.user.avatarUrl
                      : null;
                  return Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.card,
                      boxShadow: [
                        BoxShadow(color: AppColors.shadow, blurRadius: 8.r),
                      ],
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: avatarUrl != null && avatarUrl.isNotEmpty
                        ? Image.network(
                            avatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              Icons.person_rounded,
                              color: AppColors.textSecondary,
                              size: 22.r,
                            ),
                          )
                        : Icon(Icons.person_rounded,
                            color: AppColors.textSecondary, size: 22.r),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeMenuSheet extends StatelessWidget {
  final AppLocalizations l10n;

  const _HomeMenuSheet({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final isArabic = l10n.isArabic;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 8.h),
          ListTile(
            contentPadding:
                EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
            leading: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(Icons.language_rounded,
                  color: AppColors.primary, size: 20.r),
            ),
            title: Text(
              l10n.changeLanguage,
              style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary),
            ),
            subtitle: Text(
              isArabic ? l10n.switchToEnglish : l10n.switchToArabic,
              style: TextStyle(
                  fontSize: 12.sp, color: AppColors.textSecondary),
            ),
            trailing: Container(
              padding:
                  EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                isArabic ? 'EN' : 'ع',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            onTap: () {
              final newLocale =
                  isArabic ? const Locale('en') : const Locale('ar');
              appLocale.value = newLocale;
              CacheHelper().saveData(
                  key: 'app_language', value: newLocale.languageCode);
              Navigator.pop(context);
            },
          ),
          SizedBox(height: 8.h),
        ],
      ),
    );
  }
}
