import 'package:active_matrimonial_flutter_app/app_config.dart';
import 'package:active_matrimonial_flutter_app/helpers/aiz_api_request.dart';
import 'package:active_matrimonial_flutter_app/models_response/home_response.dart';
import 'package:active_matrimonial_flutter_app/models_response/matched_profile_response.dart';
import '../helpers/main_helpers.dart';

class HomeRepository {

  static void clearCache() {}

  Future<HomeResponse> fetchHome({int page = 1}) async {
    final url = Uri.parse(
        "${AppConfig.BASE_URL}/member/matched-profile?page=$page");

    final response = await AizApi.get(url, headers: {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "Authorization": "Bearer $getToken",
    });

    print('HOME_REPO: matched-profile page=$page status=${response.statusCode}');

    // Parse as matched profile response then convert to HomeResponse
    final matched = matchedProfileResponseFromJson(response.body);

    print('HOME_REPO: total=${matched.data?.length}');

    // Wrap in HomeResponse so existing Redux/UI code works unchanged
    final homeResponse = HomeResponse(data: matched.data);
    return homeResponse;
  }
}
