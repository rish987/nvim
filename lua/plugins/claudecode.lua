-- coder/claudecode.nvim — connects this Neovim to an external `claude` CLI running
-- in a separate tmux pane (same project dir). The plugin runs a WebSocket server
-- and writes ~/.claude/ide/<port>.lock; in the claude pane you then run `/ide` to
-- attach. Once connected, Claude can open files at a given line HERE, show its
-- edits as diffs in nvim, and read your current selection.
--
-- We auto-start the server on load (VeryLazy) so the lock file is always present
-- for `/ide`. claude runs in its own pane, so we use the native terminal provider
-- (no snacks UI) — snacks is only pulled in to satisfy the dependency.
return {
  "coder/claudecode.nvim",
  dependencies = { "folke/snacks.nvim" },
  event = "VeryLazy",
  opts = {
    terminal = { provider = "native" }, -- claude lives in a separate tmux pane, not inside nvim
  },
  config = function(_, opts)
    require("claudecode").setup(opts)
    -- NOTE: do NOT auto-start the WS server here. In the tmux project windows,
    -- sess.sh's ide-start.sh starts it deterministically (one controlled start per
    -- nvim). Auto-starting here too meant two concurrent start() calls racing on
    -- the port, which logged "Failed to start Claude Code server" errors (the
    -- server still came up via a retry, but noisily). For ad-hoc nvim use, start
    -- the bridge yourself with :ClaudeCode (or <leader>ac).
  end,
  keys = {
    { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Claude: toggle" },
    { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Claude: focus" },
    { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude: send selection" },
    { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: accept diff" },
    { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: deny diff" },
    { "<leader>ai", "<cmd>ClaudeCodeStatus<cr>", desc = "Claude: IDE status" },
  },
}
