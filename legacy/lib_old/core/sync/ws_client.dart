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
  WebSocketChannel? _failedChannel;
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
    if (_stopped) return;
    _pingTimer?.cancel();
    final WebSocketChannel channel;
    try {
      channel = WebSocketChannel.connect(Uri.parse(url));
    } on Object {
      _scheduleReconnect();
      return;
    }
    _channel = channel;
    unawaited(
      channel.ready.then<void>((_) {
        // Ulandi: keyingi uzilishda kutish yana 1 soniyadan boshlanadi.
        if (_channel == channel) _reconnectAttempt = 0;
      }, onError: (Object _) => _onClosed(channel)),
    );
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
      onDone: () => _onClosed(channel),
      onError: (_) => _onClosed(channel),
      cancelOnError: true,
    );
  }

  void _onChangedDebounced() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1500), onChanged);
  }

  void _onClosed(WebSocketChannel channel) {
    if (_stopped || _channel != channel || _failedChannel == channel) return;
    _failedChannel = channel;
    _pingTimer?.cancel();
    if (channel.closeCode == 4001) {
      // Sessiya tugagan: qayta ulanishni onExpired (yangi token bilan) qiladi.
      onExpired();
      return;
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_stopped) return;
    _reconnectTimer?.cancel();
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
