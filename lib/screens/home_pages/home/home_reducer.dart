import 'package:active_matrimonial_flutter_app/main.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/home/home_action.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/home/home_state.dart';
import 'package:active_matrimonial_flutter_app/screens/ignore/add_ignore_middleware.dart';
import 'package:flutter/material.dart';

HomeState? home_reducer(HomeState? state, action) {

  if (action is AddToIgnoreListFromHome) {
    return _addToIgnore(state!, action);
  }

  // ── Initial page 1 load ───────────────────────────────────────────────────
  if (action is HomeStoreAction) {
    final allMembers = action.payload!.data ?? [];
    state!.isFetching = false;
    // Show ALL members returned — filtering already done in home_repository
    state.homeDataList = List.from(allMembers);
    state.isLoadingMore = false;
    state.currentIndex = 0;
    state.currentPage = 1;
    // If server returned empty list there are no more pages
    state.hasMorePages = allMembers.isNotEmpty;
    return state;
  }

  if (action is HomeFailureAction) {
    state!.isFetching = false;
    state.error = action.error;
    return state;
  }

  if (action is SetCurrentIndex) {
    state!.currentIndex = action.payload;
    return state;
  }

  if (action is HomeSetLoadingMoreAction) {
    state!.isLoadingMore = action.isLoadingMore;
    return state;
  }

  // ── Append next page from server ──────────────────────────────────────────
  if (action is HomeAppendPageAction) {
    state!.homeDataList = [
      ...(state.homeDataList ?? []),
      ...action.newMembers,
    ];
    state.isLoadingMore = false;
    state.hasMorePages = action.hasMore;
    state.currentPage = action.page;
    return state;
  }

  // ── Navigation ────────────────────────────────────────────────────────────
  if (action is GoNextPage) {
    state!.controller!.animateToPage(
      state.currentIndex! + 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    return state;
  }

  if (action is GoPrevPage) {
    state!.controller!.animateToPage(
      state.currentIndex! - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    return state;
  }

  return state;
}

_addToIgnore(HomeState state, AddToIgnoreListFromHome action) {
  store.dispatch(addIgnoreMiddleware(userId: action.user.userId!));
  state.homeDataList!.remove(action.user);
  return state;
}