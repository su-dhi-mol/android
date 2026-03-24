import 'package:active_matrimonial_flutter_app/redux/app/app_state.dart';
import 'package:active_matrimonial_flutter_app/repository/home_repository.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/home/home_action.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/home/home_state.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:redux/redux.dart';
import 'package:redux_thunk/redux_thunk.dart';

void _preloadImages(List members, int from, int to) {
  final end = to.clamp(0, members.length);
  for (int i = from; i < end; i++) {
    final photo = members[i].photo;
    if (photo != null && (photo as String).isNotEmpty) {
      CachedNetworkImageProvider(photo).resolve(const ImageConfiguration());
    }
  }
}

ThunkAction<AppState> homeMiddleware() {
  return (Store<AppState> store) async {
    try {
      var data = await HomeRepository().fetchHome(page: 1);
      store.dispatch(HomeStoreAction(payload: data));
      final members = data.data ?? [];
      _preloadImages(members, 0, 10);
    } catch (e) {
      store.dispatch(HomeFailureAction(error: e.toString()));
      debugPrint(e.toString());
    }
  };
}

ThunkAction<AppState> loadMoreMembersMiddleware() {
  return (Store<AppState> store) async {
    // matched-profile API returns all members at once — no pagination needed
    return;
  };
}