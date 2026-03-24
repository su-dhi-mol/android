import 'dart:io';

import 'package:active_matrimonial_flutter_app/components/common_widget.dart';
import 'package:active_matrimonial_flutter_app/components/container_with_icon.dart';
import 'package:active_matrimonial_flutter_app/components/custom_popup.dart';
import 'package:active_matrimonial_flutter_app/components/my_circular_indicator.dart';
import 'package:active_matrimonial_flutter_app/const/my_theme.dart';
import 'package:active_matrimonial_flutter_app/const/style.dart';
import 'package:active_matrimonial_flutter_app/helpers/aiz_route.dart';
import 'package:active_matrimonial_flutter_app/helpers/device_info.dart';
import 'package:active_matrimonial_flutter_app/helpers/main_helpers.dart';
import 'package:active_matrimonial_flutter_app/helpers/navigator_push.dart';
import 'package:active_matrimonial_flutter_app/middleware/profile_view_middleware.dart';
import 'package:active_matrimonial_flutter_app/redux/libs/report/report_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/account/account_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/home/home_action.dart';
import 'package:active_matrimonial_flutter_app/repository/home_repository.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/home/home_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/home/home_state.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/interest/express_interest_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/shortlist/add_shortlist_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/notifications/notification_get_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/notifications/notifications.dart';
import 'package:active_matrimonial_flutter_app/screens/search_screens/search.dart';
import 'package:active_matrimonial_flutter_app/screens/user_pages/user_public_profile.dart';
import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';
import 'package:active_matrimonial_flutter_app/models_response/notifications_get_response.dart';

