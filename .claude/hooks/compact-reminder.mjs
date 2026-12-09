// SessionStart hook (after compaction): prints the project's key rules back into Claude's context.
console.log(`1. The menu comes only from Supabase menu_items through getMenu() in lib/menu.ts. No hard-coded dishes or prices, no fallback menu.
2. Never read, search, edit or show .env.local. No key in code; a Supabase secret key never goes anywhere in this project.
3. Database changes go in supabase/schema.sql and seed.sql. Give the user the SQL for the SQL Editor and wait for "הרצתי"; the Supabase MCP only reads.
4. Hebrew RTL with logical classes (ms-, me-, ps-, pe-); prices as ₪32 inside dir="ltr"; one radius, one shadow, no extra decoration.
5. Run npm run check after every change and fix what it reports. Never merge a pull request yourself.`);
