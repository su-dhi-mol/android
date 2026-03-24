import 'package:active_matrimonial_flutter_app/components/btn_padding_zero.dart';
import 'package:active_matrimonial_flutter_app/components/my_images.dart';
import 'package:active_matrimonial_flutter_app/components/my_text_button.dart';
import 'package:active_matrimonial_flutter_app/const/my_theme.dart';
import 'package:active_matrimonial_flutter_app/const/style.dart';
import 'package:active_matrimonial_flutter_app/helpers/device_info.dart';
import 'package:active_matrimonial_flutter_app/helpers/grid_items.dart';
import 'package:active_matrimonial_flutter_app/helpers/lang_text.dart';
import 'package:active_matrimonial_flutter_app/helpers/navigator_push.dart';
import 'package:active_matrimonial_flutter_app/redux/libs/auth/auth_middleware.dart';
import 'package:active_matrimonial_flutter_app/redux/libs/auth/deactivate_middleware.dart';
import 'package:active_matrimonial_flutter_app/redux/libs/feature/feature_check_middleware.dart';
import 'package:active_matrimonial_flutter_app/redux/libs/matched_profile/matched_profile_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/account/account_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/auth/verify/verify_page.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:active_matrimonial_flutter_app/screens/happy_story/my_happy_stories/get_happy_story_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/manage_profiles/manage_profile.dart' show MyProfile;
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/gallery/gallery_image_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/gallery/gallery_image_reducer.dart';
import 'package:active_matrimonial_flutter_app/screens/package/package_details.dart';
import 'package:active_matrimonial_flutter_app/screens/package/package_history.dart';
import 'package:active_matrimonial_flutter_app/screens/package/premium_plans.dart';
import 'package:active_matrimonial_flutter_app/screens/user_pages/user_public_profile.dart';
import 'package:active_matrimonial_flutter_app/screens/full_screen_image_viewer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';

import '../../components/common_privacy_and_terms_page.dart';
import '../../components/matched_profile_widget.dart';
import '../../components/remaining_box.dart';
import '../../helpers/shared_pref.dart';
import '../../redux/libs/auth/acccount_delete_middleware.dart';
import '../../redux/libs/auth/signout_middleware.dart';
import '../../redux/libs/drop_down/profile_dropdown_middleware.dart';
import '../../redux/libs/staticPage/static_page.dart';
import '../auth/change_password/change_password.dart';
import '../auth/verify/verify_action.dart';
import '../contact_us/contact_us.dart';

class Account extends StatefulWidget {
  const Account({Key? key}) : super(key: key);

  @override
  State<Account> createState() => _AccountState();
}

class _AccountState extends State<Account> {
  bool? isSupport = store.state.addonState?.data?.supportTickets ?? false;
  bool? isReferral = store.state.addonState?.data?.referralSystem ?? false;

