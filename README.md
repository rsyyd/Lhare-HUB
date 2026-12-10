# Lhare HUB — Blox Fruits

Script client-side, style Maru HUB: window gelap, rail tab, toggle pill, bisa di-drag di HP.

## Pakai

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/rsyyd/Lhare-HUB/main/bloxfruits.lua"))()
```

Atau executor: paste isi `bloxfruits.lua` → Execute. Butuh executor yang support `loadstring` (Delta/Codex/Arceus mobile).

## Isi

- Main: Auto Farm Level (quest otomatis), Fast Attack, Auto Equip Melee, Auto Skill, Auto Chest, Auto Buso, alokasi stat, reroll race
- Fruit: sniper (notif + bring + auto store), scan manual
- Teleport: 17 titik pulau
- Misc: noclip, jalan di air, anti AFK, fullbright, rejoin, auto hop
- Config: simpan/muat JSON (butuh `writefile`)

## Batasan

- Murni client-side, kena anti-cheat kalau teleport terlalu jauh berulang.
- Tabel `Quest` (level → mob) dan koordinat `Tp` di-hardcode; geser kalau map update.
- Sniper hanya nama fruit resmi di `FruitList`; fruit baru tambahkan manual.
- Reset noclip butuh toggle ulang ke off.

## Test

```
lua5.1 test_smoke.lua   # stub Roblox, cek load + loop + unload tanpa error
```
