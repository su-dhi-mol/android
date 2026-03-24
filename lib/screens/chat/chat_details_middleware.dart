import 'package:active_matrimonial_flutter_app/redux/app/app_state.dart';
import 'package:active_matrimonial_flutter_app/repository/chat_repository.dart';
import 'package:active_matrimonial_flutter_app/screens/chat/chat_details_action.dart';
import 'package:redux/redux.dart';
import 'package:redux_thunk/redux_thunk.dart';

ThunkAction<AppState> chatDetailsMiddleware({chatId}) {
  return (Store<AppState> store) async {
    try {
      print('CHAT_DETAIL: fetching chatId=$chatId');
      var data = await ChatRepository().fetchChatDetails(chatId: chatId);
      print('CHAT_DETAIL: result=${data.result} messages=${data.data?.messages?.length}');
      store.dispatch(ChatDetailsStoreAction(payload: data));
    } catch (e) {
      print('CHAT_DETAIL: error=$e');
      store.dispatch(ChatDetailsFailureAction(error: e.toString()));
      return;
    }
  };
}
