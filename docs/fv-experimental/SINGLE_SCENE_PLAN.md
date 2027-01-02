# Single-Scene-Plan — pro Kay-Me-Single eine Bloodshot-Szene

> Idee des Projektleiters (02.01.2027), aufgenommen von Cline. Ziel: das
> Asset-Wachstum „Sammelhaufen wächst und nimmt an Qualität zu" systematisieren —
> jede Single bekommt eine eigene kleine Bloodshot-Szene als wieder nutzbare
> Zwei-Richtungs-Brücke zwischen Film-Toolchain und Spiel.

## Kreislauf pro Single (z.B. `DISCOVERING THE GATE`)

1. **Szene schreiben** — kleine `.blood`-Datei unter `src/examples/flagship/`
   (Vorlage: `lava_signal.blood`, 188 Zeilen: Camera-Rig, Meshes aus
   `Mesh3D`-Primitiven, Area-Lights, `CinemaGrade`, 2D-Text-HUD).
   Beat-Grid an der Single orientieren (`bloodshot.BeatGrid`, Tempo der Single).
2. **Render** — `scripts\bloodshot.cmd render <name> target/<name>.mp4 --fps 24
   --size 960x540 --set preview=1` (Schnellvorschau) bzw. Master-Tier für Release.
3. **Extraktion → Spiel** — `--export-glb` bzw. `target\<name>.exe --export-glb`
   → GLB nach `godot_project/assets/models/...` (Vertrag: `ShipRoot` →
   Exterior/Interior-LODs, Roof_Cutaway, Cockpit_Canopy; siehe
   `LOCAL_COMFYUI_BLOODSHOT_3D_LOD_PIPELINE.md` im Freeport-VECTOR-Repo).
   Material-/Textur-Stills über `--still`/`frame` als PBR-Quellen nach
   `asset_gallery/qa_textures/`.
4. **Rückbau → Szene/Video** — vorhandene Spiel-Assets (Texturen, Backdrops,
   Sprites) in die Szene laden: GLB via `bloodshot.load_gltf_file` (wie
   `wren_studio.blood`), 2D-Sprites als HD-2D-Billboards (wie `intro/cockpit.blood`
   mit `CockpitShutter`-Muster) oder im Video-Edit über
   `fv-toolchain/video_edit_pipeline/` (Ken-Burns/Overlay, s. `render_segment.ps1`).
5. **Video-Montage** — Single-Audio aus `asset_gallery/audio/` als Track;
   Szene + Band-Sprite-Overlays + Schiff-Flyby als Cut; Titelkarten mit
   `treti_records`-Logo; Effekte (Scanlines, Glow, Glitch-Cuts) wie im
   Freeport-Vector-Intro v8.

## Kandidaten-Reihenfolge (Story-Wichtung, s. KAYME_SONG_ASSET_MATRIX.md)

| # | Single | Szene-Idee | Asset-Richtung |
| --- | --- | --- | --- |
| 1 | DISCOVERING THE GATE | ✅ `lava_signal` (fertig) | Gate-Ring → Godot-Dungeon-Entrée |
| 2 | THE ESCAPE | Spaceport-Exodus, Wall-of-Fire | Intro-Segmente S01/S04 wiederverwenden |
| 3 | EXPLORATION OF THE SHIP | Studio-Deck der RV Songbird, Kuppel-Fenster | `wren_studio`-Muster + Innenraum-Texturen |
| 4 | ETERNAL COSMIC RIDERS | Roam-Flyby durch Nebel/Schwarzes-Loch | Himmelboxen (P4-Lücke) |
| 5 | MEETING A MENG | Blaue Halle + Übersetzer-Box | Meng-Texturpaket (P1-Lücke) zuerst generieren |

## Offene Abhängigkeiten

- Meng-Texturen/-Sprites (P1) und Mond-Umgebungstexturen (P1) fehlen noch →
  ComfyUI-Run nach dem HD-Pack (`gen_hd_sprite_pack.py` zuerst beenden!).
- `BEYOND THE METALLIC GATE`: nur Songtext, kein Audio-Master (Nutzer liefert
  WAV, Konvertierung nach Rezept §5 KAYME_LORE_MUSIC.md).
- Godot-Seite: Asset-Kopien nur nach Freigabe in den Asset-Integrations-Worktree
  (Branch `tretboot-bloodshot-asset-integration`), Main-Checkout bleibt sauber.