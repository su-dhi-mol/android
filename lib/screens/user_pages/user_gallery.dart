import 'package:active_matrimonial_flutter_app/screens/full_screen_image_viewer.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/gallery/my_gallery.dart';
import 'package:active_matrimonial_flutter_app/screens/user_pages/public_profile_action.dart';
import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';

import '../../components/common_widget.dart';
import '../../components/my_images.dart';
import '../../const/my_theme.dart';
import '../../const/style.dart';
import '../../helpers/main_helpers.dart';
import '../core.dart';
import '../profile_and_gallery_picture_rqst/gallery_picture_view_request_send.dart';

class UserGallery extends StatelessWidget {
  final AppState state;
  final bool? isAuthUser;
  final int userId;

  const UserGallery(
      {required this.state, required this.isAuthUser, required this.userId});

  @override
  Widget build(BuildContext context) {
    final photos = state.publicProfileState!.photogallery ?? [];

    return Padding(
      padding: const EdgeInsets.only(
          right: 24.0, left: 24.0, bottom: 10, top: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── 3 fixed photo slots ──────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(3, (index) {
              final hasImage = index < photos.length;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index < 2 ? 12.0 : 0),
                  child: hasImage
                      ? _buildPhotoSlot(context, photos, index)
                      : _buildEmptySlot(context),
                ),
              );
            }),
          ),

          // ── Gallery lock/request section ─────────────────────────
          if (settingIsActive("gallery_image_privacy", "only_me"))
            _buildGalleryLockSection(context, photos),
        ],
      ),
    );
  }

  // ── Photo slot (tap to enlarge) ──────────────────────────────────────────
  Widget _buildPhotoSlot(BuildContext context, List photos, int index) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullScreenImage(
              imageUrl: photos[index].imagePath,
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 120,
          width: double.infinity,
          child: MyImages.normalImage(
            photos[index].imagePath,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  // ── Empty slot (+ for own profile, grey for others) ─────────────────────
  Widget _buildEmptySlot(BuildContext context) {
    return GestureDetector(
      onTap: isAuthUser!
          ? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MyGallery(),
          ),
        );
      }
          : null,
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Center(
          child: Icon(
            isAuthUser! ? Icons.add : Icons.image_not_supported_outlined,
            color: Colors.grey,
            size: 36,
          ),
        ),
      ),
    );
  }

  // ── Gallery lock section ─────────────────────────────────────────────────
  Widget _buildGalleryLockSection(BuildContext context, List photos) {
    final isLocked =
        state.memberInfoState?.memberInfo?.galleryViewRequestStatus == null ||
            !(state.memberInfoState!.memberInfo!.galleryViewRequestStatus!) ||
            photos.isEmpty;

    if (!isLocked) return const SizedBox.shrink();

    return Column(
      children: [
        const SizedBox(height: 16),
        Image.asset(
          'assets/icon/icon_lock.png',
          color: MyTheme.arsenic,
          height: 25,
          width: 25,
        ),
        TextButton(
          onPressed: () {
            if (!isAuthUser!) {
              state.accountState!.profileData!.currentPackageInfo!
                  .packageExpiry ==
                  "Expired" ||
                  state.accountState!.profileData!
                      .remainingGalleryImageView ==
                      0
                  ? store.dispatch(ShowMessageAction(
                msg: "Please Upgrade your Package",
              ))
                  : showDialog<void>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text(
                      'Gallery Image View',
                      style: Styles.bold_arsenic_14,
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Divider(thickness: 1),
                        Text(
                          "Remaining Gallery Picture View: ${state.accountState!.profileData!.remainingGalleryImageView} times",
                          textAlign: TextAlign.center,
                          style: Styles.regular_gull_grey_12,
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          "N.B. Requesting to See This Member Gallery Picture Will Cost 1 From Remaining Gallery Picture View.",
                          style: TextStyle(
                              color: Colors.redAccent, fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                        const Divider(thickness: 1),
                      ],
                    ),
                    actions: <Widget>[
                      TextButton(
                        style: TextButton.styleFrom(
                          textStyle:
                          Theme.of(context).textTheme.labelLarge,
                          backgroundColor: MyTheme.zircon,
                        ),
                        child: const Text('Close',
                            style: TextStyle(color: Colors.black)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          textStyle:
                          Theme.of(context).textTheme.labelLarge,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              gradient: Styles.buildLinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight)),
                          child: const Text('Confirm',
                              style: TextStyle(color: MyTheme.white)),
                        ),
                        onPressed: () {
                          pleaseWaitDialog();
                          store.dispatch(
                              sendGalleryPictureViewRequestAction(
                                id: userId,
                              ));
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  );
                },
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: MyTheme.light_grey,
              gradient: !isAuthUser!
                  ? Styles.buildLinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight)
                  : null,
            ),
            child: Text(
              'Send Gallery Photo View Request',
              style: Styles.bold_white_12,
            ),
          ),
        ),
      ],
    );
  }

  pleaseWaitDialog() {
    return OneContext().showDialog<void>(
      builder: (BuildContext context) {
        store.state.publicProfileState!.loadingContext = context;
        store.state.publicProfileState!.galleryLoadingContext = context;
        return AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CommonWidget.circularIndicator,
              const Text(
                'Please Wait',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        );
      },
    );
  }
}