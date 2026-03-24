import 'package:active_matrimonial_flutter_app/app_config.dart';
import 'package:active_matrimonial_flutter_app/components/common_widget.dart';
import 'package:active_matrimonial_flutter_app/components/custom_popup.dart';
import 'package:active_matrimonial_flutter_app/components/happy_stories_card.dart';
import 'package:active_matrimonial_flutter_app/const/my_theme.dart';
import 'package:active_matrimonial_flutter_app/const/style.dart';
import 'package:active_matrimonial_flutter_app/helpers/device_info.dart';
import 'package:active_matrimonial_flutter_app/helpers/grid_items.dart';
import 'package:active_matrimonial_flutter_app/helpers/navigator_push.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:active_matrimonial_flutter_app/screens/happy_story/happy_stories.dart';
import 'package:active_matrimonial_flutter_app/screens/notifications/notifications.dart';
import 'package:active_matrimonial_flutter_app/screens/search_screens/search.dart';
import 'package:active_matrimonial_flutter_app/redux/app/app_state.dart';
import 'package:active_matrimonial_flutter_app/repository/explore_repository.dart';
import 'package:active_matrimonial_flutter_app/screens/home_pages/explore/explore_action.dart';
import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';
import 'package:redux/redux.dart';
import 'package:redux_thunk/redux_thunk.dart';

class Explore extends StatefulWidget {
  const Explore({Key? key}) : super(key: key);

  @override
  State<Explore> createState() => _ExploreState();
}

class _ExploreState extends State<Explore> {
  bool isLogin = store.state.authState?.userData?.id != null;
  var _menuList;

  void fetchMenu() {
    var obj = GridItems();
    obj.addMenu();
    _menuList = obj.gridMenuItems;
  }

  ThunkAction<AppState> _fetchHappyStories() {
    return (Store<AppState> store) async {
      try {
        var data = await ExploreRepository().fetchHappyStories();
        store.dispatch(EHappyStoriesStoreAction(payload: data));
      } catch (e) {
        store.dispatch(EHappyStoriesFailureAction(error: e.toString()));
      }
    };
  }

  @override
  void initState() {
    super.initState();
    fetchMenu();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = DeviceInfo(context).width!;

    return StoreConnector<AppState, ExploreViewModel>(
      converter: (store) => ExploreViewModel.fromStore(store),
      onInit: (store) => [
        store.dispatch(_fetchHappyStories()),
      ],
      builder: (_, ExploreViewModel vm) {
        return Scaffold(
          appBar: buildAppBar(context, screenWidth),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Icons Grid ──
                  Padding(
                    padding: const EdgeInsets.only(top: 20, left: 16, right: 16),
                    child: _menuList == null
                        ? const SizedBox.shrink()
                        : GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: _menuList.length,
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 4,
                        childAspectRatio: 1.3,
                      ),
                      itemBuilder: (context, index) {
                        return _menuList[index];
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Happy Stories Section ──
                  InkWell(
                    onTap: () {
                      NavigatorPush.push(context, const HappyStories());
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.home_9_happy_stories,
                            style: Styles.bold_app_accent_22,
                          ),
                          IconButton(
                            onPressed: () {},
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            icon: Image.asset(
                              'assets/icon/icon_right.png',
                              color: MyTheme.gull_grey,
                              height: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  vm.isFetchingHappyStories!
                      ? CommonWidget.circularIndicator
                      : HappyStoriesCard(
                    isFetching: vm.isFetchingHappyStories!,
                    happyStories: vm.happyStories!,
                    controller: vm.happyStoriesController,
                    happyStoriesIndex: vm.happyStoriesIndex!,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  AppBar buildAppBar(BuildContext context, double width) {
    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      elevation: 0.0,
      backgroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Colors.black),
      title: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/logo/appbar_logo.png',
                  fit: BoxFit.contain,
                  height: width > 350 ? 36 : 30,
                  width: width > 350 ? 46 : 40,
                ),
                const SizedBox(width: 8.3),
                Text(
                  AppConfig.app_name,
                  style: width > 350
                      ? Styles.bold_app_accent_16
                      : const TextStyle(
                    fontSize: 10,
                    color: MyTheme.app_accent_color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                CommonWidget.social_button(
                  gradient: Styles.buildLinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                  icon: "icon_bell.png",
                  onpressed: () {
                    isLogin
                        ? NavigatorPush.push(context, const Notifications())
                        : CustomPopUp(context).loginDialog(context);
                  },
                ),
                const SizedBox(width: 8.0),
                CommonWidget.social_button(
                  gradient: Styles.buildLinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight),
                  icon: "icon_search.png",
                  onpressed: () {
                    isLogin
                        ? showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return const SizedBox(
                            height: 1000, child: Search());
                      },
                    )
                        : CustomPopUp(context).loginDialog(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ExploreViewModel {
  bool? isFetchingHappyStories;
  List? happyStories;
  int? happyStoriesIndex;
  final happyStoriesController;

  ExploreViewModel({
    this.isFetchingHappyStories,
    this.happyStories,
    this.happyStoriesIndex,
    this.happyStoriesController,
  });

  static fromStore(Store<AppState> store) {
    return ExploreViewModel(
      isFetchingHappyStories:
      store.state.exploreState!.isFetchingHappyStories ?? false,
      happyStories: store.state.exploreState!.happyStoriesList ?? [],
      happyStoriesIndex: store.state.exploreState!.happyStoriesIndex ?? 0,
      happyStoriesController: store.state.exploreState!.happyStoriesController,
    );
  }
}