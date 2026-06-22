import 'package:darp_app/features/notifications/data/repo/notification_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'notifications_states.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationRepo _repo;

  NotificationsCubit(this._repo) : super(const NotificationsInitial());

  Future<void> getNotifications() async {
    emit(const NotificationsLoadingState());
    final result = await _repo.getNotifications();
    result.fold(
      (failure) => emit(NotificationsErrorState(failure.message)),
      (notifications) => emit(NotificationsSuccessState(notifications)),
    );
  }

  Future<void> markAsRead(String notificationId) async {
    final result = await _repo.markAsRead(notificationId);
    result.fold(
      (failure) => emit(MarkReadErrorState(failure.message)),
      (_) {
        emit(const MarkReadSuccessState());
        getNotifications();
      },
    );
  }

  Future<void> markAllAsRead() async {
    emit(const MarkReadLoadingState());
    final result = await _repo.markAllAsRead();
    result.fold(
      (failure) => emit(MarkReadErrorState(failure.message)),
      (_) {
        emit(const MarkReadSuccessState());
        getNotifications();
      },
    );
  }
}
