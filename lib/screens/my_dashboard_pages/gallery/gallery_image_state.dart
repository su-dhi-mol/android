import 'dart:io';

import 'package:image_picker/image_picker.dart';

class GalleryImageState {
  bool? isLoading;
  bool? isFetching;
  String? error;
  List? galleryImageList = [];

  String? imgName;
  final ImagePicker picker = ImagePicker();
  File? image;

  GalleryImageState({
    this.isFetching,
    this.error,
    this.galleryImageList,
    this.isLoading,
    this.imgName,
    this.image,
  });

  GalleryImageState.initialState()
      : isFetching = true,
        galleryImageList = [],
        error = '',
        imgName = null,
        image = null,
        isLoading = false;

  GalleryImageState copyWith({
    bool? isLoading,
    bool? isFetching,
    String? error,
    List? galleryImageList,
    String? imgName,
    File? image,
  }) {
    return GalleryImageState(
      isLoading: isLoading ?? this.isLoading,
      isFetching: isFetching ?? this.isFetching,
      error: error ?? this.error,
      galleryImageList: galleryImageList ?? this.galleryImageList,
      imgName: imgName ?? this.imgName,
      image: image ?? this.image,
    );
  }
}