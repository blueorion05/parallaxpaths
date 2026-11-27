-- Chat presentation reads only the server's verified attribute.
local Players = game:GetService("Players")
local Chat = game:GetService("TextChatService")

Chat.OnIncomingMessage = function(message)
    local source = message.TextSource
    local speaker = source and Players:GetPlayerByUserId(source.UserId)
    if not speaker or speaker:GetAttribute("ParallaxVIP") ~= true then return nil end
    local properties = Instance.new("TextChatMessageProperties")
    properties.PrefixText = '<font color="#FFD392">[VIP]</font> ' .. message.PrefixText
    return properties
end
