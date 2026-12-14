# CRUCIBLE — Forja Alchimică 3D

Evoluție 3D PBR + Roguelite-light a genului 2048, dezvoltată în **Godot 4.7.2** pentru **Android** (`com.crucible.forge`).

## Caracteristici principale
- **3D PBR & Shadere Custom:** Bazalt vulcanic cu vene de lavă dinamice, materiale metalice & geme fațetate, inele orbitale, unde de șoc și particule GPU.
- **Giroscop hardware Android & 120 FPS:** Reflexii și iluminare dinamică în timp real la înclinarea telefonului.
- **Mecanici anti-rutină:** Celula Incandescentă (*Overforge ×2*), *Impact Momentum*, *Mod Incandescent (Fever)*, *Zgură*, *Mercur Wildcard*, *10 Catalizatori Roguelite* și *Contracte Alchimice Live*.
- **Moduri de joc:** Clasic, **Blitz 90s**, **Provocarea Zilnică**, **Codex Alchimic** și **3 Teme 3D de Creuzet**.
- **Google AdMob Rewarded Ads:** Integrare nativă Android (`CrucibleAdMobPlugin.java`) pentru a doua șansă la Game Over.

## Configurare Android Build Template
Binarele engine-ului Godot (`android/build/libs/*.aar`) sunt excluse din Git din cauza limitei de 100 MB. Pentru a compila local APK-ul din Godot 4.7:
1. Deschide proiectul în Godot 4.7.2.
2. Asigură-te că ai instalate template-urile Android `4.7.2.stable`.
3. Exportă cu preset-ul `Android` (Gradle build activat).