  List<MyMenuItem> myMenuItems = [
    MyMenuItem('FAQ'),
    MyMenuItem('Logout'),
    MyMenuItem('Contact Us'),
    MyMenuItem('Delete account'),
    MyMenuItem('Change Password'),
  ];

  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, AppState>(
      converter: (store) => store.state,
      onInit: (store) => [
        store.dispatch(accountMiddleware()),
        store.dispatch(getUserIsApproveAction()),
        store.dispatch(happyStoryCheckMiddleware()),
        store.dispatch(fetchStaticPageAction()),
        store.dispatch(matchedProfileFetchAction()),
        store.dispatch(profiledropdownMiddleware()),
        store.dispatch(Reset.myGallery),
        store.dispatch(galleryImageMiddleware()),
      ],
      builder: (_, state) {
        return Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                buildGradientBoxContainer(context, state),
                // ── Grid icons REMOVED from here ──
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: buildPackageDetails(context, state),
                ),
                MatchedProfileWidget(
                  matched_profile_controller:
                  state.accountState!.matched_profile_controller,
                  state: state,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildGradientBoxContainer(BuildContext context, AppState state) {
    return Container(
      width: DeviceInfo(context).width,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        gradient: LinearGradient(
          colors: [
            MyTheme.gradient_color_1,
            MyTheme.gradient_color_2,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(25),
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierColor: Colors.black,
                        builder: (_) {
                          return GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Scaffold(
                              backgroundColor: Colors.black,
                              body: Stack(
                                children: [
                                  Center(
                                    child: InteractiveViewer(
                                      child: MyImages.normalImage(
                                        state.accountState?.profileData
                                            ?.memberPhoto!,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 40,
                                    right: 20,
                                    child: IconButton(
                                      icon: const Icon(Icons.close,
                                          color: Colors.white, size: 30),
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: SizedBox(
                        width: 50,
                        height: 50,
                        child: MyImages.normalImage(
                          state.accountState?.profileData?.memberPhoto!,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.state.authState?.userData?.name ?? "",
                          style: Styles.bold_white_14,
                        ),
                        Text(
                          store.state.authState?.userData?.email ?? "",
                          style: Styles.regular_white_12,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      switch (value) {
                        case 'faq':
                          store.dispatch(fetchStaticPageAction());
                          break;
                        case 'logout':
                          store.dispatch(signOutMiddleware(context));
                          break;
                        case 'contact':
                          NavigatorPush.push(context, ContactUs());
                          break;
                        case 'delete':
                          store.dispatch(accountDeletionMiddleware());
                          break;
                        case 'password':
                          NavigatorPush.push(context, ChangePassword());
                          break;
                        case 'deactivate':
                          store.dispatch(deactivateMiddleware());
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'faq', child: Text('FAQ')),
                      const PopupMenuItem(value: 'logout', child: Text('Logout')),
                      const PopupMenuItem(value: 'contact', child: Text('Contact Us')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete account')),
                      const PopupMenuItem(value: 'password', child: Text('Change Password')),
                      const PopupMenuItem(value: 'deactivate', child: Text('Deactivate account')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: Colors.white38, thickness: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildHeaderButton(
                    context,
                    'Public Profile',
                        () => NavigatorPush.push(
                      context,
                      UserPublicProfile(
                        userId: store.state.authState!.userData!.id,
                      ),
                    ),
                  ),
                  _buildHeaderButton(
                    context,
                    'Manage Profile',
                        () => NavigatorPush.push(context, MyProfile()),
                  ),
                  _buildHeaderButton(
                    context,
                    'Gallery',
                        () => _openGallerySheet(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: Colors.white38, thickness: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildRemainingBox(
                    'Remaining\nInterest',
                    state.accountState!.profileData?.remainingInterest?.toString() ?? '0',
                  ),
                  _buildRemainingBox(
                    'Remaining\nContact View',
                    state.accountState!.profileData?.remainingContactView?.toString() ?? '0',
                  ),
                  _buildRemainingBox(
                    'Remaining\nGallery Image',
                    state.accountState!.profileData?.remainingPhotoGallery?.toString() ?? '0',
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderButton(BuildContext context, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white60),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildRemainingBox(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _openGallerySheet(BuildContext context) {
    if (!store.state.userVerifyState!.isApprove!) {
      store.dispatch(
        ShowMessageAction(
          msg: "Please verify your account",
          color: MyTheme.failure,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _GallerySheet(
        parentContext: context,
        onRefresh: () {
          Navigator.pop(sheetContext);
          Future.delayed(const Duration(milliseconds: 300), () {
            _openGallerySheet(context);
          });
        },
      ),
    );
  }

  Widget buildPackageDetails(BuildContext context, AppState state) {
    final packageName =
        state.accountState?.profileData?.currentPackageInfo?.packageName ?? '';
    final packageExpiry =
        state.accountState?.profileData?.currentPackageInfo?.packageExpiry ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: 'Package ',
                        style: const TextStyle(color: Colors.black87, fontSize: 13),
                        children: [
                          TextSpan(
                            text: packageName.toUpperCase(),
                            style: TextStyle(
                              color: MyTheme.app_accent_color,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (packageExpiry.isNotEmpty)
                      Text(
                        'Expire on: $packageExpiry',
                        style: const TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                  ],
                ),
                MyTextButton(
                  onPressed: () {
                    NavigatorPush.push(context, PremiumPlans());
                  },
                  text: Text(
                    AppLocalizations.of(context)!.profile_screen_upgrade,
                    style: Styles.bold_white_10,
                  ),
                  color: MyTheme.app_accent_color,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(thickness: 1),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => NavigatorPush.push(context, PackageDetails()),
                  child: Text(
                    'Package Details',
                    style: TextStyle(
                      color: MyTheme.app_accent_color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => NavigatorPush.push(context, PackageHistory()),
                  child: Text(
                    'Package Purchase History',
                    style: TextStyle(
                      color: MyTheme.app_accent_color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// GALLERY SHEET
// =====================================================================

class _GallerySheet extends StatefulWidget {
  final BuildContext parentContext;
  final VoidCallback onRefresh;

  const _GallerySheet({
    required this.parentContext,
    required this.onRefresh,
  });

  @override
  State<_GallerySheet> createState() => _GallerySheetState();
}

class _GallerySheetState extends State<_GallerySheet> {
  @override
  Widget build(BuildContext context) {
    return StoreConnector<AppState, AppState>(
      converter: (s) => s.state,
      builder: (_, state) {
        final images = state.galleryImageState?.galleryImageList ?? [];
        final isLoading = state.galleryImageState?.isLoading ?? false;

        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 30,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(widget.parentContext)!
                        .gallery_1_screen_featured_photos,
                    style: Styles.bold_arsenic_14,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${images.length}/3 photos uploaded',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
              const SizedBox(height: 16),
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else
                Row(
                  children: List.generate(3, (index) {
                    final hasImage = index < images.length;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: index < 2 ? 12.0 : 0),
                        child: hasImage
                            ? _buildUploadedSlot(state, images[index])
                            : _buildEmptySlot(),
                      ),
                    );
                  }),
                ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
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
                builder: (_) => FullScreenImage(imageUrl: image.imagePath),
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
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: () => _showDeleteDialog(image.imageId),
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
              child: Icon(Icons.add, size: 40, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }

  void _addNewImage() {
    final currentCount = store.state.galleryImageState!.galleryImageList!.length;
    if (currentCount >= 3) {
      store.dispatch(ShowMessageAction(msg: 'Maximum 3 photos allowed.'));
      return;
    }
    _showBrowseDialog();
  }

  void _showBrowseDialog() {
    OneContext().showDialog(
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(widget.parentContext)!
                      .gallery_1_screen_add_new_image,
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
                ),
              ],
            ),
            content: TextButton(
              onPressed: () => store.dispatch(getGalleryImageAction(setDialogState)),
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(MyTheme.solitude),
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
                      store.state.galleryImageState!.imgName ?? 'Choose file...',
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
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  final photo = store.state.galleryImageState!.image;
                  OneContext().popDialog();
                  store.dispatch(gallery_image_save(photo: photo));
                  await Future.delayed(const Duration(seconds: 2));
                  widget.onRefresh();
                },
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: Styles.buildLinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(12)),
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(widget.parentContext)!.common_confirm,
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

  void _showDeleteDialog(dynamic id) {
    OneContext().showDialog(
      builder: (ctx) => AlertDialog(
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
              textStyle: Theme.of(ctx).textTheme.labelLarge,
            ),
            onPressed: () => OneContext().popDialog(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: const Color.fromRGBO(255, 221, 218, 1),
              ),
              child: Text('Cancel', style: TextStyle(color: MyTheme.arsenic)),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              textStyle: Theme.of(ctx).textTheme.labelLarge,
            ),
            onPressed: () async {
              store.dispatch(galleryImageDeleteMiddleware(id: id));
              OneContext().popDialog();
              await Future.delayed(const Duration(seconds: 2));
              widget.onRefresh();
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: const Color.fromRGBO(201, 227, 202, 1),
              ),
              child: Text('Confirm', style: TextStyle(color: MyTheme.arsenic)),
            ),
          ),
        ],
      ),
    );
  }
}

class MyMenuItem {
  final String title;
  MyMenuItem(this.title);
}