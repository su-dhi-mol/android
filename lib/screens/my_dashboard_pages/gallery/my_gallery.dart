import 'package:active_matrimonial_flutter_app/components/common_widget.dart';
import 'package:active_matrimonial_flutter_app/const/my_theme.dart';
import 'package:active_matrimonial_flutter_app/const/style.dart';
import 'package:active_matrimonial_flutter_app/helpers/device_info.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/gallery/gallery_image_middleware.dart';
import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';

import 'package:active_matrimonial_flutter_app/screens/full_screen_image_viewer.dart';
import 'gallery_image_reducer.dart';

class MyGallery extends StatefulWidget {
  const MyGallery({Key? key}) : super(key: key);

  @override
  State<MyGallery> createState() => _MyGalleryState();
}

class _MyGalleryState extends State<MyGallery> {
  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, AppState>(
      converter: (store) => store.state,
      onInit: (store) => [
        if (!store.state.userVerifyState!.isApprove!)
          {
            OneContext().pop(),
            store.dispatch(
              ShowMessageAction(
                msg: "Please verify your account",
                color: MyTheme.failure,
              ),
            ),
          }
        else
          {
            store.dispatch(Reset.myGallery),
            store.dispatch(galleryImageMiddleware()),
          }
      ],
      builder: (_, state) => Scaffold(
        body: RefreshIndicator(
          onRefresh: () => store.dispatch(galleryImageMiddleware()),
          child: Column(
            children: [
              buildGradientBoxContainer(context, state),
              Const.height10,
              buildImageGrid(context, state),
            ],
          ),
        ),
      ),
    );
  }

  // ── 3-slot grid ────────────────────────────────────────────────────────────
  Widget buildImageGrid(BuildContext context, AppState state) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              AppLocalizations.of(context)!.gallery_1_screen_featured_photos,
              style: Styles.bold_arsenic_14,
            ),
          ),
          const SizedBox(height: 16),
          state.galleryImageState!.isFetching!
              ? CommonWidget.circularIndicator
              : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(3, (index) {
                final images =
                state.galleryImageState!.galleryImageList!;
                final hasImage = index < images.length;
                return Expanded(
                  child: Padding(
                    padding:
                    EdgeInsets.only(right: index < 2 ? 12.0 : 0),
                    child: hasImage
                        ? _buildUploadedSlot(
                        state, images[index])
                        : _buildEmptySlot(),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadedSlot(AppState state, dynamic image) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FullScreenImage(
                  imageUrl: image.imagePath,
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 0.75,
              child: Image.network(
                image.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image,
                      color: Colors.grey, size: 40),
                ),
              ),
            ),
          ),
        ),
        // Delete button
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: () => buildDeleteShowDialog(state, image.imageId),
            child: Container(
              height: 28,
              width: 28,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_outline,
                size: 20,
                color: MyTheme.app_accent_color,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptySlot() {
    return GestureDetector(
      onTap: _addNewImage,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: 0.75,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Center(
              child: Icon(
                Icons.add,
                size: 40,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Delete dialog ──────────────────────────────────────────────────────────
  Future<dynamic> buildDeleteShowDialog(AppState state, id) {
    return OneContext().showDialog(
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Are You Sure That You Want To Delete This Image?',
            style: Styles.bold_arsenic_14,
            textAlign: TextAlign.center,
          ),
          content: Text(
            '**N.B. Deleting An Image Will Not Refund Your Remaining Gallery Capacity**',
            style: Styles.regular_arsenic_12,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: const Color.fromRGBO(255, 221, 218, 1),
                ),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: MyTheme.arsenic),
                ),
              ),
              onPressed: () {
                OneContext().popDialog();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                textStyle: Theme.of(context).textTheme.labelLarge,
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: const Color.fromRGBO(201, 227, 202, 1),
                ),
                child: Text(
                  'Confirm',
                  style: TextStyle(color: MyTheme.arsenic),
                ),
              ),
              onPressed: () {
                store.dispatch(galleryImageDeleteMiddleware(id: id));
                OneContext().popDialog();
              },
            ),
          ],
        );
      },
    );
  }

  // ── Top gradient header ────────────────────────────────────────────────────
  Widget buildGradientBoxContainer(BuildContext context, AppState state) {
    return Container(
      height: 200,
      width: DeviceInfo(context).width,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(32.0),
            bottomRight: Radius.circular(32.0)),
        gradient: Styles.buildLinearGradient(
          begin: Alignment.topLeft,
          end: const Alignment(0.8, 1),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 170,
          child: Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10.0),
            child: Column(
              children: [
                buildImageName(context, state),
                CommonWidget.divider,
                Const.height18,
                // Show remaining count
                Center(
                  child: Text(
                    '${state.galleryImageState!.galleryImageList!.length}/3 photos uploaded',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Add new image logic ────────────────────────────────────────────────────
  void _addNewImage() async {
    final currentCount =
        store.state.galleryImageState!.galleryImageList!.length;
    if (currentCount >= 3) {
      store.dispatch(ShowMessageAction(msg: 'Maximum 3 photos allowed.'));
      return;
    }
    if (store.state.accountState!.profileData!.currentPackageInfo!
        .packageExpiry !=
        "Expired" &&
        (store.state.accountState!.profileData!.remainingPhotoGallery != 0)) {
      return browseImageDialog();
    } else {
      store.dispatch(ShowMessageAction(msg: 'Please Update Your Package.'));
    }
  }

  browseImageDialog() async {
    return OneContext().showDialog(
      builder: (context) => StatefulBuilder(
        builder: (context, StateSetter setState) {
          return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.gallery_1_screen_add_new_image,
                  style: Styles.bold_arsenic_14,
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () => OneContext().popDialog(),
                  icon: Image.asset(
                    'assets/icon/icon_cross.png',
                    height: 16,
                    width: 16,
                  ),
                )
              ],
            ),
            content: TextButton(
              onPressed: () =>
                  store.dispatch(getGalleryImageAction(setState)),
              style: ButtonStyle(
                backgroundColor:
                MaterialStateProperty.all<Color>(MyTheme.solitude),
                shape: MaterialStateProperty.all(
                  const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              child: SizedBox(
                height: 35,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      store.state.galleryImageState!.imgName ??
                          'Choose file...',
                      style: Styles.regular_gull_grey_12,
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(12),
                          bottomRight: Radius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Browse',
                        style: Styles.regular_storm_grey_12,
                        textAlign: TextAlign.center,
                      ),
                    )
                  ],
                ),
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  store.dispatch(
                    gallery_image_save(
                        photo: store.state.galleryImageState!.image),
                  );
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      gradient: Styles.buildLinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight),
                      borderRadius:
                      const BorderRadius.all(Radius.circular(12))),
                  padding: const EdgeInsets.all(14),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)!.common_confirm,
                      style: const TextStyle(color: MyTheme.white),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Header name row ────────────────────────────────────────────────────────
  Widget buildImageName(BuildContext context, AppState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Image.asset(
                'assets/icon/icon_pop_white.png',
                height: 20,
                width: 20,
              ),
            ),
            const SizedBox(width: 10),
            if (state.accountState!.profileData?.memberPhoto == null)
              const CircleAvatar(
                  radius: 25,
                  foregroundImage:
                  AssetImage('assets/images/default_avater.png'))
            else
              CircleAvatar(
                  radius: 25,
                  foregroundImage: NetworkImage(
                      state.accountState!.profileData!.memberPhoto!)),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  store.state.authState?.userData?.name ?? "",
                  style: Styles.bold_white_14,
                ),
                Text(store.state.authState?.userData?.email ?? "",
                    style: Styles.regular_white_12)
              ],
            )
          ],
        ),
      ],
    );
  }
}