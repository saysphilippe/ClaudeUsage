# Claude Usage widget

A small always-on-top Windows desktop widget that shows how much of your Claude Code usage you have spent:

- **5-hour session** â€“ tokens used in the current 5-hour window, how much is left, and when it resets
- **Weekly limit** â€“ tokens used this week and when the weekly limit resets (or over the last 7 days, until you enter the reset time)
- **History tab** â€“ charts of tokens per day (7, 30 or 90 days) and today by hour, plus your most-used models and projects

It reads the local Claude Code logs in `%USERPROFILE%\.claude\projects`. Nothing is sent anywhere, and no API key or login is needed.

**Your own account only:** the widget never signs in to Claude and contains no credentials. It only reads the logs Claude Code writes on *your* PC, so it always shows the usage of whoever is signed in to Claude Code on that Windows user account â€“ never the author's or anyone else's.

The widget can show its text in **English**, **Norwegian (Norsk)**, **Swedish (Svenska)** or **Danish (Dansk)**. You choose the language during installation and can change it later from the right-click menu.

## Requirements

- Windows 10 or 11 (uses the built-in Windows PowerShell 5.1 â€“ nothing extra to install)
- Claude Code, used on the same PC

> **Claude Code only.** The widget measures usage from **Claude Code** (the command-line tool and its logs), not from chats in the Claude app or on claude.ai, and "Log in" signs in through Claude Code. The Claude desktop app has a code tab that uses its own copy of Claude Code, and the widget can read that usage; "Log in" also finds that copy if Claude Code is not installed separately. Plain chats in the app cannot be measured, so if you only chat in the app the widget will stay at 0 %. Install Claude Code first (`irm https://claude.ai/install.ps1 | iex` in PowerShell), or read the chat usage on claude.ai under Settings â†’ Usage.

## Install

### Option 1 â€“ one-line install

Open PowerShell and run:

```powershell
irm https://raw.githubusercontent.com/saysphilippe/ClaudeUsage/main/install.ps1 | iex
```

Or download [`Install.cmd`](Install.cmd) and double-click it.

### Option 2 â€“ install from a downloaded copy

1. Download the repository (**Code â†’ Download ZIP**, then extract it) or clone it:
   ```powershell
   git clone https://github.com/saysphilippe/ClaudeUsage.git
   ```
2. In that folder, run:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
   ```

### What the installer does

1. Asks which language the widget should use:
   ```
   Choose display language / Velg sprÃ¥k / VÃ¤lj sprÃ¥k / VÃ¦lg sprog:
     1) English
     2) Norsk
     3) Svenska
     4) Dansk
   ```
   To skip the question (for example in a script), set the language first: `$env:CLAUDEUSAGE_LANG = 'no'` (or `'en'`, `'sv'`, `'da'`).
2. Copies the widget to `%LOCALAPPDATA%\ClaudeUsage`.
3. Adds a **Claude Usage** shortcut to your Desktop and Startup folder, so the widget starts when you log in.
4. Starts the widget.

Running the installer again updates the widget and keeps your settings (limits, position, language).

You do not need `install.ps1` on disk to update: right-click the widget and choose **Update the widget** (it fetches the installer from GitHub), or paste the one-line command from Option 1 into PowerShell. The installed folder (`%LOCALAPPDATA%\ClaudeUsage`) only holds the widget itself, not the installer.

The widget also checks GitHub for a newer version at start-up and every six hours (it compares itself with `ClaudeUsageWidget.ps1` on the `main` branch). When there is one, an amber line **New version available – click to update** appears under the status text at the bottom of the full widget; clicking it does the same as *Update the widget*.

## Using the widget

- **Move it:** drag it with the left mouse button.
- **Switch view:** click **Now** or **History** in the top-right corner.
- **Options:** right-click it.

### History tab

- **Tokens per day:** choose **7d**, **30d** or **90d**. Hover over a bar to see the date and exact amount. Today's bar is lighter.
- **Today by hour:** shows when you used Claude today. The current hour is lighter.
- **Models** and **Top projects:** the share of tokens per model (for example Opus 5.5 and Sonnet 5.5) and per project folder over the selected period. Sessions started outside a project â€“ in the Windows folder (for example `C:\Windows\System32`, where an administrator terminal opens), your home folder or the root of a drive â€“ are grouped as **No project**. To get them counted per project, start Claude Code from the project folder.

Claude Code deletes its own logs after 30 days by default. The widget therefore keeps a daily summary in `%LOCALAPPDATA%\ClaudeUsage\history.json`, so the history keeps growing beyond that. It only covers the time since you installed the widget, plus whatever logs Claude Code still had at that point.

| Menu item | What it does |
|---|---|
| Refresh now | Re-reads the logs (this also happens automatically every minute) |
| Calibrate 5-hour / weekly limit from /usage % | Run `/usage` in Claude Code and type the percentage it shows. The widget then works out your real limit, so its percentages match Claude's. |
| Set 5-hour / weekly limit manually | Enter a token limit directly |
| Set when the weekly limit resets | Copy the reset time from `/usage` (for example "Oct 9, 3pm") or type a day and time ("Thu 15:00", "09.10 15:00"). The week then runs from that time and resets every 7 days, like Claude's own weekly limit. |
| Extra credits | Credit limit in USD, credits used according to claude.ai, and the day the credits reset |
| Always on top | Keeps the widget above other windows |
| Language | Switches between English, Norsk, Svenska and Dansk immediately |
| Close | Closes the widget until next login or until you start it from the Desktop shortcut |

Settings are saved in `%LOCALAPPDATA%\ClaudeUsage\config.json`. Reinstalling keeps both your settings and your history.

> Without the status line below, the percentages are estimates based on your local logs. Calibrate them against `/usage` for the best accuracy.

**Over 100 %:** the percentage is not capped. Above the limit the bar turns red, the line shows how much you are *over* (for example "1.1M used Â· 98K over the limit") and a note explains why: you are using extra credits, or the real limit is higher than the one set in the widget. If `/usage` in Claude Code shows less than the widget, calibrate (right-click â†’ Calibrate â€¦) so the widget matches.

### Exact figures from Claude Code (status line)

With a Pro or Max plan, Claude Code reports your exact usage â€“ the same percentages and reset times as `/usage` â€“ to its [status line](https://code.claude.com/docs/en/statusline). The installer adds a small status line script (`statusline.ps1`) that saves these figures for the widget and shows a short line at the bottom of Claude Code, for example `Opus 5.5 Â· 5h 37% (â†’14:05) Â· week 21% Â· context 12%`.

The widget then uses Claude's own 5-hour and weekly windows, shows when they reset, and recalibrates the limits by itself, so you no longer need to calibrate by hand. The figures update each time Claude Code replies, and the footer shows when they were last received. If you already have a status line of your own, the installer leaves it alone and the widget estimates from your logs as before. Uninstalling removes the status line again.

### Pace this week

Under the weekly limit, a chart compares your usage this week (blue) with an even pace up to the weekly reset (grey dashed). With the status line, the blue line follows the weekly percentages Claude Code reported â€“ the same figures as `/usage` â€“ which the status line logs in `live-log.csv`. Before the first reported figure of the week, its shape comes from your local logs. A dashed line shows where you end up at your average pace so far. The text below says how much you can use per day and still stay within the limit, or â€“ if you are going too fast â€“ when you will reach it.

### Extra credits (cost control)

If your plan lets you use extra credits once you hit your limits (for example Pro with a monthly spend limit), right-click â†’ **Extra credits â†’ Set credit limit (USD)** and enter that limit. The Now tab then shows a credits section:

- **Bar:** the solid part is what you have used this period. The faint part is the forecast for the whole period at your current pace, and it turns red if the forecast passes the limit.
- **Used and left** in USD, plus your local currency (NOK, SEK or DKK, at Norges Bank's daily rate) when the widget is in Norwegian, Swedish or Danish.
- **Status line:** whether credits are being used right now, how much per hour, and when they run out at this pace. If you are still inside your plan, it shows when you will reach the 5-hour limit.

The cost is estimated from Anthropic's API list prices for each message sent while you were over the 5-hour or weekly limit. The estimate is only as good as your limits, so calibrate them from `/usage` first. For an exact figure, use **Extra credits â†’ Enter credits used from claude.ai** with the amount shown under Settings â†’ Usage on claude.ai. The widget then counts on from that amount. **Credit reset day** sets the day of the month the period starts (default: the 1st). Setting the limit to 0 hides the section.

The widget only sees Claude Code on this PC. Usage in the Claude app or on claude.ai counts against the same limits but is not shown.

## Uninstall

Double-click [`Uninstall.cmd`](Uninstall.cmd), or run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\ClaudeUsage\uninstall.ps1"
```

