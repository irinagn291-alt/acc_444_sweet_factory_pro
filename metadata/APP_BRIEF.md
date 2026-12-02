<!-- gf-brief source=ed47afc68cc3e22e9e15da63979f176bd1c2e280b80095694f056a984ea20039 written=2026-12-02T23:51:14+03:00 -->
# Sweet Factory

## What it is

Sweet Factory is an offline candy factory game for players who enjoy idle production and conveyor-routing puzzles. The workshop makes sweets automatically for recipe discovery and shop orders, while “Jelly contracts” let players design, test, compare, and ship their own production lines.

## Launch and onboarding

1. The launch screen displays “Sweet Factory”. On first launch, an illustrated three-page tutorial opens with “Sweet Factory” at the top and “Skip” on every page. “Skip” completes onboarding and opens the “Workshop” tab.
2. “Jelly takes shape” displays “Three fruits go through three different molds.” Tap “Next” or swipe left. The back arrow is labeled “Previous” for accessibility and is disabled on this page. The page indicator is announced as “Page 1 of 3”.
3. “Set the belts in motion” displays “Turn the rollers to guide each batch toward the packer.” Tap “Next” or swipe left to advance. Tap the “Previous” arrow or swipe right to go back. The indicator is announced as “Page 2 of 3”.
4. “Fill your first ticket” displays “Connect the feeds and see whether the packer can keep up.” Tap “Open first order” or swipe left to open “Contract 1” in “Fruit Receiving”. “Previous” or a right swipe goes back. The indicator is announced as “Page 3 of 3”.
5. The first contract says “Connect all three fruit feeds to the packer. Run the compact packer first, then try the rapid model.” “Done” closes this first-launch presentation and reveals “Workshop”, even if the contract is unfinished. Later cold launches go straight to “Workshop”.

## Screens

Labels below quote the English interface. Values in braces stand for changing numbers or names. Icon-only controls are identified by their accessibility labels where provided.

### “Workshop” tab — “Sweet Factory”

- The subtitle is “A little sweetness, always growing”. “Factory coins” shows the balance and “Coins / minute” shows the production rate. Coins are in-game currency. The screen says “Factory coins stay in this game and are used for upgrades and decorations.”
- “Jelly contracts” opens “Order desk”. The sliders icon, labeled “Settings”, opens “Settings” from this and each of the other three tabs.
- “THE CANDY FLOOR” shows the conveyor illustration and “Running”. The illustration is announced as “Your candy conveyor is running”. Its accompanying copy reads “Good things take a little time.” and “Your factory keeps working while you’re away.”
- “While you were away” shows “+{amount} coins” when there are away earnings to report. “Lovely!” dismisses and clears the summary.
- “Production lines” shows each “Line {number}”, its current recipe, time remaining, and “Mixing”, “Baking”, or “Cooling” progress. The question-mark icon labeled “How to play” opens “Your first little factory”. “Change recipe” opens “Choose a recipe”. Tap a discovered recipe row labeled with its name and “Make” to assign it and restart that line’s cycle. “Close” dismisses the picker.
- “On the shelf” shows quantities of discovered sweets. “Merge sweets” switches to the “Recipes” tab.
- “Sweet Week” displays “A fresh collection challenge on days 1–7 of each month (UTC).” During the event it shows “Now open”, “Make 120 sweets”, and “Deliver 3 orders”, with counts. “Collect 500 coins” claims the reward once both goals are met and changes to “Challenge completed”. Outside the event it shows “Next month” and “Begins” with a date.

### “Upgrades” tab — “Upgrades”

- The subtitle is “Build your sweetest production line”. The screen shows “Factory coins” and “A small idea. A sweeter factory.”
- Each upgrade shows “Level {current}/{maximum}” and a purchase button labeled “Upgrade · {amount} coins”. “Whisk & wonder” offers “Faster cycles on every line” up to level 8. “Room to grow” offers “Add another independent conveyor” up to four lines. “Pack with care” offers “Shorter packing times for new orders” up to level 5. At the limit the button reads “Fully upgraded”.
- The recipe hint reads “Discover recipes by merging two matching sweets in the recipe chest.”
- Under “Dress your workshop”, the choices are “Rose studio”, “Lilac studio”, and “Mint studio”. Each card shows “Owned” or “300 coins”. “Choose” buys and applies an unowned decoration or applies one already owned. The current decoration shows “Selected”.
- The “Settings” icon opens “Settings”.

