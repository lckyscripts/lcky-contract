# lcky-contract (Advanced Job Contract System)

An advanced, highly-optimized, and fully dynamic Job Posting / Contract system for FiveM. Built with a robust **Bridge Architecture**, it natively supports multiple popular frameworks and target systems out of the box.

Designed to enhance Roleplay (RP) by allowing any player to post job listings, task requests, or business hiring announcements directly through an interactive NPC.

---

## 🖼️ Preview

**View Job Postings** — compact card grid with search, salary-type filters, created time and time left.

![View Job Postings](job_postings.png)

**Job Details** — popup with pay, poster, created time, expiry and a contact number that stays hidden until it is revealed.

![Job Details](contract_details.png)

---

## 🌟 Features

* **Framework Agnostic:** Seamlessly supports `qbx_core`, `qb-core`, and `es_extended` via an easily expandable Bridge system.
* **Target Support:** Compatible with both `ox_target` and `qb-target`.
* **Universal Access:** No job restrictions! Any player can walk up to the NPC and post a job for their business or daily tasks.
* **Clean NUI Panel:** Ships with its own web UI (`web/`), written in **Vue 3** and built with **Vite**: compact card grid with search and salary-type filters, a detail popup whose contact number is revealed on click, create/update and confirm popups, and notifications at the top of the panel. No `ox_lib` menus or dialogs are used anymore; `ox_lib` is only kept for points, callbacks, locale and clipboard.
* **Smart Database Optimization:** 
  * Expired job listings are filtered out dynamically and will never be shown to players.
  * A background loop automatically cleans up expired rows in the database every 1 hour, ensuring your SQL tables never get bloated.
* **"My Postings" Hub:** Players have full control over their active postings. They can update details or delete their postings at any time.
* **Configurable Limits:** Set maximum posting durations (e.g., 72 hours) directly in the config.
* **Dynamic NPC Spawning:** Uses `ox_lib` points to spawn the NPC only when players are nearby, keeping client resource usage at 0.00ms.

---

## 📋 Dependencies

Ensure you have the following resources installed and started *before* `lcky-contract`:

* [ox_lib](https://github.com/overextended/ox_lib)
* [oxmysql](https://github.com/overextended/oxmysql)
* Your Framework (`qbx_core`, `qb-core`, or `es_extended`)
* Your Target System (`ox_target` or `qb-target`)

---

## 🛠️ Installation

1. **Download & Extract**
   Extract the `lcky-contract` folder into your server's `resources` directory (e.g., inside an `[lcky-scripts]` folder).

2. **Database Setup**
   Open your database management tool (HeidiSQL, phpMyAdmin, etc.) and run the SQL file located at:
   `install/contracts.sql`

3. **Configuration**
   Open `shared/config.lua` and adjust the settings to match your server:
   ```lua
   -- Choose your Framework: 'qbx', 'qb', or 'esx'
   Config.Framework = 'qbx'
   
   -- Choose your Target system: 'ox_target' or 'qb-target'
   Config.Target = 'ox_target'
   
   -- Set the maximum duration (in hours) a player can list a job
   Config.MaxDuration = 72
   ```

4. **Start the Resource**
   Add the following line to your `server.cfg`. Ensure it is placed *after* `ox_lib` and `oxmysql`:
   ```cfg
   ensure ox_lib
   ensure oxmysql
   ensure lcky-contract
   ```

---

### UI Development (Vue 3 + Vite)

The NUI source lives in `web/` and is shipped **pre-built** in `web/dist/`, which `fxmanifest.lua` loads (`ui_page 'web/dist/index.html'`). The server therefore needs no Node.js.

```sh
cd web
npm install
npm run dev     # local development with hot reload
npm run build   # writes web/dist — run this before shipping a change
```

Project layout:

* `src/state/board.js` — reactive store, NUI actions, formatting and validation
* `src/composables/` — `useNui` (callbacks + messages) and `useToast` (notifications)
* `src/components/Ui*.vue` — shared primitives (button, field, select, modal, toast, empty, skeleton, icon)
* `src/components/Job*.vue`, `RailEntry.vue` — panel screens
* `src/styles/ui.css` — design tokens and component styles

When editing the UI, keep `base: './'` in `vite.config.js` (FiveM resolves built assets relatively) and keep `html`/`body` transparent, otherwise the game view gets covered. The panel is unmounted with `v-if` when it closes, so the client releases the DOM and timers.

---

## ⚙️ Configuration Options

### Adding / Moving the NPC
You can easily add multiple Job Centers or move the existing NPC by editing the `Config.NPCs` table in `shared/config.lua`:

```lua
Config.NPCs = {
    {
        model = `a_m_y_business_02`, -- Ped model
        coords = vector4(238.48, -407.97, 47.92, 345.5), -- X, Y, Z, Heading
        scenario = "WORLD_HUMAN_STAND_MOBILE" -- Animation/Scenario
    }
}
```

### Localization (Translation)
Everything is 100% translatable. Open `locales/en.json` and change the text to match your server's language. 

---

## 🚀 How It Works In-Game

1. **Locate the NPC**: Players go to the Job Center coordinates and use their "Target" key on the NPC.
2. **Job Center Panel**: A single panel opens with three areas:
   * **Create Job Posting**: Opens a form to fill out Business Name, Job Title, Salary, Salary Type, Contact Number, Description, and Duration.
   * **View Job Postings**: Shows all active jobs as clickable cards (title, business, pay, description preview, created time, time left) with search and salary-type filters. Clicking a card opens the detail popup; the contact number stays hidden until "Reveal number" is clicked.
   * **My Postings**: Shows the player's own jobs. The detail popup of an own posting has **Update Details** and **Delete Posting** actions.
3. **Closing**: `ESC` or clicking outside the panel returns the cursor to the game. `ESC` closes one layer at a time: first an open popup, then the panel.

---

### Author
Created with ❤️ by **LuckyScripts**
