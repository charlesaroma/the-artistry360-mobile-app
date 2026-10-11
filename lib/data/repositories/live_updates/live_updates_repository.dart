// ─── Live Updates Repository ──────────────────────────────────────
/// What changed elsewhere (a Studio edit, the member's library on another
/// device), as the server names it: `["site", "titles"]`, `["member"]`…
/// Never the data itself; the caller refetches what it shows.
abstract interface class LiveUpdatesRepository {
  /// One entity per change. After a dropped connection comes back, each of
  /// the channel's roots arrives on its own (`["site"]`), since events may
  /// have been missed.
  Stream<List<String>> get changes;

  /// The member channel is open only while someone is signed in.
  void setSignedIn(bool signedIn);

  void dispose();
}
