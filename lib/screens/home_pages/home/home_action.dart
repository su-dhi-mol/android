import 'package:active_matrimonial_flutter_app/models_response/common_models/member_data.dart';
import 'package:active_matrimonial_flutter_app/models_response/home_response.dart';

class HomeStoreAction {
  HomeResponse? payload;
  HomeStoreAction({this.payload});
  @override
  String toString() => 'HomeStoreAction{payload: $payload}';
}

class HomeFailureAction {
  String? error;
  HomeFailureAction({this.error});
  @override
  String toString() => 'HomeFailureAction{error: $error}';
}

class AddToIgnoreListFromHome {
  var context;
  MemberData user;
  AddToIgnoreListFromHome({required this.user, this.context});
  @override
  String toString() =>
      'AddToIgnoreListFromHome{context: $context, user: $user}';
}

class SetCurrentIndex {
  int? payload;
  SetCurrentIndex({this.payload});
  @override
  String toString() => 'SetCurrentIndex{payload: $payload}';
}

class GoNextPage {
  @override
  String toString() => 'GoNextPage{}';
}

class GoPrevPage {
  @override
  String toString() => 'GoPrevPage{}';
}

class HomeSetLoadingMoreAction {
  final bool isLoadingMore;
  HomeSetLoadingMoreAction({required this.isLoadingMore});
}

// Appends next page members fetched from server
class HomeAppendPageAction {
  final List newMembers;
  final int page;
  final bool hasMore;
  HomeAppendPageAction({
    required this.newMembers,
    required this.page,
    required this.hasMore,
  });
}