import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/quick_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuickActionsRow extends StatelessWidget {
  final VoidCallback onRideTap;

  const QuickActionsRow({super.key, required this.onRideTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 128.h,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        scrollDirection: Axis.horizontal,
        children: [
          QuickAction(
            icon: Icons.electric_rickshaw_rounded,
            label: 'DARB Ride',
            subtitle: l10n.fastAndReliable,
            onTap: onRideTap,
          ),
          SizedBox(width: 14.w),
          QuickAction(
            icon: Icons.delivery_dining_rounded,
            label: 'DARB Delivery',
            subtitle: l10n.sendAndReceive,
            onTap: () {},
          ),
          SizedBox(width: 14.w),
          QuickAction(
            icon: Icons.schedule_rounded,
            label: l10n.bookAhead,
            subtitle: l10n.bookAhead,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
