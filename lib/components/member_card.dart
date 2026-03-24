import 'package:active_matrimonial_flutter_app/helpers/aiz_route.dart';
import 'package:active_matrimonial_flutter_app/main.dart';
import 'package:active_matrimonial_flutter_app/middleware/profile_view_middleware.dart';
import 'package:active_matrimonial_flutter_app/models_response/common_models/member_data.dart';
import 'package:active_matrimonial_flutter_app/redux/libs/helpers/show_message_state.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';

import '../const/const.dart';
import '../const/my_theme.dart';
import '../const/style.dart';
import '../screens/user_pages/user_public_profile.dart';
import 'common_widget.dart';
import 'custom_popup.dart';

class MemberCard extends StatelessWidget {
  final bool isFetching;
  final bool isLogin;
  final List<MemberData> memberList;
  final PageController controller;
  final bool isProfileView;
  final String memberType;

  const MemberCard({
    super.key,
    required this.isFetching,
    required this.isLogin,
    required this.memberList,
    required this.controller,
    required this.isProfileView,
    required this.memberType,
  });

  void _onCardTap(BuildContext context, int index) {
    if (isLogin) {
      if (isProfileView && memberType == 'Free') {
        store.dispatch(
            ShowMessageAction(msg: "Please update your package."));
      } else {
        AIZRoute.push(
          context,
          UserPublicProfile(userId: memberList[index].userId!),
          middleware: ProfileViewMiddleware(
            context: context,
            user: store.state.authState?.userData,
          ),
        );
      }
    } else {
      CustomPopUp(context).loginDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      child: isFetching
          ? CommonWidget.circularIndicator
          : memberList.isNotEmpty
          ? ListView.separated(
        padding: EdgeInsets.symmetric(
            horizontal: Const.kPaddingHorizontal),
        controller: controller,
        scrollDirection: Axis.horizontal,

        // ✅ FIX 1: Don't keep offscreen cards in memory
        addAutomaticKeepAlives: false,

        // ✅ FIX 2: Isolate repaints per card
        addRepaintBoundaries: true,

        itemCount: memberList.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (BuildContext context, int index) {
          final member = memberList[index]; // ✅ FIX 3: cache lookup

          return RepaintBoundary( // ✅ FIX 4: extra repaint isolation
            child: GestureDetector(
              onTap: () => _onCardTap(context, index),
              child: _MemberCardItem(member: member),
            ),
          );
        },
      )
          : CommonWidget.noData,
    );
  }
}

// ─────────────────────────────────────────
// EXTRACTED CARD ITEM
// Separating this widget means Flutter can
// rebuild only the card that changes, not
// the entire list.
// ─────────────────────────────────────────
class _MemberCardItem extends StatelessWidget {
  final MemberData member;

  const _MemberCardItem({required this.member});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 360,
      width: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // ✅ FIX 5: CachedNetworkImage replaces MyImage.imageProvider
            // - Caches decoded images in memory so re-scrolling is instant
            // - memCacheWidth/Height resizes in memory = less RAM used
            // - fadeInDuration keeps transitions smooth
            CachedNetworkImage(
              imageUrl: member.photo ?? '',
              fit: BoxFit.cover,
              memCacheWidth: 440,   // 220 * 2x for retina screens
              memCacheHeight: 720,  // 360 * 2x for retina screens
              fadeInDuration: const Duration(milliseconds: 150),
              placeholder: (context, url) => const _CardPlaceholder(),
              errorWidget: (context, url, error) => const _CardPlaceholder(),
            ),

            // ✅ FIX 6: const gradient — never rebuilds
            const _CardGradient(),

            // Info overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _CardInfo(member: member),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// GRADIENT — const so Flutter never repaints
// ─────────────────────────────────────────
class _CardGradient extends StatelessWidget {
  const _CardGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16.0)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.4, 1.0],
          colors: [Colors.transparent, Colors.black],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// CARD INFO — separated so only text rebuilds
// ─────────────────────────────────────────
class _CardInfo extends StatelessWidget {
  final MemberData member;

  const _CardInfo({required this.member});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name
          Text(
            member.name ?? "",
            style: Styles.bold_white_16,
          ),
          const SizedBox(height: 2),

          // Member ID
          Row(
            children: [
              Text(
                AppLocalizations.of(context)!.common_screen_member_id,
                style: const TextStyle(color: MyTheme.white),
              ),
              Text(
                member.code ?? "",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────
// PLACEHOLDER — shown while image loads
// ─────────────────────────────────────────
class _CardPlaceholder extends StatelessWidget {
  const _CardPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFBDBDBD),
      child: Center(
        child: Icon(Icons.person, size: 80, color: Color(0xFF9E9E9E)),
      ),
    );
  }
}