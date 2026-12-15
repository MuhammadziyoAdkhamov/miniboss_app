import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Oxirgi so'rov natijasiga qarab internet holati.
/// `false` bo'lsa ekran tepasida "Internet yo'q" chizig'i chiqadi.
class NetworkStatus extends Notifier<bool> {
  @override
  bool build() => true;

  void markOnline() {
    if (!state) state = true;
  }

  void markOffline() {
    if (state) state = false;
  }
}

final networkStatusProvider = NotifierProvider<NetworkStatus, bool>(
  NetworkStatus.new,
);