import '../../../app_config.dart';
import '../../../helpers/shared_pref.dart';
import '../../auth/verify/verify_action.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {

  void onRefresh() {
    HomeRepository.clearCache();
    store.dispatch(accountMiddleware());
    store.dispatch(homeMiddleware());
    _loadNotifications();
  }

  @override
  void initState() {
    super.initState();
    store.dispatch(accountMiddleware());
    store.dispatch(getUserIsApproveAction());

    // ✅ homeMiddleware now fetches the logged-in user's religionId
    // from the API internally before filtering — no delay needed
    store.dispatch(homeMiddleware());

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) _loadNotifications();
    });
  }

  void _loadNotifications() {
    if (!SharedPref().isLoggedIn) return;
    store.dispatch(notificationGetMiddleware());
  }

  static Future<void> _updateLauncherBadge(int count) async {
    try {
      final supported = await AppBadgePlus.isSupported();
      if (!supported) return;
      AppBadgePlus.updateBadge(count);
    } catch (_) {}
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double? screenWidth = DeviceInfo(context).width;
    double? screenHeight = DeviceInfo(context).height;

    return StoreConnector<AppState, HomeViewModel>(
      distinct: true,
      converter: (store) => HomeViewModel.fromStore(store),
      builder: (_, HomeViewModel vm) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateLauncherBadge(vm.unreadNotificationCount);
        });

        return WillPopScope(
          onWillPop: () async {
            final shouldPop = (await OneContext().showDialog<bool>(
              builder: (BuildContext context) => _exitAlertDialog(context),
            ))!;
            return shouldPop;
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            appBar: _buildAppBar(context, screenHeight, screenWidth, vm)
            as PreferredSizeWidget?,
            body: SafeArea(
              child: vm.isFetch == true
                  ? Center(
                  child: CircularProgressIndicator(
                      color: MyTheme.storm_grey))
                  : vm.activeMembers == null || vm.activeMembers!.isEmpty
                  ? Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: MyTheme.app_accent_color),
                  onPressed: onRefresh,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Something went wrong reload it"),
                      SizedBox(width: 10),
                      Icon(Icons.refresh),
                    ],
                  ),
                ),
              )
                  : RefreshIndicator(
                onRefresh: () {
                  onRefresh();
                  return Future.delayed(const Duration(seconds: 1));
                },
                // ✅ PageView directly — no SingleChildScrollView wrapper
                // This fixes scroll gesture conflicts
                child: _viewCards(vm, context, screenWidth),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _viewCards(HomeViewModel vm, BuildContext context, double? width) {
    return SizedBox.expand(
      child: vm.activeMembers!.isNotEmpty
          ? PageView.builder(
        scrollDirection: Axis.vertical,
        controller: vm.controller,
        physics: const ClampingScrollPhysics(),
        itemCount: vm.activeMembers!.length +
            (vm.isLoadingMore ? 1 : 0) +
            (!vm.hasMorePages && !vm.isLoadingMore ? 1 : 0),
        onPageChanged: (index) {
          store.dispatch(SetCurrentIndex(payload: index));
          SharedPref().showDialog = false;

          final total = vm.activeMembers!.length;
          if (index >= total - HomeState.loadMoreThreshold &&
              !vm.isLoadingMore &&
              vm.hasMorePages) {
            store.dispatch(loadMoreMembersMiddleware());
          }
        },
        itemBuilder: (context, index) {
          final memberCount = vm.activeMembers!.length;

          if (vm.isLoadingMore && index == memberCount) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                      color: MyTheme.app_accent_color),
                  const SizedBox(height: 12),
                  const Text(
                    "Loading more profiles...",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            );
          }

          if (!vm.hasMorePages && index == memberCount) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline,
                      size: 60, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    "No more profiles",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final member = vm.activeMembers![index];

          return RepaintBoundary(
            key: ValueKey(member.userId),
            child: _MemberCard(
              member: member,
              index: index,
              vm: vm,
              width: width,
            ),
          );
        },
      )
          : CommonWidget.noData,
    );
  }

  Widget _buildAppBar(
      BuildContext context, double? height, double? width, HomeViewModel vm) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      elevation: 0.0,
      backgroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Colors.black),
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: Const.kPaddingHorizontal),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Image.asset(
                'assets/logo/appbar_logo.png',
                fit: BoxFit.contain,
                height: width! > 350 ? 36 : 30,
                width: width > 350 ? 46 : 40,
              ),
              const SizedBox(width: 8.3),
              _buildAppName(width),
            ]),
            Row(children: [
              _buildNotificationBell(context, vm.unreadNotificationCount),
              const SizedBox(width: 8.0),
              CommonWidget.social_button(
                gradient: Styles.buildLinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                icon: "icon_search.png",
                onpressed: () {
                  SharedPref().isLoggedIn
                      ? showModalBottomSheet(
                    context: context,
                    builder: (context) =>
                    const SizedBox(height: 1000, child: Search()),
                  )
                      : CustomPopUp(context).loginDialog(context);
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationBell(BuildContext context, int unreadCount) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CommonWidget.social_button(
          gradient: Styles.buildLinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          icon: "icon_bell.png",
          onpressed: () {
            if (SharedPref().isLoggedIn) {
              AppBadgePlus.updateBadge(0);
              NavigatorPush.push(context, const Notifications());
            } else {
              CustomPopUp(context).loginDialog(context);
            }
          },
        ),
        if (unreadCount > 0)
          Positioned(
            top: -5,
            right: -5,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                  color: Colors.red, shape: BoxShape.circle),
              constraints:
              const BoxConstraints(minWidth: 18, minHeight: 18),
              child: Text(
                unreadCount > 99 ? '99+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAppName(double sw) {
    return sw > 350
        ? Text(AppConfig.app_name, style: Styles.bold_app_accent_16)
        : Text(AppConfig.app_name,
        style: const TextStyle(
            fontSize: 10,
            color: MyTheme.app_accent_color,
            fontWeight: FontWeight.bold));
  }

  Widget _exitAlertDialog(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.exit,
          style: Styles.bold_arsenic_14),
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        TextButton(
          onPressed: () =>
          Platform.isAndroid ? SystemNavigator.pop() : exit(0),
          child: Text('Yes', style: Styles.regular_arsenic_14),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('No', style: Styles.regular_arsenic_14),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MEMBER CARD
// ─────────────────────────────────────────────────────────────────────────────
class _MemberCard extends StatelessWidget {
  final dynamic member;
  final int index;
  final HomeViewModel vm;
  final double? width;

  const _MemberCard({
    required this.member,
    required this.index,
    required this.vm,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: member.photo ?? '',
              fit: BoxFit.cover,
              memCacheWidth: 600,
              memCacheHeight: 900,
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (context, url) => const ColoredBox(
                color: Color(0xFFBDBDBD),
                child: Center(
                  child: Icon(Icons.person, size: 80, color: Color(0xFF9E9E9E)),
                ),
              ),
              errorWidget: (context, url, error) => const ColoredBox(
                color: Color(0xFFBDBDBD),
                child: Center(
                  child: Icon(Icons.person, size: 80, color: Color(0xFF9E9E9E)),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.4, 1.0],
                  colors: [Colors.transparent, Colors.black],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildNameAndId(context),
                    _buildAgeAndFullProfile(context),
                    const SizedBox(height: 10),
                    _buildActionButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNameAndId(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              member.name == ''
                  ? const Text('')
                  : width! > 350
                  ? Text('${member.name}', style: Styles.bold_white_16)
                  : Text('${member.name}', style: Styles.bold_white_14),
              const SizedBox(width: 7),
              member.membership == 2
                  ? ImageIcon(
                  const AssetImage('assets/icon/icon_premium.png'),
                  size: 18,
                  color: MyTheme.icon_premium_color)
                  : const SizedBox(),
            ]),
            const SizedBox(height: 7),
            Row(children: [
              Text(
                AppLocalizations.of(context)!.common_screen_member_id,
                style: const TextStyle(color: MyTheme.white),
              ),
              Text(
                member.code ?? '',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ]),
          ],
        ),
        PopupMenuButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          child: const SizedBox(
              width: 16,
              child: Icon(Icons.more_vert, color: Colors.white)),
          onSelected: (dynamic value) {
            if (value.toString().toLowerCase() == 'report') {
              showDialog(
                context: context,
                builder: (ctx) => _buildReportDialog(ctx),
              );
            }
          },
          itemBuilder: (context) => ['Report']
              .map((e) => PopupMenuItem(
            height: 30,
            value: e,
            child: Text(e,
                style: const TextStyle(color: Colors.black)),
          ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildAgeAndFullProfile(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const ImageIcon(AssetImage('assets/icon/icon_person.png'),
                  size: 12, color: MyTheme.white),
              const SizedBox(width: 5),
              Text('${member.age} yrs, ${member.height} ft',
                  style: const TextStyle(color: Colors.white)),
            ]),
            Row(children: [
              const ImageIcon(AssetImage('assets/icon/icon_location.png'),
                  size: 12, color: MyTheme.white),
              const SizedBox(width: 5),
              Text('${member.country}',
                  style: const TextStyle(color: Colors.white)),
            ]),
          ],
        ),
        TextButton(
          onPressed: () {
            AIZRoute.push(
              context,
              UserPublicProfile(userId: member.userId),
              middleware: ProfileViewMiddleware(
                  context: context,
                  user: store.state.authState?.userData),
            );
          },
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all<Color>(
                Colors.white.withOpacity(0.1)),
            shape: MaterialStateProperty.all(RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30.0))),
            side: MaterialStateProperty.all(
                const BorderSide(color: Colors.white)),
          ),
          child: Text(
            AppLocalizations.of(context)!.home_screen_full_profile,
            style: Styles.bold_white_12,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ContainerWithIcon(
          onpressed: () => vm.goToPrev!(),
          icon: 'icon_left.png',
          width: 40,
          height: 40,
          radius: 20,
          opacity: 0.1,
          color: Colors.white,
        ),
        Row(
          children: [
            ContainerWithIcon(
              onpressed: () {
                if (!store.state.userVerifyState!.isApprove!) {
                  store.dispatch(ShowMessageAction(
                      msg: "Please verify your account",
                      color: MyTheme.failure));
                } else {
                  vm.ignoreUser!(user: member);
                }
              },
              icon: 'icon_ignore.png',
              width: 40,
              height: 40,
              radius: 20,
              gradient: Styles.buildLinearGradient(
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            SizedBox(width: DeviceInfo(context).width! * 0.05),
            vm.packageExpire != "Expired"
                ? vm.myInterestStateLoading == false
                ? ContainerWithIcon(
              onpressed: () {
                if (!store.state.userVerifyState!.isApprove!) {
                  store.dispatch(ShowMessageAction(
                      msg: "Please verify your account",
                      color: MyTheme.failure));
                } else {
                  vm.expressInterest!(userId: member.userId);
                }
              },
              icon: vm.activeMembers![index].interestStatus ==
                  "received interest"
                  ? 'icon_love_full.png'
                  : 'icon_love.png',
              width: 40,
              height: 40,
              radius: 20,
              isChecked:
              vm.activeMembers![index].interestStatus == '1',
              gradient: Styles.buildLinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            )
                : MyCircularIndicator(
              width: 40,
              height: 40,
              radius: 20,
              gradient: Styles.buildLinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            )
                : ContainerWithIcon(
              onpressed: () {
                if (!store.state.userVerifyState!.isApprove!) {
                  store.dispatch(ShowMessageAction(
                      msg: "Please verify your account",
                      color: MyTheme.failure));
                } else {
                  vm.expressInterest!(userId: member.userId);
                }
              },
              icon: vm.activeMembers![index].interestStatus ==
                  "received interest"
                  ? 'icon_love_full.png'
                  : 'icon_love.png',
              width: 40,
              height: 40,
              radius: 20,
              gradient: Styles.buildLinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
            SizedBox(width: DeviceInfo(context).width! * 0.05),
            vm.shortlistStateLoading == false
                ? ContainerWithIcon(
              onpressed: () {
                if (!store.state.userVerifyState!.isApprove!) {
                  store.dispatch(ShowMessageAction(
                      msg: "Please verify your account",
                      color: MyTheme.failure));
                } else {
                  vm.addShortlist!(user: member.userId);
                }
              },
              icon: 'icon_subscribe.png',
              width: 40,
              height: 40,
              radius: 20,
              gradient: Styles.buildLinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            )
                : MyCircularIndicator(
              width: 40,
              height: 40,
              radius: 20,
              gradient: Styles.buildLinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
            ),
          ],
        ),
        ContainerWithIcon(
          onpressed: () => vm.goToNext!(),
          icon: 'icon_right.png',
          width: 40,
          height: 40,
          radius: 20,
          opacity: 0.1,
          color: Colors.white,
        ),
      ],
    );
  }

  Widget _buildReportDialog(BuildContext context) {
    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.common_report_member,
          style: Styles.bold_arsenic_14),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(AppLocalizations.of(context)!.common_report_reason,
              style: Styles.regular_arsenic_14),
          TextField(
            maxLines: 5,
            controller: vm.reportController,
            decoration: InputDecoration(
                filled: true,
                fillColor: MyTheme.solitude,
                border: InputBorder.none),
          ),
        ],
      ),
      actions: [
        TextButton(
          child: Text(AppLocalizations.of(context)!.common_cancel,
              style: Styles.regular_arsenic_14),
          onPressed: () => Navigator.of(context).pop(),
        ),
        TextButton(
          child: Text(AppLocalizations.of(context)!.common_report,
              style: Styles.regular_arsenic_14),
          onPressed: () {
            vm.userReport!(
                user: member.userId, reason: vm.reportController!.text);
            Navigator.of(context).pop();
            vm.reportController!.clear();
          },
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// VIEW MODEL
// ─────────────────────────────────────────────────────────────────────────────
class HomeViewModel {
  bool? isFullProfileView;
  List? activeMembers;
  var isFetch;
  var packageExpire;
  var myInterestStateLoading;
  var shortlistStateLoading;
  var myMembershipType;
  var isShortListed;
  var isInterested;
  final int unreadNotificationCount;
  final bool isLoadingMore;
  final bool hasMorePages;
  PageController? controller;
  TextEditingController? reportController;
  void Function({dynamic user, dynamic reason})? userReport;
  void Function({dynamic user})? addShortlist;
  void Function({required int userId}) expressInterest;
  void Function({dynamic user})? ignoreUser;
  void Function()? goToNext;
  void Function()? goToPrev;

  HomeViewModel({
    this.packageExpire,
    this.isFetch,
    this.activeMembers,
    this.isFullProfileView,
    this.myInterestStateLoading,
    this.shortlistStateLoading,
    this.userReport,
    this.addShortlist,
    required this.expressInterest,
    this.ignoreUser,
    this.myMembershipType,
    this.isInterested,
    this.isShortListed,
    this.controller,
    this.reportController,
    this.goToNext,
    this.goToPrev,
    this.unreadNotificationCount = 0,
    this.isLoadingMore = false,
    this.hasMorePages = true,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! HomeViewModel) return false;
    return other.activeMembers?.length == activeMembers?.length &&
        other.isLoadingMore == isLoadingMore &&
        other.hasMorePages == hasMorePages &&
        other.isFetch == isFetch &&
        other.myInterestStateLoading == myInterestStateLoading &&
        other.shortlistStateLoading == shortlistStateLoading &&
        other.unreadNotificationCount == unreadNotificationCount &&
        other.packageExpire == packageExpire;
  }

  @override
  int get hashCode => Object.hash(
    activeMembers?.length,
    isLoadingMore,
    hasMorePages,
    isFetch,
    myInterestStateLoading,
    shortlistStateLoading,
    unreadNotificationCount,
    packageExpire,
  );

  static HomeViewModel fromStore(Store<AppState> store) {
    final notifications =
        store.state.notificationState?.notification_list ?? [];

    final unreadCount = notifications
        .cast<NotificationData>()
        .where((n) => n.readAt == "New")
        .length;

    return HomeViewModel(
      isFullProfileView:
      settingIsActive("full_profile_show_according_to_membership", "1"),
      activeMembers: store.state.homeState!.homeDataList,
      isFetch: store.state.homeState!.isFetching,
      packageExpire: store
          .state.accountState!.profileData?.currentPackageInfo?.packageExpiry,
      myInterestStateLoading: store.state.myInterestState?.isLoading,
      shortlistStateLoading: store.state.shortlistState?.isLoading,
      myMembershipType: store.state.packageDetailsState!.data?.name,
      controller: store.state.homeState!.controller,
      reportController: store.state.homeState!.reportController,
      unreadNotificationCount: unreadCount,
      isLoadingMore: store.state.homeState!.isLoadingMore,
      hasMorePages: store.state.homeState!.hasMorePages,
      userReport: ({dynamic user, dynamic reason}) =>
          store.dispatch(reportMiddleware(userId: user, reason: reason)),
      addShortlist: ({dynamic user}) =>
          store.dispatch(addShortlistMiddleware(userId: user)),
      expressInterest: ({required int userId}) =>
          store.dispatch(expressInterestMiddleware(userId: userId)),
      ignoreUser: ({dynamic user}) =>
          store.dispatch(AddToIgnoreListFromHome(user: user)),
      goToNext: () => store.dispatch(GoNextPage()),
      goToPrev: () => store.dispatch(GoPrevPage()),
    );
  }
}