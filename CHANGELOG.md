# Changelog

## 12.2.2 - 2027-01-01

1. The player window now has a color-coded attendance summary and can be filtered by attendance type.
2. Each raid team can choose which roster types get a NoShow for missing a raid.
3. Removing a player from the roster stops counting raids missed afterwards.
4. Raid History is easier to read.
5. Cleaned up the Roster page.
6. Fixed a bug causing some players to show up as "Unknown".
7. Loot with missing bosses can be filled in from rolls or marked as Trash.
8. Fixed some leftover branding to PopLoot.

## 12.2.1 - 2026-12-30

1. LootViewer is now officially PopLoot.
2. Your raid history, loot, rosters, and settings carry over the first time you log in.
3. You will see a small LootViewer folder next to PopLoot. It only brings your data over, so please leave it in place for now.
4. Your saved data is now in `PopLoot.lua` instead of `LootViewer.lua`. The old file is kept as a backup and is no longer updated.
5. Sync still works with guild members who have not updated yet.
6. `/lv` and `/lootviewer` still work.

## 12.2.0 - 2026-12-24

1. LootViewer is becoming PopLoot, officially when patch 12.2.0 launches.
2. Added shortcuts `/pl` and `/poploot`.
3. Added PopLoot Authority with same functionality as LootViewer Authority.
4. Added midnight season 3 information.
5. Fixed a Lua error when opening Configuration in guilds that set authority in Guild Information.
6. Updated for patch 12.2.0.

## 12.1.15 - 2026-11-23

1. The LootViewer window has a new look: calm dark colours, one teal accent, simple line icons, pill switches, and key numbers at the top of each page.
2. The sidebar shows your guild under the LootViewer name, groups pages into Raids, Dungeons, and Addon, and shows whether a raid is being tracked.
3. Raid History, Players, and Roster use one actions menu (click the dots or right-click a row) instead of rows of edit and delete buttons.
4. The Roster page lists players by role with a side panel for editing team, type, and roles. Import, export, and send are in one Transfer menu.
5. Loot History can show any mix of difficulties, and its distribution bars are easier to read with a count for each difficulty.
6. Attendance shows how many raids each player attended and highlights anyone under 90%.
7. Fixed "script ran too long" errors and reduced CPU use when opening Raid History or Loot History with large saved histories.
8. Fixed a Lua error when guild information is hidden, and restricted whispers are now safely ignored while standby whispers still work.

## 12.1.13 - 2026-10-07

1. Guild roster updates no longer keep restarting automatic sync while you are idle.
2. Logging in still checks for the latest guild roster and main and alt links.
3. Joining a raid still checks for roster changes after the login check.
4. Large roster transfers use less CPU while their messages arrive.
5. Incomplete team transfers stop retrying after two attempts, and guild rank is checked again before applying a transfer.
6. Add roster direct import and export
7. Send a roster to a character, party, or raid. Confirmation appears above the addon window even before the sender's guild rank has loaded, and the sender sees receipt or rejection messages.
8. Roster strings can be decoded for an external site with the included Python function.

## 12.1.12 - 2026-09-28

1. Guild sync now shares roster assignments, main and alt links, and known guild ranks when an authorized player accepts a sync invite.
2. Roster changes now reach online guildmates automatically, including team assignments, promotions, demotions, roles, main swaps, and removed alt links.
3. Roster updates respect guild authority settings and keep the newest edit when players have changed the same data.
4. Logging in and joining a raid now catch up main and alt links and known guild ranks, with retries when Blizzard has not finished loading the needed data.
5. The raid comparison now shows the roster sync result and explains when the other player needs an addon update.
6. Improved cross-realm roster matching and guild-rank lookup during sync.
7. Added `/lv sync_debug` to help diagnose a guild-rank lookup that cannot be resolved.

## 12.1.11 - 2026-09-14

1. Added a Players tab under Configuration with player search and an optional Show Pugs filter.
2. Added player Edit and confirmed Delete actions for managing tags, alt links, rosters, attendance, loot, and trades.
3. Player details and main-character search results now show the full Name-Realm so cross-realm characters are easy to identify.
4. Loot history now resolves short player names against the active raid instead of incorrectly assigning the guild realm.
5. Existing synthetic player aliases are repaired automatically when raid attendance identifies one unambiguous character.
6. Added an Always Show Roster Invites option so team invites remain available outside scheduled raid hours.

## 12.1.10 - 2026-09-02

1. Raid sync now recognizes the same raid across different players and imports only missing attendance, kills, loot, and trades.
2. Existing raid IDs are automatically normalized once, with linked attendance, loot, and trades preserved.
3. Added scheduled roster invites with filters for Raiders, Trials, Helpers, or everyone.
4. Roster invites skip grouped players, pace invite requests, and convert parties to raids when needed.
5. Added roster-status and alt icons to the team roster page.
6. Raid and loot history now exclude Pugs when All Raid Tags is selected.
7. Improved Raid Nights with MIA and Loot columns, a wider Type column, and better column ordering.
8. Added team-deletion confirmation, bonus-roll filtering for dungeon loot, and clearer red/green toggle colors.

## 12.1.9 - 2026-08-28

1. Raid Nights now uses a scrollable list instead of page buttons.
2. Raid Details now uses compact side-by-side cards with wrapped boss names and key raid totals.
3. Raid History now defaults to guild raids, lists each team separately, and keeps Pugs isolated.
4. Attendance Meter now sorts players by attendance percentage.