### “Orders” tab — “Orders”

- The subtitle is “Made with care. Delivered with a smile.” Counters show “Delivered” and “Ready”. The “Order type” selector offers “All shops” for current orders and recently delivered daily orders, “Daily orders” for daily offers and their statuses, and “Packing queue” for queued, packing, and ready parcels.
- The instructions read “Pack sweets from your shelf. Deliver each parcel before its deadline.” Shop names are “Corner café”, “Little market”, “Garden bakery”, and “Cloud shop”. Cards show the recipe, “Sweets: {quantity} · Coins: {reward}”, and “Deadline” with relative time on active orders. The sun icon is labeled “Daily order”.
- “On shelf: {stock}/{required}” shows whether there is enough stock. “Pack order” reserves the requested sweets and puts the parcel into the shared packing queue. The card shows “Queued” while it waits and “Packing” once it starts, with progress and “Ready in” plus a countdown.
- “Deliver order” appears when a parcel is ready. Tapping it awards the listed coins and increments “Delivered”. Completed cards can show “Delivered” and expired cards can show “Deadline passed”.
- The empty state reads “The conveyor is quiet” and “Pack an order from All shops to start your queue.” The footer reads “Daily orders refresh at midnight UTC. Expired parcels return their sweets to your shelf.”
- The “Settings” icon opens “Settings”.

### “Recipes” tab — “Recipe chest”

- The subtitle is “Merge two sweets. Discover something new.” The collection header shows “{count} / 8”, “Recipes discovered”, and “Two of a kind make the next sweet.”
- The recipe order is “Berry jelly”, “Peach drop”, “Cloud meringue”, “Rose macaron”, “Cocoa truffle”, “Vanilla cupcake”, “Rainbow cake”, and “Celebration tart”.
- Discovered cards show “On shelf: {count}” and “{amount} coins per cycle”. “Merge 2”, accompanied by an arrow and the next sweet’s illustration, uses two of the current sweet to make one of the next. The first merge into a recipe unlocks it for production lines. The final card reads “Your collection is complete!”
- Locked cards read “A sweet discovery awaits” and “Merge the previous recipe to unlock this conveyor recipe.”
- The “Settings” icon opens “Settings”.

### “Order desk”

- The “Workshop” picker selects “Fruit Receiving”, “Orchard Hall”, “Copper Kettles”, “Citrus Press”, “Syrup Room”, “Cooling Hall”, “Pectin Lab”, “Jelly Loft”, “Packing Annex”, or “Dispatch Hall”. Changing the selection previews that workshop’s first contract.
- Numbered buttons “1” through “10”, announced as “Contract {number}”, preview the corresponding contract. All ten workshops and their ten contracts can be selected from the start. “Weekly order” toggles the weekly ticket preview. That ticket says “Same floor plan for everyone until Monday, 00:00 UTC.”
- The preview shows “Contract {number}” or “Weekly order”, the workshop name, targets for “Berry”, “Peach”, and “Citrus”, “Floor limit: {limit}”, and the simulation duration in seconds. A check or star marks a recorded shipment. “Open order” opens the displayed contract. The navigation back arrow returns to “Workshop”.

### “Contract {number}” or “Weekly order”

