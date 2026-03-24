import 'package:active_matrimonial_flutter_app/redux/app/app_state.dart';
import 'package:active_matrimonial_flutter_app/repository/chat_repository.dart';
import 'package:active_matrimonial_flutter_app/screens/chat/chat_details_middleware.dart';
import 'package:active_matrimonial_flutter_app/screens/chat/chat_middleware.dart';
import 'package:flutter/material.dart';
import 'package:redux/redux.dart';
import 'package:redux_thunk/redux_thunk.dart';

ThunkAction<AppState> chatReplyMiddleware(
    {int? id, String? text, dynamic attachment}) {
  return (Store<AppState> store) async {
    try {
      print('CHAT_REPLY: sending id=$id text=$text');
      var data = await ChatRepository()
          .postChatReply(id: id, attachment: attachment, text: text);
      print('CHAT_REPLY: result=${data.result} message=${data.message}');
      if (data.result == true) {
        store.dispatch(chatDetailsMiddleware(chatId: id));
        store.dispatch(chatMiddleware());
      }
    } catch (e) {
      print('CHAT_REPLY: error=$e');
      return;
    }
  };
}