## 12.1.8 - 2026-08-28

1. Player searches now support clickable Name-Realm results and avoid accidental cross-realm duplicates.
2. Roster syncing now reliably selects the newest authoritative snapshot.
3. Roster editing is faster, with team, type, and role controls shown beside the selected player.
4. Roster and attendance lists now use consistent player cards with roster-status and alt icons.
5. Main-to-alt swaps retain the player's correct attendance status.
6. Attendance begins with a player's first guild raid, shows earlier raids in gray, and excludes Pugs from All Teams.
7. Loot can be assigned to Guild Bank, including historical BoEs with legacy data issues.
8. Raid details now show the night's loot, while loot Distribution excludes Pugs unless selected directly.

## 12.1.7 - 2026-08-25

1. Helpers now appear in their own roster category instead of under their primary combat role.

## 12.1.6 - 2026-08-25

1. Added a Roster page with raid-team tabs, role groups, cached player search, and authority-based editing.
2. Added Raider, Trial, and Helper roster types, multi-team assignments, guild roster syncing, and automatic no-shows for missing Raiders and Trials.
3. Redesigned Player Information with Main, Alt, and Pug tags, main-character search, roster controls, alt lists, attendance details, and a Class field only when needed.
4. Guild sync now compares raid lists, lets each player choose missing raids, retries lost transfers, and shows live progress.
5. Fixed restored or transferred raids losing linked attendance, loot, or trade records.
6. Fixed scheduled raid selection, empty raid records, and historical attendance duration, and added optional LFR tracking.
7. Trades now include only captured raid loot, and inactive guild-member attendance controls stay hidden.

## 12.1.5  August 19, 2026

1. Fixed duplicate loot and trade records.
2. Manual sync now shares raid nights, loot, trades, raid teams, and excluded items in both directions.
3. Added bonus loot tracking for raids and dungeons. Raid bonus loot has its own tab and does not count as regular raid loot.
4. Bonus loot is marked as personal, cannot be traded, and uses the correct reward difficulty.
5. Scheduled raids now start tracking inside the raid when most of the group belongs to your guild. You are asked to choose when more than one raid team is scheduled.
6. Dungeon Logging is on by default. The menu now separates raids and dungeons, and the season filter defaults to Current Season.
7. Warbound gear is ignored, and Curios are grouped by the winner's armor type.
8. The Roll column shows Need, Greed, or Transmog when known. Roll tooltips group each roll type, and raid history ignores zones outside the raid.

## 12.1.4 - 2026-08-17

- Fixed guild authority scanning to avoid the protected legacy Guild Information API by reading and caching the guild club description only from the out-of-combat Configuration panel.

## 12.1.3 - 2026-08-16

- Added guild-wide authority directives through Guild Information, with locked Authority and Trusted Rank controls, safe local fallbacks, validation warnings, and in-panel setup guidance.

## 12.1.2 - 2026-08-16

- Improved and reorganized the UI with clearer naming, responsive history tables, two-column configuration sections, foreground modals, and load-on-demand options.
- Added a global account-wide Pugs raid team with local-only storage, optional automatic tracking, unrestricted Pugs editing, and raid-team reassignment.
- Added account-wide Midnight Season 2 dungeon logging for Mythic+, Mythic 0, trades, and specialization-aware bonus rolls while keeping dungeon data local.
- Added DPS-style raid and dungeon loot distribution with final-owner accounting, clickable difficulty segments, proportional bars, and persistent loot-level filters.
- Expanded Raid and Loot History with global season/content selection, raid tags, World/LFR support, dungeon filters, and detailed zone and boss information.
- Improved loot and trade management with exact roll icons, manual trade recording, detected-trade attribution, final-owner display, and safer item exclusions.
- Improved raid-team configuration and scheduling with per-team sync exclusion, portable time zones, visual raid-time sliders, grace periods, trusted ranks, and confirmed pruning.

## 12.1.1 - 2026-08-11

- Added Midnight Season 1 and Season 2 raid definitions, automatic Season 2 rollover, and a manual current-tier override.
- Limited scheduled tracking prompts to guild groups inside raids from the active tier.
- Added season filters to attendance, meter totals/details, loot, and trade history.
- Replaced the 1-12 month attendance range with 1-6 months, each Midnight season, and all seasons.
- Anchored late attendance to the scheduled server-time raid start plus the configured grace period instead of the time tracking begins.
- Limited 1-6 month attendance ranges to the current season so a new tier never inherits prior-season raids.
- Added a season-aware Tier history tab grouped by token type, with armor slot, recipient, difficulty, and loot method; Midnight Season 2 has its own catalog and undefined seasons show a clear empty state.

## 12.1.0 - 2026-08-01

- Refreshed the `/lv` window with the shared LootViewer addon theme, flat sections, sidebar branding, icons, tabs, and semantic controls.
- Added resizable, off-screen-capable window positioning with saved size and position.
- Reworked attendance detail into scrollable alphabetized status tables and replaced raid-row actions with edit and trash icons.
- Reworked the attendance meter into a scrollable section and split history into Recent, Trades, and Exclusions tabs.
- Added the session-only `/lv guild_set <guild>` stored-guild override.

## 0.1.0 - 2026-08-01

- Created the standalone LootViewer addon project.
- Added guild-scoped raid attendance, loot, trade, and manual override tracking.
- Added local verification, packaging, deployment, and tag-based CurseForge release tooling.
