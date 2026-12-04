import 'package:socket_io_client/socket_io_client.dart' as io;
import 'api.dart';
import 'config.dart';

class SocketService {
  static io.Socket? _s;

  static io.Socket get socket {
    _s ??= io.io(
      baseUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': Session.token})
          .enableReconnection()
          .build(),
    );
    return _s!;
  }

  static void disconnect() {
    _s?.dispose();
    _s = null;
  }
}
