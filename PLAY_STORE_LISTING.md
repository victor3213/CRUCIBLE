# Ghid complet de publicare Google Play — CRUCIBLE

## 1. Fișiere pregătite pentru upload în Google Play Console
- **App Bundle semnat (Release `.aab`):** `build/crucible_release.aab` *(folosește automat unitatea reală Google AdMob `ca-app-pub-6646690746772854/3151576125`!)*
- **Iconiță aplicație (512 × 512 px PNG):** `store_assets/app_icon_512.png`
- **Grafică de promovare / Feature Graphic (1024 × 500 px PNG):** `store_assets/feature_graphic_1024x500.png`
- **Capturi de ecran telefon:** `store_assets/screenshots/` *(adaugă opțional încă 2–3 capturi din Blitz 90s / Codex / Catalizatori pentru o pagină de top!)*

## 2. Date de identificare & URL-uri
- **Package Name:** `com.crucible.forge`
- **Version Code / Name:** `1` / `1.0.0`
- **Target SDK / Min SDK:** API 36 (Android 16) / API 24 (Android 7.0) — 64-bit (`arm64-v8a`)
- **Website dezvoltator:** `https://victor3213.github.io/CRUCIBLE/`
- **Politica de Confidențialitate (Privacy Policy URL):** `https://victor3213.github.io/CRUCIBLE/privacy.html`

## 3. Texte gata de copiat (Română & Engleză)

### Română (ro-RO)
- **Nume aplicație (max 30 car.):** `CRUCIBLE: Forja Alchimică`
- **Descriere scurtă (max 80 car.):** `Evoluția 3D a lui 2048: forjează metale, catalizatori roguelite și mod Blitz!`
- **Descriere completă:**
  > **CRUCIBLE** reinventează genul 2048 într-o experiență tactilă 3D PBR, construită special pentru joc rapid cu o singură mână la până la 120 FPS.
  >
  > Nu mai aduna pătrate plate — înclină un creuzet din bazalt vulcanic și alamă și forjează **13 materiale alchimice reale**: de la Cărbune, Cupru, Bronz și Aur, până la Rubin, Safir, Smarald, Stea Lichidă și Aether.
  >
  > **Ce face CRUCIBLE diferit:**
  > • **Celula Incandescentă (Overforge ×2):** o celulă de jar viu se mută la fiecare 5 ture și dublează orice fuziune făcută pe ea.
  > • **Impact Momentum:** alunecările lungi declanșează lovituri critice cu scântei, hit-stop și feedback haptic.
  > • **10 Catalizatori Roguelite:** alege abilități care schimbă regulile rundei (Jar Dublu, Ciocanul Forjei, Vas de Mercur Wildcard, Val Alchimic).
  > • **Mod Incandescent (Fever) & Contracte Live:** leagă serii consecutive de fuziuni și completează misiuni în timp real.
  > • **3 Moduri de Joc:** Forja Clasică, **Blitz 90s** (contra-cronometru) și **Provocarea Zilnică**.
  > • **Codex Alchimic & 3 Teme 3D deblocabile:** Forja Vulcanică, Templul de Jad și Observatorul Astral.
  > • **Giroscop 3D & Audio Procedural Armonic:** înclină telefonul pentru reflexii reale pe metale și geme.

### Engleză (en-US — recomandat ca limbă implicită globală)
- **App Name:** `CRUCIBLE: 3D Alchemy 2048`
- **Short Description:** `Tactile 3D evolution of 2048 with roguelite catalysts, Overforge & Blitz 90s!`
- **Full Description:**
  > **CRUCIBLE** reimagines 2048 as a tactile 3D PBR alchemical forge built for silky-smooth one-handed mobile play up to 120 FPS.
  >
  > Stop merging flat numbers — tilt a volcanic basalt and brushed-brass crucible to forge **13 physical materials**: Coal, Copper, Bronze, Iron, Silver, Gold, Ruby, Sapphire, Emerald, Amethyst, Liquid Star, Solar Obsidian, and Aether.
  >
  > **Key Features:**
  > • **Living Ember Hotspot (Overforge ×2):** shifts every 5 turns, breaking passive corner play and rewarding bold strategy.
  > • **Impact Momentum:** long slides trigger critical impacts with sparks, hit-stop, and haptic feedback.
  > • **10 Roguelite Catalysts:** reshape every run with game-changing relics like Twin Ember, Forge Hammer, Mercury Wildcard, and Alchemist's Surge.
  > • **Fever Mode & Live Contracts:** chain consecutive merges for massive multipliers and real-time bonus quests.
  > • **3 Game Modes:** Classic Forge, **Blitz 90s** time attack, and **Daily Crucible**.
  > • **Alchemical Codex & 3 Unlockable 3D Themes:** Volcanic Forge, Jade Temple, and Astral Observatory.
  > • **Real Gyroscope Reflections & Harmonic Procedural Audio.**

## 4. Formulare obligatorii în Google Play Console
1. **Conține reclame (Ads):** **DA** — aplicația conține reclame Google AdMob (Rewarded Video).
2. **Siguranța datelor (Data Safety):**
   - Colectează sau partajează date? **DA** (prin SDK-ul terț **Google AdMob**).
   - Ce tipuri de date se bifează (standard pentru Google Mobile Ads SDK):
     - *Device or other IDs* (Advertising ID) — **Collected & Shared** (Advertising or marketing, Analytics, Fraud prevention).
     - *App activity / App interactions* & *Diagnostics / Crash logs* — **Collected & Shared** (Analytics, Advertising).
   - Datele sunt criptate în tranzit? **DA** (HTTPS).
   - Există metodă de ștergere cont? **NU** (aplicația nu are conturi de utilizator).
3. **Advertising ID Declaration:** **DA** — folosit pentru *Advertising or marketing* (Google AdMob).
4. **Categorie & Rating:** *Games → Puzzle*, IARC Rating: **PEGI 3 / Everyone** (fără violență, fără limbaj licențios).

## 5. BACKUP OBLIGATORIU — Cheia de semnare (Upload Keystore)
- Fișier: `keystore/crucible_upload.keystore` *(exclus automat din Git prin `.gitignore`!)*
- Alias: `crucible_upload`
- Parolă: `CrucibleForge2026!`
- **IMPORTANT:** Salvează o copie a fișierului `keystore/crucible_upload.keystore` într-un loc sigur (Google Drive privat / iCloud / USB). Fără această cheie nu poți semna update-uri viitoare!
