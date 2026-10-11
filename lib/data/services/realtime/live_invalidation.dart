// ─── Live Invalidation ────────────────────────────────────────────
// The app's end of the realtime contract (docs/16-mobile-app.md, Realtime):
// Socket.IO, one namespace per channel, and an "invalidate" event that says
// *what* changed, never the data:
//   { "entity": ["site", "titles"], "id": "ttl_001" }
// This class only listens and reports entities. LiveUpdatesRepositoryRemote
// exposes them, and the live updates view model decides what to refresh.
import 'package:socket_io_client/socket_io_client.dart' as io;

/// The key roots each namespace may touch. A public event can never reach a
/// member's own data.
const liveRoots = {
  'public': ['site'],
  'member': ['site', 'member'],
};

/// The entity from an "invalidate" payload, or null when it is malformed or
/// outside [roots]. `id` is for the server's logs only and is ignored.
List<String>? parseInvalidate(Object? data, List<String> roots) {
  if (data is! Map) return null;
  final entity = data['entity'];
  if (entity is! List || entity.isEmpty || entity.any((p) => p is! String)) return null;
  final parts = entity.cast<String>();
  return roots.contains(parts.first) ? List.unmodifiable(parts) : null;
}

class LiveInvalidation {
  LiveInvalidation({required this.origin, required this.token, required this.onEntity, required this.onReconnect});

  /// The API origin, e.g. https://api.theartistry360.com.
  final String origin;

  /// The member's current access token, read on every (re)connect.
  final String? Function() token;

  final void Function(List<String> entity) onEntity;

  /// A dropped connection came back: events may have been missed while it was
  /// down, so everything under [roots] is stale.
  final void Function(List<String> roots) onReconnect;

  io.Socket? _public;
  io.Socket? _member;

  void start({required bool signedIn}) {
    _public = _open('public')..connect();
    setSignedIn(signedIn);
  }

  /// Opens the member channel while someone is signed in; closes it otherwise.
  void setSignedIn(bool signedIn) {
    if (signedIn) {
      final member = _member ??= _open('member');
      if (!member.connected) member.connect();
    } else {
      _member?.disconnect();
    }
  }

  io.Socket _open(String channel) {
    final roots = liveRoots[channel]!;
    final socket = io.io(
      '$origin/$channel',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setReconnectionDelayMax(30000)
          .setAuthFn((send) => send(channel == 'public' ? {} : {'token': token() ?? ''}))
          .build(),
    );
    var connectedBefore = false;
    socket.onConnect((_) {
      if (connectedBefore) onReconnect(roots);
      connectedBefore = true;
    });
    socket.on('invalidate', (data) {
      final entity = parseInvalidate(data, roots);
      if (entity != null) onEntity(entity);
    });
    return socket;
  }

  void dispose() {
    _public?.dispose();
    _member?.dispose();
    _public = _member = null;
  }
}
