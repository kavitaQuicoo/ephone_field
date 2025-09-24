import 'package:core/core.dart';
import 'package:quicoo_driver_app/state/get_data_event.dart';

class ExmpleState extends StateContainer {
  ExmpleState(EventBus super.eventBus) {
    registerListener<GetDataEvent>((event) async {
      print(event.k);
    });
  }
}