This stops the widget and removes its files, shortcuts, settings and saved history.

## Several accounts

If you switch between Claude accounts (for example two Pro subscriptions), the status line script notes which account is signed in. The widget then keeps live figures, the weekly log, history and limits **per account**, counts each log line for the account that was signed in at the time, and lists every account with its 5-hour and weekly usage and reset times. The header shows which account the figures belong to; right-click > Account to pin one instead of following the signed-in account. Run `Install.cmd` again to update the status line script.

## Several accounts at the same time

Run each account in its own Claude Code config folder (`CLAUDE_CONFIG_DIR`), for example `%USERPROFILE%\.claude-work`. Folders named `.claude-*` that hold a `.claude.json` are found by themselves; other folders can be added from the menu (**Extra Claude folders...**). The widget reads the logs of every folder, counts each line for the account that made it, and shows one line per account with a second line telling which project that account worked on last and when. The account Claude Code is using now has a green dot.

* **New Claude account...** (menu) creates the folder with the same status line (so the widget gets exact figures) and a desktop shortcut.
* **Create desktop shortcuts** makes one shortcut per account (`Claude - standard`, `Claude - work`, ...). Each opens Claude Code for that account only, with the account in the window title and in the status line (`[name]`). Sign in once in a new account's window with `/login`.

## Minimized view

Minimizing (the dash button) leaves a small box with the 5-hour %, the time to the next session and the weekly %, one line per account. Drag it anywhere on any monitor; the spot is saved in the widget settings (miniLeft/miniTop in config.json) and used the next time you minimize. A plain click opens the full widget again.

The **Mini** tab (next to Now and History) lets you choose what the minimized view shows: 5-hour %, time left in the session, the word "frozen", weekly %, time left of the week and the account name. The choice is saved in config.json (`miniShow`). More than a day left of the week shows only whole days (`3d`).


## Which account is in use

A green dot marks the account that is signed in to Claude Code right now, on its chip at the top, on its line in the account list and in the minimized view (there the other accounts get a grey ring, and it does not depend on the account-name option on the Mini tab). The orange chip is the account whose figures the widget shows. When those differ (you pinned another account), a note under the chips says "Showing X. Claude Code is using Y." so you never mistake one for the other. The minimized view now shows the account name also when there is only one account (turn it off on the Mini tab).

## Automatic updates (development)

`sync-installed.ps1` copies the widget files to the installed copy in `%LOCALAPPDATA%\ClaudeUsage` and restarts the widget if it was running. Settings and history there are not touched. The git `post-commit` and `post-merge` hooks (in `.git/hooks`, so they are local to the development PC) run it, so the installed widget follows every commit. Run it by hand with `powershell -File sync-installed.ps1`. Users who only install the widget are not affected.
