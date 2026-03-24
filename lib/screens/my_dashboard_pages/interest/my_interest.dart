import 'package:active_matrimonial_flutter_app/components/common_app_bar.dart';
import 'package:active_matrimonial_flutter_app/components/common_widget.dart';
import 'package:active_matrimonial_flutter_app/components/my_images.dart';
import 'package:active_matrimonial_flutter_app/components/my_interest_card.dart';
import 'package:active_matrimonial_flutter_app/const/my_theme.dart';
import 'package:active_matrimonial_flutter_app/const/style.dart';
import 'package:active_matrimonial_flutter_app/helpers/device_info.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/interest/my_interest_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/interest_request/accept_interest_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/interest_request/interest_request_action.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/interest_request/interest_request_middleware.dart';
import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';

import '../../../helpers/aiz_route.dart';
import '../../../middleware/profile_view_middleware.dart';
import '../../user_pages/user_public_profile.dart';

class MyInterest extends StatefulWidget {
  const MyInterest({Key? key}) : super(key: key);

  @override
  State<MyInterest> createState() => _MyInterestState();
}

class _MyInterestState extends State<MyInterest>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ScrollController sentScrollController = ScrollController();
  ScrollController receivedScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    if (!store.state.userVerifyState!.isApprove!) {
      OneContext().pop();
      store.dispatch(
        ShowMessageAction(
          msg: "Please verify your account",
          color: MyTheme.failure,
        ),
      );
    } else {
      // Load Interest Sent
      store.dispatch(Reset.myInterestList);
      store.dispatch(myInterestMiddleware());

      // Load Interest Received
      store.dispatch(Reset.interestRequestList);
      store.dispatch(interestRequestMiddleware());
    }

    // Pagination for sent
    sentScrollController.addListener(() {
      if (sentScrollController.position.maxScrollExtent ==
          sentScrollController.offset) {
        if (store.state.myInterestState!.hasMore!) {
          store.dispatch(myInterestMiddleware());
        }
      }
    });

    // Pagination for received
    receivedScrollController.addListener(() {
      if (receivedScrollController.position.maxScrollExtent ==
          receivedScrollController.offset) {
        if (store.state.interestRequestState!.hasMore!) {
          store.dispatch(interestRequestMiddleware());
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    sentScrollController.dispose();
    receivedScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, AppState>(
      converter: (store) => store.state,
      builder: (_, state) => Scaffold(
        appBar: CommonAppBar(
          text: AppLocalizations.of(context)!.my_interest_screen_appbar_title,
        ).build(context),
        body: Column(
          children: [
            // ── Tab Bar ──
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      MyTheme.gradient_color_1,
                      MyTheme.gradient_color_2,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.black54,
                labelStyle: Styles.bold_white_14,
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: 'Interest Received'),
                  Tab(text: 'Interest Sent'),
                ],
              ),
            ),

            // ── Tab Views ──
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // Tab 1: Interest Received
                  _buildReceivedTab(context, state),
                  // Tab 2: Interest Sent
                  _buildSentTab(context, state),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── INTEREST RECEIVED (from interest_request) ──
  Widget _buildReceivedTab(BuildContext mainContext, AppState state) {
    if (state.interestRequestState!.isFetching!) {
      return CommonWidget.circularIndicator;
    }
    return RefreshIndicator(
      onRefresh: () async {
        store.dispatch(Reset.interestRequestList);
        store.dispatch(interestRequestMiddleware());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: receivedScrollController,
        child: state.interestRequestState!.interestRequestList!.isNotEmpty
            ? ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount:
          state.interestRequestState!.interestRequestList!.length + 1,
          separatorBuilder: (context, index) =>
          state.interestRequestState!
              .interestRequestList![index] ==
              null
              ? Const.heightShrink
              : Const.height15,
          itemBuilder: (context, index) {
            if (index ==
                state
                    .interestRequestState!.interestRequestList!.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Center(
                  child: state.interestRequestState!.hasMore!
                      ? CircularProgressIndicator(
                      color: MyTheme.storm_grey)
                      : const Text('No more data'),
                ),
              );
            }
            if (state.interestRequestState!.interestRequestList![index] ==
                null) {
              return Const.heightShrink;
            }
            return GestureDetector(
              onTap: () {
                AIZRoute.push(
                  context,
                  UserPublicProfile(
                    userId: state.interestRequestState!
                        .interestRequestList![index].userId!,
                  ),
                  middleware: ProfileViewMiddleware(
                    context: context,
                    user: store.state.authState?.userData,
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: 17, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  const BorderRadius.all(Radius.circular(12.0)),
                  boxShadow: [CommonWidget.box_shadow()],
                ),
                child: Row(
                  children: [
                    SizedBox(
                      height: 145,
                      width: 84.0,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12.0),
                          bottomLeft: Radius.circular(12.0),
                        ),
                        child: MyImages.normalImage(state
                            .interestRequestState!
                            .interestRequestList![index]
                            .photo),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 14.0,
                            top: 16.0,
                            right: 10.0,
                            bottom: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  state
                                      .interestRequestState!
                                      .interestRequestList![index]
                                      .name,
                                  style: Styles.bold_arsenic_14,
                                ),
                                state
                                    .interestRequestState!
                                    .interestRequestList![index]
                                    .status ==
                                    "Approved"
                                    ? Container(
                                  decoration: BoxDecoration(
                                    color: MyTheme.medium_sea_green,
                                    borderRadius:
                                    const BorderRadius.all(
                                        Radius.circular(4.0)),
                                  ),
                                  child: Padding(
                                    padding:
                                    const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5),
                                    child: Text(
                                      state
                                          .interestRequestState!
                                          .interestRequestList![
                                      index]
                                          .status,
                                      style: Styles.bold_white_10,
                                    ),
                                  ),
                                )
                                    : Row(
                                  children: [
                                    InkWell(
                                      onTap: () {
                                        state.interestRequestState!
                                            .index = index;
                                        store.dispatch(
                                            acceptInterestMiddleware(
                                                userId: state
                                                    .interestRequestState!
                                                    .interestRequestList![
                                                index]
                                                    .id));
                                      },
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: const BoxDecoration(
                                            color: Color.fromRGBO(
                                                201, 227, 202, 1),
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(
                                                    32.0))),
                                        child: Center(
                                          child: state.interestRequestState!
                                              .acceptInterest! &&
                                              state.interestRequestState!
                                                  .index ==
                                                  index
                                              ? const SizedBox(
                                              height: 15,
                                              width: 15,
                                              child:
                                              CircularProgressIndicator(
                                                  strokeWidth:
                                                  1))
                                              : const Icon(
                                              Icons.check,
                                              size: 15,
                                              color: Color
                                                  .fromRGBO(
                                                  0,
                                                  169,
                                                  57,
                                                  1)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    InkWell(
                                      onTap: () {
                                        store.dispatch(RemoveItem(
                                            item: state
                                                .interestRequestState!
                                                .interestRequestList![
                                            index],
                                            context: mainContext));
                                      },
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: const BoxDecoration(
                                            color: Color.fromRGBO(
                                                255, 221, 218, 1),
                                            borderRadius:
                                            BorderRadius.all(
                                                Radius.circular(
                                                    32.0))),
                                        child: const Center(
                                          child: Icon(Icons.close,
                                              size: 15,
                                              color: Color.fromRGBO(
                                                  255, 75, 62, 1)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    "${state.interestRequestState!.interestRequestList![index].age} years",
                                    style: Styles.regular_arsenic_14,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    state
                                        .interestRequestState!
                                        .interestRequestList![index]
                                        .country,
                                    style: Styles.regular_arsenic_14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    state
                                        .interestRequestState!
                                        .interestRequestList![index]
                                        .religion,
                                    style: Styles.regular_arsenic_14,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    state
                                        .interestRequestState!
                                        .interestRequestList![index]
                                        .mothereTongue,
                                    style: Styles.regular_arsenic_14,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        )
            : SizedBox(
          height: DeviceInfo(context).height,
          child: CommonWidget.noData,
        ),
      ),
    );
  }

  // ── INTEREST SENT (from my_interest) ──
  Widget _buildSentTab(BuildContext mainContext, AppState state) {
    if (state.myInterestState!.isFetching!) {
      return CommonWidget.circularIndicator;
    }
    return RefreshIndicator(
      onRefresh: () async {
        store.dispatch(Reset.myInterestList);
        store.dispatch(myInterestMiddleware());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: sentScrollController,
        child: state.myInterestState!.myInterestList!.isNotEmpty
            ? ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: state.myInterestState!.myInterestList!.length + 1,
          separatorBuilder: (context, index) =>
          state.myInterestState!.myInterestList![index] == null
              ? Const.heightShrink
              : Const.height15,
          itemBuilder: (context, index) {
            if (index == state.myInterestState!.myInterestList!.length) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: state.myInterestState!.hasMore!
                    ? CommonWidget.circularIndicator
                    : CommonWidget.noMoreData,
              );
            }
            if (state.myInterestState!.myInterestList![index] == null) {
              return Const.heightShrink;
            }
            return GestureDetector(
              onTap: () {
                AIZRoute.push(
                  context,
                  UserPublicProfile(
                    userId: state
                        .myInterestState!.myInterestList![index].userId!,
                  ),
                  middleware: ProfileViewMiddleware(
                    context: context,
                    user: store.state.authState?.userData,
                  ),
                );
              },
              child: MyInterestCard(
                photo: state.myInterestState!.myInterestList![index].photo,
                name: state.myInterestState!.myInterestList![index].name,
                status:
                state.myInterestState!.myInterestList![index].status,
                age: state.myInterestState!.myInterestList![index].age,
                country:
                state.myInterestState!.myInterestList![index].country,
                religion:
                state.myInterestState!.myInterestList![index].religion,
                motherTongue: state
                    .myInterestState!.myInterestList![index].mothereTongue,
              ),
            );
          },
        )
            : state.myInterestState!.fullReset!
            ? Container()
            : SizedBox(
          height: DeviceInfo(context).height,
          child: CommonWidget.noData,
        ),
      ),
    );
  }
}