-- Rex config migrated from tmux (~/.tmux.conf) and Herdr (~/.config/herdr/config.toml).
-- Prefix ctrl+space starts every sequence below.

-- tmux (wins over Herdr on ctrl+space>r, >h, >v)
rex.bind("ctrl+space>r", "client.config.reload")                                -- ~/.tmux.conf:5
rex.bind("ctrl+space>ctrl+space", "pane.send_key", { key = "ctrl+space" })      -- ~/.tmux.conf:15
rex.bind("ctrl+space>h", "pane.split", { direction = "right" })                 -- ~/.tmux.conf:39
rex.bind("ctrl+space>v", "pane.split", { direction = "down" })                  -- ~/.tmux.conf:40

-- Herdr
rex.bind("ctrl+space>left", "pane.focus", { direction = "left" })               -- config.toml:19
rex.bind("ctrl+space>down", "pane.focus", { direction = "down" })               -- config.toml:20
rex.bind("ctrl+space>up", "pane.focus", { direction = "up" })                   -- config.toml:21
rex.bind("ctrl+space>right", "pane.focus", { direction = "right" })             -- config.toml:22
rex.bind("ctrl+space>shift+r", "client.mode.enter", { name = "resize" })        -- config.toml:26
rex.bind("ctrl+space>,", "client.tab.rename")                                   -- config.toml:30
rex.bind("ctrl+space>o", "pane.focus_next")                                     -- config.toml:31
rex.bind("ctrl+space>b", "client.sidebar.toggle")                               -- config.toml:35

-- Herdr resize mode (config.toml:26)
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })
