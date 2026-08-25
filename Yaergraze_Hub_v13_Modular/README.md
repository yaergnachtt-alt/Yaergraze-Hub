# Yaergraze Hub - Best Version (Modular Ready)

**Rusty Rafts** | Full Features | Auto Fishing v3.2 | Hardened Anti-Admin | Tornado-safe Spectator

## Cara Pakai (Paling Mudah & Stabil)

1. Extract zip ini
2. Buka file **Main.lua**
3. Copy seluruh isinya
4. Paste ke executor (Delta, Arceus X, dll) lalu Execute

Main.lua sudah berisi **semua fitur lengkap** (Loot ESP, Character ESP, Auto Align, Instant Interact, Auto Fishing v3.2, dll).  
Tidak perlu load module lain untuk bisa dipakai.

## Struktur Folder

```
Yaergraze_Hub_Best_Modular/
├── Main.lua                 ← Entry point (langsung execute ini)
├── Config/
│   └── Settings.lua
├── Core/
│   ├── Security/
│   │   └── AntiAdmin.lua
│   ├── Gameplay/
│   │   ├── InstantInteract.lua
│   │   ├── AutoFishing.lua
│   │   ├── AutoAlign.lua
│   │   └── Movement.lua
│   └── Visual/
│       ├── LootESP.lua
│       ├── CharacterESP.lua
│       └── Fullbright.lua
├── UI/
│   └── (UI terintegrasi di Main untuk stabilitas)
└── README.md
```

## Catatan Modular

Karena kebanyakan executor Roblox **tidak mendukung `require` lokal** dengan baik, versi ini dirancang:

- **Main.lua** = full script siap pakai (recommended)
- File di folder Core/Config = versi terpecah untuk pengembangan / upload GitHub raw nanti

Kalau mau pure modular load via HttpGet dari GitHub:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/USERNAME/REPO/main/Main.lua"))()
```

## Fitur Utama

- Instant Interact (kecuali loot & revive)
- Auto Fishing v3.2 (lebih stabil, jarum lebih sering stay hijau)
- Auto Align Raft 90° & Door/Roof
- Loot ESP lengkap (item name + stars + warna)
- Enemy / Player ESP + Health Bar
- Fullbright
- Speed Boost + Infinite Jump
- Anti-AFK
- Hardened Anti-Admin + Spectator/Freecam Detection (tornado-safe)
- Drop All Items
- Custom Display Name
- Auto Re-Execute + Soft Recover
- UI Responsive + Minimize + Confirm Close

## Update

Edit Main.lua → re-execute.  
Settings tersimpan di `Yaergraze_RustyRaft_Best.json`

---

**Yaergraze Hub Best**  
Made for Rusty Rafts