- The workshop name heads the screen. “Berry”, “Peach”, and “Citrus” show packed counts against targets. “Area used: {used}/{limit}” reports the belts and packer footprint. The animated floor is a five-row, seven-column grid with three fruit feeds, walls, and a fixed packer.
- Select an arrow labeled “Right”, “Down”, “Left”, or “Up” for accessibility, then tap an editable tile to place or turn a belt. Select the eraser labeled “Erase” and tap a belt to remove it. Tiles are announced by content and position, for example “Empty, row 1, column 2”. Tile content can also be “Wall”, “Packer”, a fruit name, or a belt direction. “Show solution arrows” toggles the guide overlay without placing belts.
- The packer menu displays “Compact” or “Rapid” and is announced as “Packer: {model}”. “Compact” takes three seconds per pack and one unit of area. “Rapid” takes one second per pack and three units of area. “Cycle: {seconds} s · Area: {area}” and “Each feed releases a batch every {seconds} s.” describe the setup.
- “Required recipe: {ingredients}” gives the required order, with arrows between ingredients. The three ingredient menus display “Fruit”, “Syrup”, or “Pectin” and are announced as “Ingredient {position}: {ingredient}”. Choosing an ingredient swaps it into that position.
- “Simulation · {elapsed}/{limit} s” tracks the run. The play icon is labeled “Play line” and changes to “Pause line” while moving. “Step +1 s” pauses playback and advances one second. “Run to end” finishes the run immediately. “Reset” returns the current layout to time zero. Output metrics read “Packs/min: {rate}”, “Idle: {seconds} s · Blocked: {seconds} s”, and “Rejected: {count}”.
- “Ship contract” records a completed run that meets the targets. First shipment earns 60 factory coins and a zero-reject shipment earns a one-time 40-coin bonus, including on the first attempt if it qualifies. The recorded result displays “Shipped” or “Zero-defect shipment”. A stale weekly ticket can display “This weekly order has closed.”
- Under “Line variants”, “Save A” and “Save B” store or overwrite that slot for the current contract and show “Variant A saved.” or “Variant B saved.” “Load A” and “Load B” restore the corresponding layout and reset the simulation. “Compare A and B” pauses the current run and opens “Compare lines”.
- The navigation back arrow returns to “Order desk” when entered from there. “Done” returns to “Workshop” when the first contract was opened from onboarding.

### “Compare lines”

- “Variant A” and “Variant B” each show a blueprint, packer model, used area against the limit, fruit output counts, ingredient order, throughput, idle and blocked time, rejects, and any diagnosed issue. A check or warning symbol indicates whether the saved layout can ship. Each comparison uses a full simulation of the saved layout.
- “Done” returns to the editor and its paused run.

### “Settings”

- Under “Sound”, “Sound effects” controls contract sound effects and is on by default. “Workshop music” controls music during contract playback and is off by default.
- Under “Reminders”, the text reads “Get a gentle reminder when a parcel is ready and when Sweet Week begins.” “Local reminders” enables or disables scheduling and starts off. Status messages are “Reminders are on”, “Reminders are off”, “Reminders are disabled in Settings”, and “Reminders could not be scheduled. Try again.” “Open Settings” appears when permission has been denied and opens the app’s system settings.
- “Export file” opens the system save picker with the suggested name “Sweet Factory - Records”. “Import file” opens the system file picker for a compatible factory export. Status messages are “File exported”, “The file could not be exported.”, “File imported”, and “The file could not be imported.” A successful import brings up “Choose your factory” for review before replacement.
- Under “About your factory”, the copy is “Fully offline. No ads, purchases, accounts or tracking. Choose a file to open, or send a copy directly to someone. Changes stay on this device until you share again.” The clock note reads “Production uses your device clock. Moving the clock backward pauses progress until time catches up.”
- “How to play” closes “Settings” and opens “Your first little factory”. The version line reads “Sweet Factory · 1.2.3 (17)”. “Done” closes “Settings”.

### “Choose your factory”

- The import review says “Review the imported save before replacing the one on this device. Coins and stock stay separate.” “This device” and “Imported save” each show a coin total and “Delivered: {count}”. The status reads “Stored on this device”. The review can appear inside “Settings” or as its own sheet.
- “Keep this device” dismisses the imported candidate and keeps current progress. “Use imported save” replaces current progress with the imported factory and catches it up to the device clock. “Continue offline” dismisses the candidate and keeps the device’s factory. The standalone sheet requires one of these choices.

### “Your first little factory”

