import Toybox.Lang;

module Constants {
    // Keep in step with the version attribute in manifest.xml.
    const APP_VERSION = "0.5.0";

    // Persistent storage schema. Bump only with a migration (see DATA_MODEL.md).
    const SCHEMA_VERSION = 1;

    // Counting limits. The big counter shows at most six digits.
    const MAX_COUNT = 999999;
    const MAX_TARGET = 99999;
    const TARGET_DIGITS = 5;

    // Completed session records per storage key (keeps each value well under 8 KB).
    const CHUNK_SIZE = 16;
    const MAX_CHUNKS_PER_MONTH = 64;

    // Session kinds (stored as numbers).
    const SESSION_QUICK = 1;
    const SESSION_SALAH = 2;

    // Session status.
    const STATUS_RUNNING = 0;
    const STATUS_PAUSED = 1;

    // Why a session record was closed.
    const END_ENDED = 1;
    const END_RESET = 2;
    const END_TARGET_CHANGED = 3;
    const END_COMPLETED = 4;

    // Salah Tasbeeh: three phrases of 33 (SubhanAllah, Alhamdulillah, Allahu Akbar).
    const SALAH_STAGES = 3;
    const SALAH_STAGE_SIZE = 33;
    const SALAH_TOTAL = 99;
    const SALAH_DHIKR_ID = "salah";

    // Custom Dhikr entered in phone settings (D6).
    const CUSTOM_DHIKR_SLOTS = 3;
    const CUSTOM_NAME_MAX = 24;
    const CUSTOM_DEFAULT_TARGET = 100;

    // Quick Count target choices; 0 means no target.
    function targetPresets() as Array<Number> {
        return [0, 33, 100, 300, 500, 1000] as Array<Number>;
    }
}
