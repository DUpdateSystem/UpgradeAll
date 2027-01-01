import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// A read-only subscription to a running local core. Never starts a core or a peer.
class PeerReviewWatch {
  PeerReviewWatch(this.directory);
  final String directory;
  late final _events = StreamController<Map<String, Object?>>.broadcast(
    onListen: _connect,
    onCancel: _stop,
  );
  Stream<Map<String, Object?>> get events => _events.stream;

  Socket? _socket;
  Timer? _retry;
  int _delay = 1;
  int _generation = 0;

  void _stop() {
    _generation++;
    _retry?.cancel();
    _socket?.destroy();
    _socket = null;
    _delay = 1;
  }

  Future<void> _connect() async {
    final generation = _generation;
    Socket? socket;
    var live = false;
    try {
      socket = await Socket.connect(
        InternetAddress(
          '$directory/upgradeall.sock',
          type: InternetAddressType.unix,
        ),
        0,
        timeout: const Duration(seconds: 2),
      );
      if (generation != _generation) return;
      _socket = socket;
      socket.writeln(
        jsonEncode({
          'jsonrpc': '2.0',
          'method': 'core.bridge',
          'params': {'method': 'watchPeerReviews', 'args': {}},
        }),
      );
      await socket.flush();
      // Only LF commits a frame. EOF may truncate an obsolete review.
      final frame = <int>[];
      await for (final bytes in socket) {
        if (generation != _generation) return;
        for (final byte in bytes) {
          if (byte != 10) {
            if (frame.length >= 4096) {
              throw const FormatException('Oversized review');
            }
            frame.add(byte);
            continue;
          }
          final event = jsonDecode(utf8.decode(frame)) as Map<String, Object?>;
          frame.clear();
          if (event['jsonrpc'] != '2.0' ||
              event['method'] != 'peer.review' ||
              event.containsKey('id')) {
            // Older cores reply to an unsupported bridge operation. Probe slowly until replaced.
            _delay = 30;
            return;
          }
          final params = event['params'] as Map<String, Object?>;
          live = true;
          _delay = 1;
          _events.add(params);
        }
      }
    } catch (_) {
      // A stopped core or malformed event cannot leave a prompt open.
    } finally {
      socket?.destroy();
      if (generation == _generation && _events.hasListener) {
        _socket = null;
        if (live) _events.add(const {});
        _retry = Timer(Duration(seconds: _delay), _connect);
        _delay = (_delay * 2).clamp(1, 30);
      }
    }
  }
}