- “Bake while you’re away” — “Every line mixes, bakes and cools sweets automatically. Coins grow by the production rate and elapsed device time.”
- “Merge to discover” — “Use two matching sweets to make one of the next recipe. A discovered recipe can be assigned to any line.”
- “Pack, then deliver” — “Orders use sweets from your shelf. One packing queue serves every shop. Return before the deadline to deliver ready parcels and collect coins.”
- “Grow at your pace” — “Spend factory coins on faster tools, extra lines and decorations. All features are free and work offline.”
- “Done” closes the guide.

### “Save notice”

- “The last save could not be read. A backup was restored when available.” appears after local recovery or fallback to a fresh factory. “The save could not be written. Free device storage and try again.” appears when saving fails. “OK” dismisses the alert.

### “Sweet Factory” widgets

- The widget description is “Your factory, ready at a glance.” Before game data is available, a widget shows “Open your factory to begin”.
- The small Home Screen widget shows “Ready” and “Open to deliver”. Medium and large widgets show “While you were away” and “factory coins”. The large widget also shows “Packing queue”, up to three order previews marked “Ready”, “Packing”, or “On the board”, and “Next upgrade: {amount} coins” or “Fully upgraded”.
- The rectangular Lock Screen widget shows “Order ready” or “Packing order”, a progress bar, and the recipe name, or “Pack an order in your factory” when idle. The circular and inline widgets show the ready count, with “Ready: {count}” on the inline widget. Tapping a widget opens “Orders” after onboarding.

## Features

- “Production lines” automatically mix, bake, and cool sweets, grow “Factory coins”, and catch up after time away.
- “Recipe chest” uses “Merge 2” to discover eight sweets. “Change recipe” assigns discovered sweets to individual lines.
- “Whisk & wonder”, “Room to grow”, “Pack with care”, and “Dress your workshop” let players spend factory coins on speed, capacity, packing, and appearance.
- “All shops”, “Daily orders”, and “Packing queue” provide timed stock, packing, and delivery management.
- “Sweet Week” provides monthly production and delivery goals and a 500-coin reward.
- “Jelly contracts” includes 100 campaign contracts across ten workshops and a rotating “Weekly order”. Players route three fruit feeds, choose a packer, set ingredient order, and test under area and time limits.
- “Show solution arrows”, simulation playback and stepping, production diagnostics, “Line variants”, and “Compare A and B” support design and comparison.
- “Ship contract” records shipments and “Zero-defect shipment” results and rewards them with factory coins.
- “Local reminders”, “Sound effects”, “Workshop music”, “How to play”, “Export file”, “Import file”, and Home Screen and Lock Screen widgets.

## Behaviours that can look like bugs

