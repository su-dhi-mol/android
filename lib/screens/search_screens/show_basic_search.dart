import 'package:active_matrimonial_flutter_app/components/common_app_bar.dart';
import 'package:active_matrimonial_flutter_app/components/common_widget.dart';
import 'package:active_matrimonial_flutter_app/components/my_images.dart';
import 'package:active_matrimonial_flutter_app/const/const.dart';
import 'package:active_matrimonial_flutter_app/const/style.dart';
import 'package:active_matrimonial_flutter_app/helpers/aiz_route.dart';
import 'package:active_matrimonial_flutter_app/helpers/device_info.dart';
import 'package:active_matrimonial_flutter_app/middleware/profile_view_middleware.dart';
import 'package:active_matrimonial_flutter_app/redux/app/app_state.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:active_matrimonial_flutter_app/screens/user_pages/user_public_profile.dart';
import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';

class ShowBasicSearch extends StatelessWidget {
  const ShowBasicSearch({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, AppState>(
      converter: (store) => store.state,
      builder: (_, state) => Scaffold(
        appBar: CommonAppBar(
          text: AppLocalizations.of(context)!.show_search,
        ).build(context),
        body: state.basicSearchState!.isFetching!
            ? _buildSkeletonLoader()
            : buildBody(context, state),
      ),
    );
  }

  /// Skeleton loader - looks much better than a spinning circle
  Widget _buildSkeletonLoader() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) => _SkeletonCard(),
    );
  }

  Widget buildBody(BuildContext context, AppState state) {
    return SizedBox(
      height: DeviceInfo(context).height,
      child: state.basicSearchState!.searchList!.isNotEmpty
          ? ListView.separated(
        itemCount: state.basicSearchState!.searchList!.length,
        separatorBuilder: (BuildContext context, int index) =>
        const SizedBox(height: 14),
        itemBuilder: (BuildContext context, int index) {
          return Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Const.kPaddingHorizontal),
            child: GestureDetector(
              onTap: () {
                AIZRoute.push(
                    context,
                    UserPublicProfile(
                      userId: state
                          .basicSearchState!.searchList![index].userId,
                    ),
                    middleware: ProfileViewMiddleware(
                        context: context,
                        user: store.state.authState?.userData));
              },
              child: Container(
                width: DeviceInfo(context).width,
                height: 120.0,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.0),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      offset: const Offset(0, 5.0),
                      blurRadius: 10.0,
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Container(
                        height: 72,
                        width: 72,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: MyImages.normalImage(state
                              .basicSearchState!
                              .searchList![index]
                              .photo),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.basicSearchState!.searchList![index]
                                .firstName +
                                ' ' +
                                state.basicSearchState!.searchList![index]
                                    .lastName,
                            style: Styles.medium_arsenic_14,
                          ),
                          Const.height5,
                          Row(
                            children: [
                              Text(
                                AppLocalizations.of(context)!
                                    .common_screen_member_id,
                                style: Styles.regular_storm_grey_12,
                              ),
                              Text(
                                state.basicSearchState!.searchList![index]
                                    .code,
                                style: Styles.bold_storm_grey_12,
                              )
                            ],
                          ),
                          Const.height10,
                          Text(
                              "${state.basicSearchState!.searchList![index].age} yrs ${state.basicSearchState!.searchList![index].height} feet ${state.basicSearchState!.searchList![index].maritalStatus}",
                              style: Styles.regular_storm_grey_12),
                          Text(
                              "${state.basicSearchState!.searchList![index].religion}, ${state.basicSearchState!.searchList![index].caste}",
                              style: Styles.regular_storm_grey_12)
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          );
        },
      )
          : CommonWidget.noData,
    );
  }
}

/// Animated skeleton card shown while loading
class _SkeletonCard extends StatefulWidget {
  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: double.infinity,
        height: 120.0,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              offset: const Offset(0, 5.0),
              blurRadius: 10.0,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar placeholder
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Container(
                height: 72,
                width: 72,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
            // Text placeholders
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 14,
                      width: 140,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 100,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 12,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}