# lcky-contract (Advanced Job Contract System)

An advanced, highly-optimized, and fully dynamic Job Posting / Contract system for FiveM. Built with a robust **Bridge Architecture**, it natively supports multiple popular frameworks and target systems out of the box.

Designed to enhance Roleplay (RP) by allowing any player to post job listings, task requests, or business hiring announcements directly through an interactive NPC.

---

## 🌟 Features

* **Framework Agnostic:** Seamlessly supports `qbx_core`, `qb-core`, and `es_extended` via an easily expandable Bridge system.
* **Target Support:** Compatible with both `ox_target` and `qb-target`.
* **Universal Access:** No job restrictions! Any player can walk up to the NPC and post a job for their business or daily tasks.
* **Beautiful UI:** Exclusively uses `ox_lib` (Input Dialogs, Context Menus, and Alerts) for a modern, native-feeling user experience.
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
2. **Main Menu**: They will be greeted with three options:
   * **Create Job Posting**: Opens a form to fill out Business Name, Job Title, Salary, Contact Number, Description, and Duration.
   * **View Job Postings**: Opens a list of all active jobs on the server. Clicking one reveals all details. Players can click the "Contact" button to instantly copy the phone number to their clipboard.
   * **My Postings**: Shows jobs created by the player. Here, they can **Update** the details or **Delete** the posting.

---

### Author
Created with ❤️ by **LuckyScripts**