- “Previous” is disabled on onboarding page one. “Next” advances until it becomes “Open first order”. “Skip” and “Open first order” both complete onboarding permanently for that installation’s current app data.
- The shelf starts at zero. Wait for a production cycle to finish. “Merge 2” requires two of that exact sweet. Progress through the previous recipe to clear “A sweet discovery awaits”. “Choose a recipe” lists discovered recipes only. Changing a recipe restarts that line’s cycle, and buying “Whisk & wonder” restarts current cycles across all lines.
- “Upgrade · {amount} coins” and an unowned studio’s “Choose” stay disabled until enough factory coins accrue. “Fully upgraded” and “Selected” are disabled completion states.
- “Packing queue” begins with “The conveyor is quiet”. Switch to “All shops”, wait for enough stock, then tap “Pack order”. If “The packing queue cannot meet this deadline.” appears, pick a later-deadline order. Existing parcels share a single queue, so packing time includes any wait behind them.
- “Deliver order” appears only when packing finishes. A missed deadline returns reserved sweets. Ordinary shop cards are removed and replenished as they are delivered or expire. “Daily orders” refresh at midnight UTC, and a daily card can show “Delivered” or “Deadline passed” while it remains listed.
- “Collect 500 coins” requires both “Make 120 sweets” and “Deliver 3 orders”. “Challenge completed” disables collection for that month. Progress resets for the next month, and outside days 1–7 the card shows “Next month”.
- “Device time is earlier than your save. Progress resumes when the clock catches up.” pauses production and disables the tab content until device time reaches the saved time.
- Fixed fruit feeds, “Wall” tiles, and the “Packer” cannot be edited. Tapping a tile that already matches the selected tool does nothing. Changing a belt, ingredient order, or packer, or loading a variant, restarts the simulation. “Reset” also restarts the run and preserves the current layout. Leaving the editor or putting the app in the background pauses playback.
- “Floor area exceeded” calls for fewer belts or a smaller packer. “Berry feed is disconnected”, “Peach feed is disconnected”, and “Citrus feed is disconnected” call for a continuous route from the named feed to the packer. “Ingredient order causes rejects” calls for matching “Required recipe”. “Bottleneck at the packer” signals congestion. Try a faster packer if the floor limit allows it.
- “Play line”, “Step +1 s”, and “Run to end” disable at the time limit. “Reset” lets the player run the setup again. “Ship contract” requires the full run and every fruit target. After “Shipped”, only a zero-reject upgrade can ship again. After “Zero-defect shipment”, shipping stays disabled for that ticket. If “This weekly order has closed.” appears, return to “Order desk” and open the current “Weekly order”.
- “Load A” and “Load B” start disabled until their slots are saved. “Compare A and B” needs both slots. Unsaved editor changes and elapsed simulation time are lost on reopening a contract.
- “File imported” means a compatible save is ready for review. Choose “Use imported save” to apply it or “Keep this device” or “Continue offline” to dismiss it.
- The status “Reminders are on” reflects system authorization and can still appear after “Local reminders” is switched off. The switch controls whether the game schedules reminders.

## Starter content and resume

A new factory starts with 120 factory coins, “Rose studio” selected, one running “Berry jelly” line, an empty shelf, three ordinary shop offers, and three daily offers. The first “Fruit Receiving” contract starts with a partially built belt layout with three gaps. Other contracts start without placed belts. Variant slots start empty.

Workshop stock, coins, upgrades, discovered recipes, decorations, unfinished packing, event progress, and shipped contract results persist. Workshop production and parcel deadlines advance with device time while away. Save a contract layout with “Save A” or “Save B” to resume it. Reopening loads B if available, then A, then the starter layout, always at simulation time zero.

## Permissions

- **Notifications.** The app asks for system authorization for alerts, sounds, and badges when the player first turns on “Local reminders” in “Settings”. There is no custom usage-description string. The preceding in-app copy is “Get a gentle reminder when a parcel is ready and when Sweet Week begins.”
- Parcel reminder copy is “An order is ready” with “Your sweets are packed. Open the factory to deliver them before the deadline.” Event reminder copy is “A new Sweet Week begins” with “Visit your factory for this month’s collection challenge.”

## Absent

Login or accounts, in-app purchase, ads, analytics, user-generated content submission or publishing, an account deletion flow, and an App Tracking Transparency prompt are all absent. Player-built conveyor layouts are part of gameplay and can be saved locally for reuse.

## Data and support

Game progress stays on the device by default. “Export file” and “Import file” provide manual transfer through the system file picker. An imported factory replaces local progress only after “Use imported save”, and the game keeps a local recovery backup when available. There is no automatic cloud sync and no on-screen “Contact” or “Support” control. “How to play” provides in-app help.

## Scanning and health

None.

## Platform

iPhone and iPad, with a minimum of iOS 17.5. iPhone supports portrait and both landscape orientations. iPad also supports upside-down portrait. The app uses a light appearance and adapts layouts to wider screens.

Gameplay is available across regions with common UTC schedules. Daily orders refresh at midnight UTC, the weekly ticket rotates Monday at 00:00 UTC, and “Sweet Week” runs on days 1–7 UTC. Interface text is localized for English, French, Spanish, Italian, German, Dutch, Japanese, Korean, Swedish, Danish, Norwegian Bokmål, and Finnish, with English variants for the UK, Canada, and Australia and a Canadian French variant. Formatting follows a supported preferred language and region, with US English as fallback. Some dynamic labels remain in English. The app name is “Sweet Factory” across the supplied localizations.

## Category

Games — Simulation.
