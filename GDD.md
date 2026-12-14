# CRUCIBLE — Game Design & Creative Direction Document (GDD)

## 1. Concept & Unique Selling Proposition (USP)
**CRUCIBLE** este o evoluție tactilă, 3D PBR și roguelite-light a genului 2048, proiectată special pentru **Android (Portrait, one-handed)**.

În loc de pătrate plate cu cifre pe o grilă statică, jucătorul înclină fizic un **creuzet de bazalt și alamă**, forjând materiale alchimice reale (*Cărbune → Cupru → Bronz → Fier → Argint → Aur → Rubin → Safir → Smarald → Ametist → Obsidian → Stea Lichidă → Aether*).

### De ce sparge plafonul clasic 2048:
1. **Celula Incandescentă (Crucible Hotspot):** O celulă de jar viu se mută la fiecare 5 ture. Fuziunea pe ea declanșează **OVERFORGE** (`×2` scor + undă de șoc + bonusuri de catalizator), distrugând strategia pasivă de colț.
2. **Impact Momentum:** Piesele care alunecă ≥ 2 celule înainte de fuziune lovesc cu **IMPACT CRITIC** (`×1.5` scor, hit-stop de 35ms, scântei direcționale, vibrație Android). Viteza și poziționarea contează.
3. **Catalizatori (Roguelite Run Modifiers):** La atingerea pragurilor de scor (500, 1.800, 4.500, 10.000, 22.000...), jucătorul alege **1 din 3 Catalizatori** care schimbă regulile run-ului (ex. *Twin Ember*, *Alchemist's Surge*, *Forge Hammer*, *Heavy Inertia*, *Golden Edge*, *Resonant Chain*).

## 2. Direcție Vizuală & Audio (Mobile Flagship Craft)
- **Estetică:** Obsidian vulcanic, alamă șlefuită, metale PBR, pietre prețioase fațetate și nuclee energetice cu inele orbitale.
- **Iluminare & Post-Procesare:** Tonemapping ACES Filmic, Bloom/Glow HDR fin, iluminare dinamică locală (`OmniLight3D`) pe piesele de nivel înalt (64+) și pe Celula Incandescentă.
- **Game Feel („Juice”):**
  - Înclinare fizică (tilt) a întregii table în direcția glisării, cu revenire elastică.
  - Squash & stretch la impact, pop elastic la fuziune, hit-stop la impact critic.
  - Micro-screen-shake direcțional și feedback haptic nativ Android (`Input.vibrate_handheld`).
  - Unde de șoc 3D și particule GPU de jar/scântei.
- **Audio Procedural Armonic:** Sintetizator PCM în timp real (`AudioStreamGenerator`) — fiecare fuziune cântă pe o scară pentatonică ce urcă în armonie odată cu nivelul piesei și combo-ul.

## 3. Arhitectură Tehnică (Godot 4.7 — Android Mobile Renderer)
- `scripts/core/game_state.gd` — Motorul de reguli 4×4 decuplat, combo, hotspot, momentum, catalizatori, undo și salvare.
- `scripts/core/material_catalog.gd` — Catalogul celor 13 tier-uri de materiale (geometrie + PBR + culori + lumină).
- `scripts/audio/sound_forge.gd` — Sintetizator audio procedural (fără dependențe externe).
- `shaders/` — Shadere PBR pentru bazalt vulcanic, piese metal/cristal, celulă incandescentă și unde de șoc.
- `scripts/visual/tile_3d.gd` & `board_3d.gd` — Reprezentare 3D, animații fizice, iluminare, particule și raycast pentru Forge Hammer.
- `scripts/ui/hud_controller.gd` — UI mobil portrait, overlay-uri de catalizatori și game over, popup-uri 3D-to-2D.
