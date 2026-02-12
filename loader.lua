+-- Roblox server script: sends a webhook whenever a player joins,
+-- including the server JobId so you can trace the exact server instance.
+-- Place in ServerScriptService and configure WEBHOOK_URL.
+
+local Players = game:GetService("Players")
+local HttpService = game:GetService("HttpService")
+
+local WEBHOOK_URL = "https://discord.com/api/webhooks/REPLACE_WITH_YOUR_WEBHOOK"
+
+local function isWebhookConfigured()
+	return WEBHOOK_URL ~= "" and not WEBHOOK_URL:find("REPLACE_WITH_YOUR_WEBHOOK", 1, true)
+end
+
+local function buildPayload(player)
+	return {
+		username = "Roblox Job Notifier",
+		content = string.format("`%s` joined server `%s`", player.Name, game.JobId ~= "" and game.JobId or "N/A"),
+		embeds = {
+			{
+				title = "Player Joined",
+				description = string.format("**%s** (`%d`) joined this server.", player.Name, player.UserId),
+				color = 3447003,
+				fields = {
+					{ name = "Job ID", value = game.JobId ~= "" and game.JobId or "N/A", inline = false },
+					{ name = "Place ID", value = tostring(game.PlaceId), inline = true },
+					{ name = "Players", value = string.format("%d/%d", #Players:GetPlayers(), Players.MaxPlayers), inline = true },
+					{ name = "UTC Time", value = os.date("!%Y-%m-%d %H:%M:%S"), inline = true },
+				},
+			}
+		}
+	}
+end
+
+local function sendJoinWebhook(player)
+	if not isWebhookConfigured() then
+		warn("Webhook URL is not configured. Set WEBHOOK_URL to your Discord webhook.")
+		return
+	end
+
+	local ok, err = pcall(function()
+		HttpService:PostAsync(
+			WEBHOOK_URL,
+			HttpService:JSONEncode(buildPayload(player)),
+			Enum.HttpContentType.ApplicationJson,
+			false
+		)
+	end)
+
+	if not ok then
+		warn("Failed to send join webhook: " .. tostring(err))
+	end
+end
+
+Players.PlayerAdded:Connect(sendJoinWebhook)
