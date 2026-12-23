# 06 – Arkitektur

## Mappar
```
res://
  scenes/        backyard.tscn (huvudscen), player.tscn, shed.tscn, hud.tscn, sandbox_<namn>.tscn
  scripts/
    core/        game_services.gd, save_system.gd
    player/      first_person_controller.gd, player_interactor.gd, player_health.gd, tool_holder.gd
    interaction/ interactable.gd
    plants/      plot.gd, plant_growth.gd, plant_health.gd, behaviours/
    seeds/       seed_instance.gd, chemistry_service.gd, bandex.gd
    economy/     wallet.gd, inventory.gd, shop_service.gd, buyer_npc.gd
    shed/        shed_door.gd, shed_upgrade.gd
    defense/     turret.gd (senare)
    ui/          hud.gd, shop_ui.gd, inventory_ui.gd, bandex_ui.gd
  data/          .tres: species/, traits/, chemicals/, tools/, upgrades/
  materials/     ett material per palettfärg
  assets/        modeller, texturer, ljud
Docs/            (.gdignore, importeras inte)
```

## Systemöversikt
```
PlayerInteractor ─► Interactable ◄─ Plot / Buyer / ShopWall / UpgradeCatalog / Workbench / ShedDoor
      │
  ToolHolder ─► PlantHealth ─► tillståndsmaskin ─► droppad böna
                                   ▲
                     PlantGrowth (tid, höjd, stadium)
GameServices (autoload): Wallet, Inventory, SaveSystem, Bandex, Chemistry
```

## Principer
- **Data i Resource-filer, tillstånd i vanliga klasser** som kan sparas som JSON.
- **Interaktion:** `class_name Interactable extends Area3D` eller en komponentnod med
  `get_prompt() -> String`, `can_interact(player) -> bool`, `interact(player)`.
  Spelaren hittar den med en `RayCast3D` (3 m).
- **Spelaren:** `CharacterBody3D` (1,8 m hög, radie 0,3), kamera på 1,65 m.
  WASD gå, mus titta, mellanslag hoppa, Shift springa, E interagera, Esc släpper musen.
- **Växter är modulära:** tillväxt + HP + tillstånd + 0..n attacknoder.
- **Höjd:** stammen byggs i segment så att 60 m inte blir tungt.
- **UI:** `Control`-noder, uppdateras via signaler.
- **Spara:** JSON i `user://`.
- **Fysik:** `RigidBody3D` bara för droppade bönor och projektiler. Ingen navigation behövs i början.
