import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/constants/images.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/core/theme/text_styles.dart';
import 'package:darp_app/core/widgets/custom_button.dart';
import 'package:darp_app/core/widgets/custom_social_button.dart';
import 'package:darp_app/core/widgets/custom_text_field.dart';
import 'package:darp_app/core/widgets/language_toggle_button.dart';
import 'package:darp_app/features/auth/presentation/cubit/auth_cubit/auth_cubit.dart';
import 'package:darp_app/features/auth/presentation/cubit/auth_cubit/auth_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailOrPhoneController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailOrPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().login(
      emailOrPhone: _emailOrPhoneController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Coming soon!'),
        backgroundColor: AppColors.textSecondary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LoginSuccessState) {
          context.go(RoutePaths.home);
        } else if (state is LoginErrorState) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: const LanguageToggleButton(),
                  ),
                  SizedBox(height: 16.h),

                  Image.asset(AppImages.logo, height: 90.h),
                  SizedBox(height: 36.h),

                  Text(
                    l10n.welcomeBack,
                    style: AppTextStyles.s30w700(context).copyWith(
                      color: AppColors.textPrimary,
                      fontSize: 28.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    l10n.welcomeBackSubtitle,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14.sp,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 36.h),

                  CustomTextField(
                    label: l10n.phoneOrEmail,
                    hint: l10n.phoneOrEmailHint,
                    controller: _emailOrPhoneController,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return l10n.fieldRequired;
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  CustomTextField(
                    label: l10n.password,
                    hint: l10n.enterPassword,
                    controller: _passwordController,
                    isPassword: true,
                    validator: (v) {
                      if (v == null || v.isEmpty) return l10n.fieldRequired;
                      if (v.length < 8) return l10n.passwordTooShort;
                      return null;
                    },
                  ),
                  SizedBox(height: 28.h),

                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) => CustomButton(
                      text: l10n.continueText,
                      icon: Icons.arrow_forward,
                      isLoading: state is LoginLoadingState,
                      onPressed: _submit,
                    ),
                  ),
                  SizedBox(height: 28.h),

                  _OrDivider(label: l10n.orContinueWith),
                  SizedBox(height: 20.h),

                  Row(
                    children: [
                      Expanded(
                        child: CustomSocialButton(
                          label: l10n.google,
                          logo: const GoogleLogo(),
                          onPressed: _showComingSoon,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: CustomSocialButton(
                          label: l10n.apple,
                          logo: const AppleLogo(),
                          onPressed: _showComingSoon,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 32.h),

                  GestureDetector(
                    onTap: () => context.push(RoutePaths.register),
                    child: RichText(
                      text: TextSpan(
                        text: '${l10n.dontHaveAccount} ',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14.sp,
                        ),
                        children: [
                          TextSpan(
                            text: l10n.signUp,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  final String label;
  const _OrDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border, thickness: 1.5)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.border, thickness: 1.5)),
      ],
    );
  }
}
