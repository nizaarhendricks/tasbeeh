import Toybox.Lang;

// Restores the active session at app start.
//  - Valid session: returned exactly as saved (count, target, paused state).
//  - Already finalised (the app stopped between saving the completed record
//    and clearing the active key): the stale active value is cleared.
//  - Unreadable value: moved to the quarantine key, never silently deleted.
module SessionRecoveryService {

    function recover(store as StorageManager, clock as Clock) as DhikrSession? {
        var raw = store.loadActive();
        if (raw == null) {
            return null;
        }
        var session = DhikrSessionCodec.decode(raw);
        if (session == null) {
            Log.info("Active session unreadable; quarantined");
            store.quarantineActive(raw);
            store.clearActive();
            return null;
        }
        var currentMonth = clock.monthKeyFor(clock.nowSeconds());
        var updatedMonth = clock.monthKeyFor(session.updatedSec);
        if (store.containsCompleted(session.id, currentMonth)
                || (updatedMonth != currentMonth && store.containsCompleted(session.id, updatedMonth))) {
            Log.info("Active session was already completed; cleared");
            store.clearActive();
            return null;
        }
        Log.info("Recovered session " + session.id + " at " + session.count);
        return session;
    }
}
