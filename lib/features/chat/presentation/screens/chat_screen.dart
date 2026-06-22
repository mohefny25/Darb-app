import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/features/chat/data/repo/chat_repo_impl.dart';
import 'package:darp_app/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:darp_app/features/chat/presentation/cubit/chat_states.dart';
import 'package:darp_app/features/chat/presentation/screens/widgets/chat_bubble.dart';
import 'package:darp_app/features/chat/presentation/screens/widgets/message_input_bar.dart';
import 'package:darp_app/features/chat/presentation/screens/widgets/quick_replies_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatScreen extends StatefulWidget {
  final String rideId;
  final String driverName;

  const ChatScreen({
    super.key,
    required this.rideId,
    required this.driverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  static const _quickReplies = [
    "I'm here",
    'Where are you?',
    'Be right there',
  ];

  String get _currentUserId =>
      Supabase.instance.client.auth.currentUser?.id ?? '';

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send(BuildContext context, {String? text}) {
    final msg = (text ?? _messageController.text).trim();
    if (msg.isEmpty) return;
    _messageController.clear();
    context.read<ChatCubit>().sendMessage(
          rideId: widget.rideId,
          receiverId: '',
          message: msg,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ChatCubit(ChatRepoImpl())..subscribeToMessages(widget.rideId),
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
          titleSpacing: 0,
          title: Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.border,
                  border: Border.all(color: AppColors.primary, width: 1.5),
                ),
                child: Icon(Icons.person_rounded,
                    color: AppColors.textSecondary, size: 18.r),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.driverName,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7.r,
                        height: 7.r,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        'Active now',
                        style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.phone_rounded, size: 24.r),
              onPressed: () {},
            ),
          ],
        ),
        body: BlocConsumer<ChatCubit, ChatState>(
          listener: (context, state) {
            if (state is ChatSuccessState) _scrollToBottom();
          },
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: () {
                    if (state is ChatLoadingState) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary));
                    }
                    if (state is ChatErrorState) {
                      return Center(
                        child: Text(state.message,
                            style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textSecondary)),
                      );
                    }
                    if (state is ChatSuccessState) {
                      if (state.messages.isEmpty) {
                        return Center(
                          child: Text(
                            'No messages yet. Say hello!',
                            style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textSecondary),
                          ),
                        );
                      }
                      return ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                        itemCount: state.messages.length,
                        itemBuilder: (_, i) => ChatBubble(
                          message: state.messages[i],
                          isMe: state.messages[i].senderId ==
                              _currentUserId,
                        ),
                      );
                    }
                    return const SizedBox();
                  }(),
                ),

                Container(
                  color: AppColors.card,
                  padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
                  child: SafeArea(
                    child: Column(
                      children: [
                        QuickRepliesBar(
                          replies: _quickReplies,
                          onReplyTap: (r) => _send(context, text: r),
                        ),
                        SizedBox(height: 8.h),
                        MessageInputBar(
                          controller: _messageController,
                          onSend: () => _send(context),
                        ),
                        SizedBox(height: 8.h),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
