rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>x", function(ctx)
	rex.call("block.close", { session_id = ctx.session_id, block_id = ctx.block_id, undoable = true })
	return true
end)
rex.bind("ctrl+a>shift+x", "client.tab.close")
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+shift+l", "client.tab.next")
rex.bind("ctrl+shift+h", "client.tab.previous")
rex.bind("ctrl+a>,", "client.tab.rename")
rex.bind("ctrl+a>g", "pane.go_to")
for i = 1, 9 do
	rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
end
rex.bind("ctrl+a>shift+-", "pane.split", { direction = "down" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>z", "pane.zoom")

require("smart-splits-rex").setup()
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("ctrl+" .. key, "smart_splits_focus", { direction = direction, key = "ctrl+" .. key })
end

rex.mode("resize", { exclusive = true })
rex.bind("ctrl+a>r", "client.mode.enter", { name = "resize" })
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
	rex.bind("resize/" .. key, "pane.resize", { direction = direction })
	rex.bind("resize/shift+" .. key, "pane.resize", { direction = direction, amount = 15 })
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")

rex.bind("ctrl+a>s", "session.switch")
rex.bind("ctrl+shift+j", "session.next")
rex.bind("ctrl+shift+k", "session.previous")
rex.bind("ctrl+a>shift+j", "client.tab.move_to_next_session")
rex.bind("ctrl+a>shift+k", "client.tab.move_to_previous_session")

rex.set("resume.trust.nvim", {
	command = { "nvim" },
	run = { "nvim", "-c", "lua require('persistence').load()" },
	detect = true,
})
