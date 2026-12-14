-- claudecode.nvim only sends selection_changed when the cursor moves in an
-- editor buffer, and sends nothing when Claude connects. A Claude started (or
-- restarted) while the cursor sits in its terminal therefore never learns which
-- file is open until the next cursor move. On every new connection, wait for the
-- handshake and push the active editor window's file and cursor.

local function editor_window()
  local function is_file_window(win)
    if not vim.api.nvim_win_is_valid(win) then
      return false
    end
    local buf = vim.api.nvim_win_get_buf(win)
    return vim.bo[buf].buftype == "" and vim.api.nvim_buf_get_name(buf) ~= ""
  end

  local previous = vim.fn.win_getid(vim.fn.winnr("#"))
  if is_file_window(previous) then
    return previous
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_file_window(win) then
      return win
    end
  end
end

-- Claude Code drops messages that arrive right after the handshake. The plugin
-- holds its own sends until a client has been connected for
-- connection_wait_delay ms (ms_until_a_client_is_ready in claudecode/init.lua,
-- which is local), so mirror that rule here. nil means no client is ready yet.
local function ms_until_client_ready(claudecode)
  local delay = claudecode.state.config.connection_wait_delay
  local wait
  for _, info in ipairs(require("claudecode.server.init").get_status().clients or {}) do
    if info.state == "connected" and info.handshake_complete == true and info.connected_at then
      local left = math.max(0, info.connected_at + delay - vim.loop.now())
      wait = wait and math.min(wait, left) or left
    end
  end
  return wait
end

local function announce_open_file(selection)
  local current = selection.get_latest_selection()
  if not current then
    local win = editor_window()
    if not win then
      return
    end
    current = vim.api.nvim_win_call(win, selection.get_cursor_position)
    selection.state.latest_selection = current
  end
  selection.send_selection_update(current)
end

return {
  {
    "coder/claudecode.nvim",
    opts = {
      terminal = {
        split_width_percentage = 0.4,
      },
    },
    config = function(_, opts)
      local claudecode = require("claudecode")
      local selection = require("claudecode.selection")
      claudecode.setup(opts)

      -- The server calls process_mention_queue(true) on every new connection
      -- and looks it up on the module at that moment, so wrapping it is the
      -- only connect hook the plugin offers.
      local process_mention_queue = claudecode.process_mention_queue
      local waiting = false
      claudecode.process_mention_queue = function(from_new_connection, ...)
        if from_new_connection and not waiting then
          waiting = true
          local attempts = 50
          local function when_ready()
            local wait = ms_until_client_ready(claudecode)
            if wait == 0 then
              waiting = false
              announce_open_file(selection)
            elseif wait then
              vim.defer_fn(when_ready, wait)
            elseif attempts > 0 then
              attempts = attempts - 1
              vim.defer_fn(when_ready, 100)
            else
              waiting = false
            end
          end
          vim.schedule(when_ready)
        end
        return process_mention_queue(from_new_connection, ...)
      end
    end,
  },
}
