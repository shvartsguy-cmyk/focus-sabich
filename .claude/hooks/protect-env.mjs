// PreToolUse hook: blocks any tool call that reads, searches, edits or shows .env.local.
// .env.local is the user's secrets file; the user fills it in by hand.
import { readFileSync } from "node:fs";

const input = JSON.parse(readFileSync(0, "utf8"));
const tool = input.tool_input ?? {};
const command = typeof tool.command === "string" ? tool.command : "";

// Every field that can name a file: paths, search patterns and terminal commands.
const text = [tool.file_path, tool.notebook_path, tool.path, tool.pattern, tool.glob, command]
  .filter((value) => typeof value === "string")
  .join("\n")
  .replace(/\\\./g, "."); // "\.env\.local" (regex or Windows path) counts too

// .env.local itself, or a wildcard that can reach it (.env*, .env.l*). .env.example stays allowed.
const touchesSecrets = /\.env\.local|\.env[.\w]*[*?[]/i.test(text);

// A single git command that only checks the file is ignored is allowed.
const onlyGitCheck = /^\s*git\s+(check-ignore|status)\b[^;&|`$()<>]*$/i.test(command);

if (touchesSecrets && !onlyGitCheck) {
  process.stderr.write(
    "Blocked by the project hook: .env.local is the user's secrets file. " +
      "Claude may not read, search, edit or show it. The user fills it in.\n",
  );
  process.exit(2);
}
