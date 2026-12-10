// G&S Joinery Timesheets — connection settings.
// Paste your two Supabase values below (Supabase → Project Settings → API).
// Leave them blank to run in demo mode (data stays on each phone).
window.GS_CONFIG = {
  SUPABASE_URL: "",   // e.g. "https://abcdefghijkl.supabase.co"
  SUPABASE_KEY: "",   // the "anon public" key (or "publishable" key) — safe to put here

  // The two logins you create in Supabase → Authentication → Users.
  // These don't need to be real inboxes. Must match setup.sql.
  STAFF_EMAIL: "staff@gsjoinery.app",
  BOSS_EMAIL: "boss@gsjoinery.app"
};
