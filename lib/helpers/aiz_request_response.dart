import 'dart:convert';

import 'package:active_matrimonial_flutter_app/helpers/get_context.dart';
import 'package:active_matrimonial_flutter_app/screens/auth/verify/verify.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../screens/others/block_screen.dart';

class AizRequestResponse {
  static http.Response check(http.Response response) {
    // print('=== API RESPONSE ===');
    print('=== API RESPONSE === URL: ${response.request?.url}');
    print('=== API RESPONSE === REQUEST: ${response.request}');
    print('=== API RESPONSE === Status Code: ${response.statusCode}');
    print('=== API RESPONSE === Headers: ${response.headers}');
    print('=== API RESPONSE === Body: ${response.body}');
    print('=== API RESPONSE === ==================');

    var res = jsonDecode(response.body);

    if (res.runtimeType != List &&
        res['status'] == "blocked" &&
        !SystemHelper.isBlockScreenShown) {
      if (SystemHelper.context != null) {
        Navigator.push(SystemHelper.context!,
            MaterialPageRoute(builder: (context) => BlockScreen()));
      }
    }
    if (res.runtimeType != List &&
        res['status'] == "un_verified" &&
        !SystemHelper.isVerifyScreenShown) {
      if (SystemHelper.context != null) {
        Navigator.push(SystemHelper.context!,
            MaterialPageRoute(builder: (context) => Verify()));
      }
    }
    return response;
  }
}
