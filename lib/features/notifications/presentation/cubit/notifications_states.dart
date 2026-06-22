import 'package:darp_app/features/notifications/data/model/notification_model.dart';

sealed class NotificationsState {
  const NotificationsState();
}

final class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

final class NotificationsLoadingState extends NotificationsState {
  const NotificationsLoadingState();
}

final class NotificationsSuccessState extends NotificationsState {
  final List<NotificationModel> notifications;
  const NotificationsSuccessState(this.notifications);
}

final class NotificationsErrorState extends NotificationsState {
  final String message;
  const NotificationsErrorState(this.message);
}

final class MarkReadLoadingState extends NotificationsState {
  const MarkReadLoadingState();
}

final class MarkReadSuccessState extends NotificationsState {
  const MarkReadSuccessState();
}

final class MarkReadErrorState extends NotificationsState {
  final String message;
  const MarkReadErrorState(this.message);
}
