import 'dart:io';
import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/widgets/custom_button.dart';
import 'package:darp_app/core/widgets/custom_text_field.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_states.dart';
import 'package:darp_app/features/profile/presentation/screens/change_password_screen.dart';
import 'package:darp_app/features/profile/presentation/screens/widgets/field_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  File? _avatarFile;
  String? _avatarUrl;
  String? _originalEmail;
  bool _pendingEmailUpdate = false;
  bool _controllersPopulated = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<ProfileCubit>().state;
    if (state is ProfileSuccessState) {
      _populate(state);
    }
  }

  void _populate(ProfileSuccessState state) {
    _controllersPopulated = true;
    _nameController.text = state.user.name;
    _emailController.text = state.user.email ?? '';
    _phoneController.text = state.user.phone ?? '';
    _avatarUrl = state.user.avatarUrl;
    _originalEmail = state.user.email;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null && mounted) {
      setState(() => _avatarFile = File(picked.path));
      context.read<ProfileCubit>().uploadAvatar(File(picked.path));
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final newEmail = _emailController.text.trim();
    _pendingEmailUpdate =
        newEmail.isNotEmpty && newEmail != _originalEmail;
    context.read<ProfileCubit>().updateProfile(
          name: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
        );
  }

  void _openChangePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProfileCubit>(),
          child: const ChangePasswordScreen(),
        ),
      ),
    );
  }

  Widget _avatarWidget() {
    if (_avatarFile != null) {
      return Image.file(_avatarFile!, fit: BoxFit.cover,
          width: 110.r, height: 110.r);
    }
    if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      return Image.network(
        _avatarUrl!,
        fit: BoxFit.cover,
        width: 110.r,
        height: 110.r,
        errorBuilder: (_, _, _) =>
            Icon(Icons.person_rounded, size: 54.r, color: AppColors.textSecondary),
      );
    }
    return Icon(Icons.person_rounded, size: 54.r, color: AppColors.textSecondary);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<ProfileCubit, ProfileState>(
      listener: (context, state) {
        // Fill controllers as soon as profile data arrives
        if (state is ProfileSuccessState && !_controllersPopulated) {
          setState(() => _populate(state));
        }
        // Avatar uploaded → refresh URL
        else if (state is UploadAvatarSuccessState) {
          setState(() => _avatarUrl = state.avatarUrl);
        }
        else if (state is UploadAvatarErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ));
        }
        // Profile saved → if email changed, trigger email update; else pop
        else if (state is UpdateProfileSuccessState) {
          if (_pendingEmailUpdate) {
            _pendingEmailUpdate = false;
            context
                .read<ProfileCubit>()
                .updateEmail(_emailController.text.trim());
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(l10n.profileUpdated),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r)),
            ));
            context.pop();
          }
        } else if (state is UpdateProfileErrorState) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ));
        }
        // Email verification sent → pop with message
        else if (state is UpdateEmailSuccessState) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(l10n.emailVerificationSent),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r)),
          ));
          context.pop();
        } else if (state is UpdateEmailErrorState) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(l10n.editProfile),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 100.h),
            child: Column(
              children: [
                // ── Avatar ────────────────────────────────────────────────────
                GestureDetector(
                  onTap: _pickAvatar,
                  child: Stack(
                    children: [
                      Container(
                        width: 110.r,
                        height: 110.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.border,
                          border:
                              Border.all(color: AppColors.primary, width: 2),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.shadow, blurRadius: 12.r),
                          ],
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: _avatarWidget(),
                      ),
                      Positioned(
                        bottom: 4,
                        right: 4,
                        child: Container(
                          width: 32.r,
                          height: 32.r,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: AppColors.card, width: 2),
                            boxShadow: [
                              BoxShadow(
                                  color: AppColors.shadow, blurRadius: 6.r),
                            ],
                          ),
                          child: BlocBuilder<ProfileCubit, ProfileState>(
                            builder: (_, state) =>
                                state is UploadAvatarLoadingState
                                    ? Padding(
                                        padding: EdgeInsets.all(8.r),
                                        child: const CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                            color: Colors.white),
                                      )
                                    : Icon(Icons.camera_alt_rounded,
                                        color: AppColors.textPrimary,
                                        size: 16.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  l10n.tapToChangePhoto,
                  style: TextStyle(
                      fontSize: 12.sp, color: AppColors.textSecondary),
                ),

                SizedBox(height: 32.h),

                // ── Fields ────────────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.all(20.r),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FieldLabel(label: l10n.fullName),
                      SizedBox(height: 8.h),
                      CustomTextField(
                        label: l10n.fullName,
                        hint: l10n.fullNameHint,
                        controller: _nameController,
                        prefixIcon: Icons.person_rounded,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return l10n.fieldRequired;
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16.h),
                      FieldLabel(label: l10n.email),
                      SizedBox(height: 8.h),
                      CustomTextField(
                        label: l10n.email,
                        hint: l10n.emailHint,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_rounded,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return l10n.fieldRequired;
                          }
                          if (!v.contains('@') || !v.contains('.')) {
                            return l10n.invalidEmail;
                          }
                          return null;
                        },
                      ),
                      // Note about email verification
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _emailController,
                        builder: (_, value, _) {
                          final changed = value.text.trim() != _originalEmail;
                          if (!changed) return const SizedBox.shrink();
                          return Padding(
                            padding: EdgeInsets.only(top: 6.h),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline_rounded,
                                    size: 14.r,
                                    color: AppColors.primary),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Text(
                                    l10n.emailChangeNote,
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: AppColors.primary),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 16.h),
                      FieldLabel(label: l10n.phone),
                      SizedBox(height: 8.h),
                      CustomTextField(
                        label: l10n.phone,
                        hint: l10n.phoneHint,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        prefixIcon: Icons.phone_rounded,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return l10n.fieldRequired;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                // ── Security ──────────────────────────────────────────────────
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
                  child: ListTile(
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
                    leading: Container(
                      width: 40.r,
                      height: 40.r,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(Icons.lock_rounded,
                          color: AppColors.primary, size: 20.r),
                    ),
                    title: Text(
                      l10n.changePassword,
                      style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                    trailing:
                        Icon(Icons.chevron_right_rounded, size: 22.r),
                    onTap: _openChangePassword,
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomSheet: Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
          child: BlocBuilder<ProfileCubit, ProfileState>(
            builder: (context, state) => CustomButton(
              text: l10n.save,
              icon: Icons.check_rounded,
              isLoading: state is UpdateProfileLoadingState ||
                  state is UpdateEmailLoadingState,
              onPressed: _save,
            ),
          ),
        ),
      ),
    );
  }
}
