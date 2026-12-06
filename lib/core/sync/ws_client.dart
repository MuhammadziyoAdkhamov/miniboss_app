import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

class WsClient {
  WsClient({
    required this.url,
    required this.onChanged,
    required this.onExpired,
  });
  final String url;
  final void Function() onChanged;
  final void Function() onExpired;

  WebSocketChannel? _channel;
  Timer? _pingTimer;
  Timer? _debounce;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _stopped = false;

  void start() {
    _stopped = false;
    _connect();
  }

  void _connect() {
    final channel = WebSocketChannel.connect(Uri.parse(url));
    _channel = channel;
    _pingTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => channel.sink.add('ping'),
    );
    channel.stream.listen(
      (msg) {
        if (msg == 'pong') return;
        try {
          final data = jsonDecode(msg as String);
          if (data is Map && data['tur'] == 'ozgarish') _onChangedDebounced();
        } catch (_) {}
      },
      onDone: () => _onClosed(channel.closeCode),
      onError: (_) => _onClosed(channel.closeCode),
      cancelOnError: true,
    );
  }

  void _onChangedDebounced() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), onChanged);
  }

  void _onClosed(int? closeCode) {
    _pingTimer?.cancel();
    if (_stopped) return;
    if (closeCode == 4001) {
      onExpired();
    }
    final delay = Duration(
      seconds: [1, 2, 4, 8, 16, 30][_reconnectAttempt.clamp(0, 5)],
    );
    _reconnectAttempt++;
    _reconnectTimer = Timer(delay, _connect);
  }

  void stop() {
    _stopped = true;
    _pingTimer?.cancel();
    _debounce?.cancel();
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
    _reconnectAttempt = 0;
  }
}
