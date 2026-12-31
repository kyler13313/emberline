# Emberline

A troll and test menu for your own Roblox games. It works on PC and phones.
Only the game's owner and the user IDs in `TESTERS` get the menu. In Studio it opens for anyone.

## Add it to your game

You need a computer with Roblox Studio.

1. Download `Emberline.rbxmx`.
2. Open your game in Studio and delete any older Emberline script.
3. Right-click **ServerScriptService**, choose **Insert from File** and pick `Emberline.rbxmx`.
4. Press **Play** to test it, then publish.
5. Join a new server. The menu opens by itself.

## Files

- `Emberline.rbxmx`: the menu, ready to insert.
- `Emberline-one-script.txt`: the same menu as one script. Paste it into a normal **Script** in ServerScriptService or Workspace. Use this or the `.rbxmx`, not both.
- `backgrounds/`: optional lava pictures. Upload them to Roblox, then put their IDs in `BACKGROUNDS` near the top of the menu script. Without them, the menu draws its own cracks.

To let someone else use the menu, add their user ID to `TESTERS` in the owner check.

It hasn't been tested in real Roblox yet.
