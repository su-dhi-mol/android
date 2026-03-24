import 'package:active_matrimonial_flutter_app/models_response/common_models/member_data.dart';
import 'package:flutter/material.dart';

class HomeState {
  bool? isFetching;
  List<MemberData>? homeDataList; // all visible members so far
  String? error;
  int? currentIndex;
  bool isLoadingMore;
  int currentPage;
  bool hasMorePages;

  // Trigger load more when this many profiles from the end
  static const int loadMoreThreshold = 5;

  PageController? controller =
  PageController(initialPage: 0, viewportFraction: 1);
  TextEditingController? reportController = TextEditingController();

  HomeState({
    this.error,
    this.isFetching,
    this.homeDataList,
    this.currentIndex,
    this.controller,
    this.reportController,
    this.isLoadingMore = false,
    this.currentPage = 1,
    this.hasMorePages = true,
  });

  HomeState.initialState()
      : isFetching = true,
        error = '',
        currentIndex = 0,
        isLoadingMore = false,
        currentPage = 1,
        hasMorePages = true,
        homeDataList = [];
}