# Free Apple Health → My Training Shortcut

This first version is a **one-tap Shortcut plus paste/import**. It never asks for a Supabase token or OpenAI API key. The website cannot access HealthKit directly.

## Build on iPhone

Open **Shortcuts → +**, name it **My Training Health**, and add these actions. Apple sometimes changes action labels between iOS versions.

1. **Find Health Samples**: Type **Heart Rate Variability**; Start Date in the last 24 hours; sort by Start Date newest first. If possible, filter to samples from your Apple Watch. Add **Calculate Statistics → Average** of their **Value**. Name the resulting number **HRV**. If you have no HRV samples, wait for watch readings rather than inserting zero.
2. **Find Health Samples**: Type **Resting Heart Rate**; Start Date in the last 2 days; sort by Start Date newest first; limit 1. Add **Get Details of Health Sample → Value**. Name the result **RHR**.
3. **Find Health Samples**: Type **Sleep** or **Sleep Analysis**; restrict to the last sleep period, ideally after yesterday evening, and only **Asleep** stages (Core, Deep, REM; exclude Awake and In Bed). Get **Duration** of each asleep segment and **Calculate Statistics → Sum**. Convert the resulting duration to **minutes** if the action uses seconds or hours. Name the result **SleepMinutes**. **Check this total against Apple Health before importing**; duplicate samples or overlapping sources can inflate totals. If your iOS version cannot filter sleep stages reliably, use a manual Ask for Input number for SleepMinutes until we improve the Shortcut.
4. Add **Text** with exactly the three magic variables separated by vertical bars:
   
   `HRV | RHR | SleepMinutes`

   Example output: `58 | 52 | 462`. Do not type the variable names literally; insert the blue magic variables. Numbers only, no units.
5. Add **Copy to Clipboard** using the Text action's result. Optionally add **Open URL** for `https://asipowicz.github.io/Training/`.

## Import

Run the Shortcut, open **My Training → Settings → Apple Health Shortcut import**, paste the clipboard text, and tap **Import today's health data**. Open **Coach → Apple Health trends** to see the readings. Importing again on the same calendar day replaces that day's values.

**Important:** This import is manual and includes no direct Bevel proprietary scores. It records HRV (ms), resting heart rate (bpm), and sleep duration (minutes). Your data is saved in browser storage and also syncs to your Supabase account when signed in. It is sensitive health information: do not share clipboard output or account credentials with others.

## Troubleshooting

- If the app says it cannot parse, confirm the clipboard contains three plain numbers separated by `|`, with no units.
- HRV is an SDNN measurement and is not necessarily interchangeable with Bevel's recovery score.
- Apple Health can hold overlapping sleep samples from multiple apps; filter to one source or validate totals.
- iOS background Shortcut execution and Health permission prompts vary; begin by running manually.


## One-tap opening (new)

Keep your existing Shortcut actions that produce the Text value `HRV | RHR | SleepMinutes` (for example `58 | 52 | 462`). Replace or supplement Copy to Clipboard with:

1. Add **URL Encode** (also called **Encode URL**) and set its input to the existing three-number Text result.
2. Add a **Text** action containing `https://asipowicz.github.io/Training/?health=` followed immediately by the **encoded output magic variable** (not the literal variable name).
3. Add **Open URLs**, using the new Text action as its URL.
4. Run the Shortcut. My Training opens Settings with the values prefilled. Check all three numbers and tap **Confirm health import**. **Cancel** discards them. No import happens without confirmation.

**Privacy warning:** URL parameters can be exposed to browser history, network infrastructure or access logs before the app clears them. This method sends HRV, resting heart rate and sleep duration in the URL to GitHub Pages. Do not include names, passwords, or identifying information. For greater privacy, keep using the clipboard/paste method instead. The app immediately removes the health parameter from its displayed address and never saves the values until confirmation.
