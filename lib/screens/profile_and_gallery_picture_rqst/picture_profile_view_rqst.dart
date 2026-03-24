import 'package:flutter/material.dart';
import 'package:active_matrimonial_flutter_app/components/common_app_bar.dart';
import 'package:active_matrimonial_flutter_app/const/my_theme.dart';
import 'package:active_matrimonial_flutter_app/screens/core.dart';
import 'package:active_matrimonial_flutter_app/screens/profile_and_gallery_picture_rqst/profile_picture_view_rqst.dart';
import 'package:active_matrimonial_flutter_app/l10n/app_localizations.dart';
import '../../helpers/device_info.dart';

class PictureProfileViewRqst extends StatefulWidget {
  const PictureProfileViewRqst({Key? key}) : super(key: key);

  @override
  State<PictureProfileViewRqst> createState() => _PictureProfileViewRqstState();
}

class _PictureProfileViewRqstState extends State<PictureProfileViewRqst> {
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (!store.state.userVerifyState!.isApprove!) {
      OneContext().pop();
      store.dispatch(
        ShowMessageAction(
          msg: "Please verify your account",
          color: MyTheme.failure,
        ),
      );
    }
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        text: "Profile Picture View Requests",
      ).build(context),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: SingleChildScrollView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: body(context),
        ),
      ),
    );
  }

  Widget body(BuildContext maincontext) {
    final List<Map<String, dynamic>> dummyData = [];
    return SizedBox(
      height: DeviceInfo(context).height,
      child: dummyData.isEmpty
          ? const Center(child: Text('No Request Found'))
          : ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        controller: scrollController,
        itemCount: dummyData.length,
        separatorBuilder: (BuildContext context, int index) =>
        Const.height15,
        itemBuilder: (BuildContext context, int index) {
          return ProfilePictureViewCard(
            index: index,
            id: dummyData[index]['id'],
            name: dummyData[index]['name'],
            image: dummyData[index]['photo'],
            status: dummyData[index]['status'],
            age: dummyData[index]['age'],
          );
        },
      ),
    );
  }
}