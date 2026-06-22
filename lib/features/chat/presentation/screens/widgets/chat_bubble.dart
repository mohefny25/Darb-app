import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/features/chat/data/model/chat_message_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessageModel message;
  final bool isMe;

  const ChatBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16.r,
              backgroundColor: AppColors.border,
              child: Icon(Icons.person_rounded,
                  size: 16.r, color: AppColors.textSecondary),
            ),
            SizedBox(width: 8.w),
          ],
          Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.68,
                ),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: isMe ? AppColors.primary : AppColors.card,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(18.r),
                    topRight: Radius.circular(18.r),
                    bottomLeft: isMe
                        ? Radius.circular(18.r)
                        : Radius.circular(4.r),
                    bottomRight: isMe
                        ? Radius.circular(4.r)
                        : Radius.circular(18.r),
                  ),
                  boxShadow: [
                    BoxShadow(color: AppColors.shadow, blurRadius: 6.r),
                  ],
                ),
                child: Text(
                  message.message,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                DateFormat('hh:mm a').format(message.createdAt),
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (isMe) SizedBox(width: 8.w),
        ],
      ),
    );
  }
}
