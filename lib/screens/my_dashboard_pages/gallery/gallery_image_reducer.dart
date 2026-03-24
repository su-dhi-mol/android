import 'dart:io';

import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/gallery/gallery_image_action.dart';
import 'package:active_matrimonial_flutter_app/screens/my_dashboard_pages/gallery/gallery_image_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:image_picker/image_picker.dart';

import '../../core.dart';

// NO import of gallery_image_middleware.dart here — avoids circular import

GalleryImageState? gallery_image_reducer(GalleryImageState? state, action) {
  if (action is GalleryImageStoreAction) {
    return state!.copyWith(
      isFetching: false,
      galleryImageList: action.payload!.data,
    );
  }

  if (action is GalleryImageFailureAction) {
    return state!.copyWith(
      isFetching: false,
      error: action.error,
    );
  }

  if (action is ImageLoader) {
    return state!.copyWith(
      isLoading: !(state.isLoading ?? false),
    );
  }

  if (action == Reset.myGallery) {
    return GalleryImageState.initialState();
  }

  if (action is GalleryImageDeleteSuccessAction) {
    // dispatch handled in middleware after delete
    return state!.copyWith(isFetching: true);
  }

  if (action is SetImgNameAction) {
    final newState = state!.copyWith(
      imgName: action.imageName,
      image: action.image,
    );
    setState(action.setState, newState, action);
    return newState;
  }

  return state;
}

setState(stateSetter, state, action) {
  stateSetter(() {
    state.imgName = action.imageName;
  });
}

ThunkAction<AppState> getGalleryImageAction(StateSetter stateSetter) {
  return (Store<AppState> store) async {
    try {
      final image = await store.state.galleryImageState!.picker
          .pickImage(source: ImageSource.gallery);
      if (image == null) return;
      final tmpImage = File(image.path);
      store.dispatch(
        SetImgNameAction(
          imageName: tmpImage.path.split('/').last,
          image: tmpImage,
          setState: stateSetter,
        ),
      );
    } on PlatformException catch (e) {
      print("Failed to pick Image: $e");
    }
  };
}