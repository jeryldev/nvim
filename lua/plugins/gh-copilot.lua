-- Copilot is disabled. The LazyVim `ai.copilot` extra was removed from
-- lazyvim.json; this hard-disables copilot.lua too so nothing re-enables it
-- (and stops the constant fetchCompletions/node activity on every buffer).
--
-- To re-enable: re-add "lazyvim.plugins.extras.ai.copilot" via :LazyExtras
-- (or in lazyvim.json), then delete this file or set enabled = true.
return {
  { "zbirenbaum/copilot.lua", enabled = false },
}
