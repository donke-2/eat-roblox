# Eat!

A Roblox simulator I built in Luau. Players eat to earn Fat, spend it on food they can equip, and rebirth to reset their progress in exchange for a higher earnings multiplier.

[Play Eat! on Roblox](https://www.roblox.com/games/108880203985513/eat)

## How it works

- The shop and inventory UI use RemoteEvents to send player actions to the server. Server scripts update balances, handle purchases, and equip food.
- Roblox DataStoreService saves each player’s balance, rebirth count, inventory, and equipped food. The game autosaves every five minutes and saves when players leave.

## Where to start

| File or folder | What it contains |
| --- | --- |
| [gameEvents.server.luau](src/ServerScriptService/gameEvents.server.luau) | Earning Fat, rebirths, purchases, equipping, and autoclicking |
| [leaderstats.server.luau](src/ServerScriptService/leaderstats.server.luau) | Player stats and save logic |
| [ReplicatedStorage](src/ReplicatedStorage) | RemoteEvents and the inventory module |
| [ServerStorage](src/ServerStorage) | Food tool templates |
| [StarterGui](src/StarterGui) | Shop and other UI exported as Roblox models |

This repository contains a partial export made with Rojo Syncback. The full game is available on Roblox.