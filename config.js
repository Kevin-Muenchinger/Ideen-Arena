// Ideen-Arena: Verbindung zu Supabase.
// Leer lassen = Demo-Modus (Daten nur im eigenen Browser).
// Ausfüllen mit den Werten aus Supabase → Project Settings → API.
// Der "anon public" Schlüssel darf öffentlich sein, die Sicherheit regelt die Datenbank (supabase/schema.sql).
window.IDEEN_ARENA_CONFIG = {
  supabaseUrl: '',      // z. B. 'https://abcdefgh.supabase.co'
  supabaseAnonKey: ''   // z. B. 'eyJhbGciOi...'
};
