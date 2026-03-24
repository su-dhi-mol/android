import 'package:active_matrimonial_flutter_app/screens/notifications/notification_action.dart';
import 'package:active_matrimonial_flutter_app/screens/notifications/notification_state.dart';
import '../../enums/enums.dart';

NotificationState? notification_reducer(
    NotificationState? state, dynamic action) {
  if (action == Reset.notification) {
    return NotificationState.initialState();
  }
  if (action is StoreNotification) {
    return store_notification(state!, action); // ✅ now returns new state
  }
  if (action is NotificationFailureAction) {
    return NotificationState(
      notification_list: state!.notification_list,
      isFetching: false,
      error: action.error,
      hasMore: state.hasMore,
      page: state.page,
    );
  }
  return state;
}

// ✅ Returns a NEW NotificationState object so Redux detects the change
NotificationState store_notification(
    NotificationState state, StoreNotification action) {
  final isLastPage = action.payload!.meta!.lastPage == state.page;

  return NotificationState(
    isFetching: false,
    page: isLastPage ? state.page : state.page + 1,
    hasMore: !isLastPage,
    error: state.error,
    notification_list: [
      ...state.notification_list ?? [],
      ...action.payload!.data ?? [],
    ],
  );
}