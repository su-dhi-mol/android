import 'package:active_matrimonial_flutter_app/const/my_theme.dart';
import 'package:active_matrimonial_flutter_app/redux/app/app_state.dart';
import 'package:active_matrimonial_flutter_app/redux/libs/helpers/show_message_state.dart';
import 'package:active_matrimonial_flutter_app/repository/gallery_repository.dart';
import 'package:active_matrimonial_flutter_app/screens/account/account_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/gallery/gallery_image_action.dart';
import 'package:redux/redux.dart';
import 'package:redux_thunk/redux_thunk.dart';

ThunkAction<AppState> galleryImageMiddleware() {
  return (Store<AppState> store) async {
    try {
      var data = await GalleryRepository().fetchGalleryImage();
      store.dispatch(GalleryImageStoreAction(payload: data));
    } catch (e) {
      store.dispatch(GalleryImageFailureAction(error: e.toString()));
      return;
    }
  };
}

ThunkAction<AppState> galleryImageDeleteMiddleware({id}) {
  return (Store<AppState> store) async {
    try {
      var data = await GalleryRepository().deleteGalleryImage(id: id);
      data.result!
          ? store.dispatch(
          ShowMessageAction(msg: data.message, color: MyTheme.success))
          : store.dispatch(
          ShowMessageAction(msg: data.message, color: MyTheme.failure));
      store.dispatch(GalleryImageDeleteSuccessAction());
      store.dispatch(galleryImageMiddleware());
    } catch (e) {
      store.dispatch(ShowMessageAction(
          msg: "Something went wrong.", color: MyTheme.failure));
      store.dispatch(GalleryImageDeleteFailedAction());
      return;
    }
  };
}

ThunkAction<AppState> gallery_image_save({dynamic photo}) {
  return (Store<AppState> store) async {
    store.dispatch(ImageLoader());

    try {
      await GalleryRepository().saveGalleryImage(photo: photo);

      // Always refresh gallery regardless of package status
      store.dispatch(galleryImageMiddleware());
      store.dispatch(accountMiddleware());
      store.dispatch(ShowMessageAction(
          msg: "Photo uploaded successfully.", color: MyTheme.success));
    } catch (e) {
      store.dispatch(ShowMessageAction(
          msg: "Failed to upload photo.", color: MyTheme.failure));
    }

    store.dispatch(ImageLoader());
  };
}