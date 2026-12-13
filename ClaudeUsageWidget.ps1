# Claude usage desktop widget - reads local Claude Code logs (~/.claude/projects/*.jsonl)
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, Microsoft.VisualBasic, System.Windows.Forms, System.Drawing, System.Net.Http

$dir      = Split-Path -Parent $MyInvocation.MyCommand.Path
$scriptPath = $MyInvocation.MyCommand.Path
$cfgPath  = Join-Path $dir 'config.json'
$histPath = Join-Path $dir 'history.json'
$logRoot  = Join-Path $env:USERPROFILE '.claude\projects'
$inv      = [Globalization.CultureInfo]::InvariantCulture

$cfg = [ordered]@{ sessionLimit = 1000000; weeklyLimit = 15000000; topmost = $true; left = 100; top = 100; language = 'en'; tab = 'now'; historyRange = 30
                   creditLimit = 0; creditResetDay = 1; creditBase = $null; creditBaseAt = $null; fx = $null; fxDate = ''; weeklyReset = $null; expanded = $false; minimized = $false; miniLeft = $null; miniTop = $null; miniShow = $null; account = ''; limits = $null }
if (Test-Path $cfgPath) {
    try { (Get-Content $cfgPath -Raw | ConvertFrom-Json).psobject.Properties | ForEach-Object { $cfg[$_.Name] = $_.Value } } catch {}
}
if ($null -eq $cfg.extraDirs) { $cfg.extraDirs = @() }
function Save-Config { $cfg | ConvertTo-Json | Set-Content $cfgPath -Encoding UTF8 }

$strings = @{
    en = @{
        title = 'Claude usage'; session = '5-hour session: {0:0}%'; resets = ' · resets in {0}h {1:00}m'
        usedLeft = '{0} used · {1} left'; week = 'Last 7 days: {0:0}%'; updated = 'Updated {0} · right-click for options'
        usedOver = '{0} used · {1} over the limit'; overHint = 'Over the limit – you are using extra credits, or the real limit is higher than set here. Calibrate from /usage (right-click).'
        askCal_session = 'Run /usage in Claude Code and enter the % shown for the 5-hour limit:'
        askCal_weekly = 'Run /usage in Claude Code and enter the % shown for the weekly limit:'
        askLimit_session = 'Token limit for the 5-hour window:'; askLimit_weekly = 'Token limit for the weekly window:'
        updNew = 'New version available – click to update'; mUpdate = 'Update the widget'; mRefresh = 'Refresh now'; mCalSession = 'Calibrate 5-hour limit from /usage %…'; mCalWeekly = 'Calibrate weekly limit from /usage %…'
        mExtraDirs = 'Extra Claude folders...'; askExtraDirs = 'Extra Claude config folders besides ~\.claude (CLAUDE_CONFIG_DIR), separated by ;. Folders named .claude-* are found by themselves. Empty = no change, - = clear:'
        mNewAcct = 'New Claude account...'; askNewAcct = 'Name of the new account (becomes the folder .claude-<name>, e.g. work):'; newAcctDone = 'Created {0}. Start the desktop shortcut "{1}" and sign in with /login. The widget then shows this account on its own.'; mShortcuts = 'Create desktop shortcuts'; shortcutsDone = 'Made {0} shortcut(s) on the desktop: {1}. Each opens Claude Code for one account, with the account in the window title.'
        mSetSession = 'Set 5-hour limit manually…'; mSetWeekly = 'Set weekly limit manually…'
        mTopmost = 'Always on top'; mLanguage = 'Language'; mClose = 'Close'
        tabNow = 'Now'; tabHist = 'History'; hDaily = 'Tokens per day'; hToday = 'Today by hour'
        hModels = 'Models'; hProjects = 'Top projects'; hTotal = 'Total {0} · avg {1}/day'
        hNoData = 'No data for this period yet'; hSince = 'History since {0}'; noProject = 'No project'
        hTodayTotal = 'Today {0} · busiest {1:00}:00–{2:00}:00'
        cLabel = 'Extra credits: {0} of {1}'; cSub = '{0} left · resets {1}'; cSubLocal = '{0} used · {1} left · resets {2}'
        cOk = 'Within your plan – no credits are being used.'; cOkEta = 'Within your plan. At this pace the 5-hour limit is reached in ~{0} (at {1}).'
        cUsing = 'Using credits now: ~{0}/hour.'; cEmpty = ' At this pace they run out in ~{0} (at {1}).'
        cResetFirst = ' The session resets first, in {0}.'; cOverIdle = 'Over the limit – new messages use credits.'
        cStopped = 'Credit limit reached – Claude stops until the {0} resets.'
        cForecast = 'Forecast for this period: {0}'; cSession = 'session'; cWeek = 'weekly limit'
        cTooHigh = 'Claude is still answering, so the estimate is too high. Enter the amount from claude.ai (right-click → Extra credits) and calibrate the limits from /usage.'
        weekFixed = 'Weekly limit: {0:0}%'; weekResets = ' · resets {0}'; mWeekReset = 'Set when the weekly limit resets…'
        paceTitle = 'Pace this week'
        paceAhead = 'Faster than an even pace (+{0:0}%). At this pace the weekly limit is reached {1}.'
        paceOk = 'Within an even pace ({0:+0;-0;0}%). You can use ~{1} per day until {2}.'
        paceFull = 'The weekly limit is reached. It resets {0}.'
        paceTip = 'Grey dashed: even pace to the reset · blue: your usage · dashed: forecast at your average pace so far'
        askWeekReset = 'When does the weekly limit reset? Copy it from /usage (e.g. "Oct 9, 3pm") or type day and time (e.g. "Thu 15:00"):'
        badTime = 'Could not read that time. Try for example "Thu 15:00" or "09.10 15:00".'
        noClaude = 'This widget shows usage from Claude Code (the command-line tool), not from the Claude app, and it signs in through Claude Code. Claude Code was not found on this computer. To use the widget, install it (PowerShell: irm https://claude.ai/install.ps1 | iex), open a new window and try again.'
        loginStart = 'Signing in to Claude. A browser window should open. If it does not, copy the link shown here and open it yourself, then paste the code back here. You can close this window when you are done.'
        calHint = 'The limits are not calibrated, so the credit estimate may be wrong. Right-click → Calibrate from /usage.'
        mCredit = 'Extra credits'; mCreditLimit = 'Set credit limit (USD)…'; mCreditSpent = 'Enter credits used from claude.ai…'; mCreditDay = 'Credit reset day…'
        askCreditLimit = 'Your monthly limit for extra credits in USD (0 hides the section):'
        askCreditSpent = 'Credits used this period in USD, as shown on claude.ai (Settings → Usage):'
        askCreditDay = 'Day of the month the credits reset (1–28):'
        minimize = 'Minimize'; restore = 'Session usage · click to open'
        more = '▸ Show more'; less = '▾ Show less'
    }
    no = @{
        title = 'Claude-forbruk'; session = '5-timers økt: {0:0}%'; resets = ' · nullstilles om {0}t {1:00}m'
        usedLeft = '{0} brukt · {1} igjen'; week = 'Siste 7 dager: {0:0}%'; updated = 'Oppdatert {0} · høyreklikk for valg'
        usedOver = '{0} brukt · {1} over grensen'; overHint = 'Over grensen – du bruker ekstra kreditter, eller grensen er høyere enn satt her. Kalibrer med /usage (høyreklikk).'
        askCal_session = 'Kjør /usage i Claude Code og skriv inn prosenten som vises for 5-timersgrensen:'
        askCal_weekly = 'Kjør /usage i Claude Code og skriv inn prosenten som vises for ukegrensen:'
        askLimit_session = 'Tokengrense for 5-timersvinduet:'; askLimit_weekly = 'Tokengrense for ukevinduet:'
        updNew = 'Ny versjon tilgjengelig – trykk for å oppdatere'; mUpdate = 'Oppdater widgeten'; mRefresh = 'Oppdater nå'; mCalSession = 'Kalibrer 5-timersgrensen fra /usage-%…'; mCalWeekly = 'Kalibrer ukegrensen fra /usage-%…'
        mExtraDirs = 'Ekstra Claude-mapper...'; askExtraDirs = 'Ekstra Claude-konfigmapper i tillegg til ~\.claude (CLAUDE_CONFIG_DIR), skilt med ;. Mapper som heter .claude-* finnes av seg selv. Tomt = ingen endring, - = fjern alle:'
        mNewAcct = 'Ny Claude-konto...'; askNewAcct = 'Navn på den nye kontoen (blir mappen .claude-<navn>, f.eks. jobb):'; newAcctDone = 'Opprettet {0}. Start snarveien "{1}" på skrivebordet og logg inn med /login. Widgeten viser da denne kontoen av seg selv.'; mShortcuts = 'Lag skrivebordssnarveier'; shortcutsDone = 'Lagde {0} snarvei(er) på skrivebordet: {1}. Hver åpner Claude Code for én konto, med kontoen i vindutittelen.'
        mSetSession = 'Angi 5-timersgrensen manuelt…'; mSetWeekly = 'Angi ukegrensen manuelt…'
        mTopmost = 'Alltid øverst'; mLanguage = 'Språk'; mClose = 'Lukk'
        tabNow = 'Nå'; tabHist = 'Historikk'; hDaily = 'Tokens per dag'; hToday = 'I dag per time'
        hModels = 'Modeller'; hProjects = 'Mest brukte prosjekter'; hTotal = 'Totalt {0} · snitt {1}/dag'
        hNoData = 'Ingen data for denne perioden ennå'; hSince = 'Historikk siden {0}'; noProject = 'Uten prosjekt'
        hTodayTotal = 'I dag {0} · mest brukt kl. {1:00}–{2:00}'
        cLabel = 'Ekstra kreditter: {0} av {1}'; cSub = '{0} igjen · nullstilles {1}'; cSubLocal = '{0} brukt · {1} igjen · nullstilles {2}'
        cOk = 'Innenfor abonnementet – ingen kreditter brukes nå.'; cOkEta = 'Innenfor abonnementet. Med dette tempoet nås 5-timersgrensen om ~{0} (kl. {1}).'
        cUsing = 'Bruker kreditter nå: ~{0} per time.'; cEmpty = ' Med dette tempoet er de brukt opp om ~{0} (kl. {1}).'
        cResetFirst = ' Økten nullstilles før det, om {0}.'; cOverIdle = 'Over grensen – nye meldinger trekker kreditter.'
        cStopped = 'Kredittgrensen er nådd – Claude stopper til {0} nullstilles.'
        cForecast = 'Prognose for perioden: {0}'; cSession = 'økten'; cWeek = 'ukegrensen'
        cTooHigh = 'Claude svarer fortsatt, så anslaget er for høyt. Registrer beløpet fra claude.ai (høyreklikk → Ekstra kreditter) og kalibrer grensene fra /usage.'
        weekFixed = 'Ukegrense: {0:0}%'; weekResets = ' · nullstilles {0}'; mWeekReset = 'Angi når ukegrensen nullstilles…'
        paceTitle = 'Tempo denne uken'
        paceAhead = 'Raskere enn jevnt tempo (+{0:0} %). Med dette tempoet er ukegrensen nådd {1}.'
        paceOk = 'Innenfor jevnt tempo ({0:+0;-0;0} %). Du kan bruke ~{1} per dag frem til {2}.'
        paceFull = 'Ukegrensen er nådd. Den nullstilles {0}.'
        paceTip = 'Grå stiplet: jevnt tempo frem til nullstilling · blå: ditt forbruk · stiplet: prognose med snittempoet ditt så langt'
        askWeekReset = 'Når nullstilles ukegrensen? Kopier fra /usage (f.eks. «Oct 9, 3pm») eller skriv dag og klokkeslett (f.eks. «tor 15:00»):'
        badTime = 'Klarte ikke å lese tidspunktet. Prøv for eksempel «tor 15:00» eller «09.10 15:00».'
        noClaude = 'Denne widgeten viser forbruk fra Claude Code (kommandolinjeverktøyet), ikke fra Claude-appen, og den logger inn via Claude Code. Claude Code ble ikke funnet på denne maskinen. For å bruke widgeten, installer det (PowerShell: irm https://claude.ai/install.ps1 | iex), åpne et nytt vindu og prøv igjen.'
        loginStart = 'Logger inn på Claude. Et nettleservindu skal åpne seg. Gjør det ikke det, kopier lenken som vises her og åpne den selv, og lim koden tilbake her. Du kan lukke dette vinduet når du er ferdig.'
        calHint = 'Grensene er ikke kalibrert, så kreditt-anslaget kan bli feil. Høyreklikk → Kalibrer fra /usage.'
        mCredit = 'Ekstra kreditter'; mCreditLimit = 'Angi kredittgrense (USD)…'; mCreditSpent = 'Angi brukte kreditter fra claude.ai…'; mCreditDay = 'Dag kredittene nullstilles…'
        askCreditLimit = 'Månedlig grense for ekstra kreditter i USD (0 skjuler seksjonen):'
        askCreditSpent = 'Kreditter brukt i denne perioden i USD, slik claude.ai viser (Innstillinger → Bruk):'
        askCreditDay = 'Dag i måneden kredittene nullstilles (1–28):'
        minimize = 'Minimer'; restore = 'Bruk i 5-timers økten · klikk for å åpne'
        more = '▸ Vis mer'; less = '▾ Vis mindre'
    }
    sv = @{
        title = 'Claude-användning'; session = '5-timmarssession: {0:0}%'; resets = ' · nollställs om {0}h {1:00}m'
        usedLeft = '{0} använt · {1} kvar'; week = 'Senaste 7 dagarna: {0:0}%'; updated = 'Uppdaterad {0} · högerklicka för alternativ'
        usedOver = '{0} använt · {1} över gränsen'; overHint = 'Över gränsen – du använder extra krediter, eller så är gränsen högre än inställt här. Kalibrera med /usage (högerklicka).'
        askCal_session = 'Kör /usage i Claude Code och ange procentsatsen som visas för 5-timmarsgränsen:'
        askCal_weekly = 'Kör /usage i Claude Code och ange procentsatsen som visas för veckogränsen:'
        askLimit_session = 'Tokengräns för 5-timmarsfönstret:'; askLimit_weekly = 'Tokengräns för veckofönstret:'
        updNew = 'Ny version tillgänglig – klicka för att uppdatera'; mUpdate = 'Uppdatera widgeten'; mRefresh = 'Uppdatera nu'; mCalSession = 'Kalibrera 5-timmarsgränsen från /usage-%…'; mCalWeekly = 'Kalibrera veckogränsen från /usage-%…'
        mExtraDirs = 'Extra Claude-mappar...'; askExtraDirs = 'Extra Claude-konfigmappar utöver ~\.claude (CLAUDE_CONFIG_DIR), åtskilda med ;. Mappar som heter .claude-* hittas av sig själva. Tomt = ingen ändring, - = ta bort alla:'
        mNewAcct = 'Nytt Claude-konto...'; askNewAcct = 'Namn på det nya kontot (blir mappen .claude-<namn>, t.ex. jobb):'; newAcctDone = 'Skapade {0}. Starta genvägen "{1}" på skrivbordet och logga in med /login. Widgeten visar då kontot av sig själv.'; mShortcuts = 'Skapa skrivbordsgenvägar'; shortcutsDone = 'Skapade {0} genväg(ar) på skrivbordet: {1}. Varje öppnar Claude Code för ett konto, med kontot i fönstertiteln.'
        mSetSession = 'Ange 5-timmarsgränsen manuellt…'; mSetWeekly = 'Ange veckogränsen manuellt…'
        mTopmost = 'Alltid överst'; mLanguage = 'Språk'; mClose = 'Stäng'
        tabNow = 'Nu'; tabHist = 'Historik'; hDaily = 'Tokens per dag'; hToday = 'I dag per timme'
        hModels = 'Modeller'; hProjects = 'Mest använda projekt'; hTotal = 'Totalt {0} · snitt {1}/dag'
        hNoData = 'Ingen data för perioden ännu'; hSince = 'Historik sedan {0}'; noProject = 'Inget projekt'
        hTodayTotal = 'I dag {0} · mest använt kl. {1:00}–{2:00}'
        cLabel = 'Extra krediter: {0} av {1}'; cSub = '{0} kvar · nollställs {1}'; cSubLocal = '{0} använt · {1} kvar · nollställs {2}'
        cOk = 'Inom abonnemanget – inga krediter används nu.'; cOkEta = 'Inom abonnemanget. I den här takten nås 5-timmarsgränsen om ~{0} (kl. {1}).'
        cUsing = 'Använder krediter nu: ~{0} per timme.'; cEmpty = ' I den här takten tar de slut om ~{0} (kl. {1}).'
        cResetFirst = ' Sessionen nollställs innan dess, om {0}.'; cOverIdle = 'Över gränsen – nya meddelanden drar krediter.'
        cStopped = 'Kreditgränsen är nådd – Claude stoppar tills {0} nollställs.'
        cForecast = 'Prognos för perioden: {0}'; cSession = 'sessionen'; cWeek = 'veckogränsen'
        cTooHigh = 'Claude svarar fortfarande, så uppskattningen är för hög. Ange beloppet från claude.ai (högerklicka → Extra krediter) och kalibrera gränserna från /usage.'
        weekFixed = 'Veckogräns: {0:0}%'; weekResets = ' · nollställs {0}'; mWeekReset = 'Ange när veckogränsen nollställs…'
        paceTitle = 'Takt denna vecka'
        paceAhead = 'Snabbare än jämn takt (+{0:0} %). I den här takten nås veckogränsen {1}.'
        paceOk = 'Inom jämn takt ({0:+0;-0;0} %). Du kan använda ~{1} per dag fram till {2}.'
        paceFull = 'Veckogränsen är nådd. Den nollställs {0}.'
        paceTip = 'Grå streckad: jämn takt fram till nollställning · blå: din användning · streckad: prognos med din genomsnittstakt hittills'
        askWeekReset = 'När nollställs veckogränsen? Kopiera från /usage (t.ex. "Oct 9, 3pm") eller skriv dag och tid (t.ex. "tor 15:00"):'
        badTime = 'Kunde inte läsa tiden. Prova till exempel "tor 15:00" eller "09.10 15:00".'
        noClaude = 'Den här widgeten visar användning från Claude Code (kommandoradsverktyget), inte från Claude-appen, och den loggar in via Claude Code. Claude Code hittades inte på den här datorn. Installera det för att använda widgeten (PowerShell: irm https://claude.ai/install.ps1 | iex), öppna ett nytt fönster och försök igen.'
        loginStart = 'Loggar in på Claude. Ett webbläsarfönster ska öppnas. Gör det inte det, kopiera länken som visas här och öppna den själv, och klistra in koden här. Du kan stänga det här fönstret när du är klar.'
        calHint = 'Gränserna är inte kalibrerade, så kreditberäkningen kan bli fel. Högerklicka → Kalibrera från /usage.'
        mCredit = 'Extra krediter'; mCreditLimit = 'Ange kreditgräns (USD)…'; mCreditSpent = 'Ange använda krediter från claude.ai…'; mCreditDay = 'Dag krediterna nollställs…'
        askCreditLimit = 'Månadsgräns för extra krediter i USD (0 döljer avsnittet):'
        askCreditSpent = 'Krediter använda under perioden i USD, som claude.ai visar (Inställningar → Användning):'
        askCreditDay = 'Dag i månaden krediterna nollställs (1–28):'
        minimize = 'Minimera'; restore = 'Användning i 5-timmarssessionen · klicka för att öppna'
        more = '▸ Visa mer'; less = '▾ Visa mindre'
    }
    da = @{
        title = 'Claude-forbrug'; session = '5-timers session: {0:0}%'; resets = ' · nulstilles om {0}t {1:00}m'
        usedLeft = '{0} brugt · {1} tilbage'; week = 'Seneste 7 dage: {0:0}%'; updated = 'Opdateret {0} · højreklik for indstillinger'
        usedOver = '{0} brugt · {1} over grænsen'; overHint = 'Over grænsen – du bruger ekstra kreditter, eller grænsen er højere end indstillet her. Kalibrér med /usage (højreklik).'
        askCal_session = 'Kør /usage i Claude Code, og indtast den procent, der vises for 5-timersgrænsen:'
        askCal_weekly = 'Kør /usage i Claude Code, og indtast den procent, der vises for ugegrænsen:'
        askLimit_session = 'Tokengrænse for 5-timersvinduet:'; askLimit_weekly = 'Tokengrænse for ugevinduet:'
        updNew = 'Ny version tilgængelig – klik for at opdatere'; mUpdate = 'Opdater widgetten'; mRefresh = 'Opdater nu'; mCalSession = 'Kalibrer 5-timersgrænsen fra /usage-%…'; mCalWeekly = 'Kalibrer ugegrænsen fra /usage-%…'
        mExtraDirs = 'Ekstra Claude-mapper...'; askExtraDirs = 'Ekstra Claude-konfigmapper ud over ~\.claude (CLAUDE_CONFIG_DIR), adskilt med ;. Mapper der hedder .claude-* findes af sig selv. Tomt = ingen ændring, - = fjern alle:'
        mNewAcct = 'Ny Claude-konto...'; askNewAcct = 'Navn på den nye konto (bliver mappen .claude-<navn>, f.eks. job):'; newAcctDone = 'Oprettede {0}. Start genvejen "{1}" på skrivebordet og log ind med /login. Widgeten viser så kontoen af sig selv.'; mShortcuts = 'Lav skrivebordsgenveje'; shortcutsDone = 'Lavede {0} genvej(e) på skrivebordet: {1}. Hver åbner Claude Code for én konto, med kontoen i vinduestitlen.'
        mSetSession = 'Angiv 5-timersgrænsen manuelt…'; mSetWeekly = 'Angiv ugegrænsen manuelt…'
        mTopmost = 'Altid øverst'; mLanguage = 'Sprog'; mClose = 'Luk'
        tabNow = 'Nu'; tabHist = 'Historik'; hDaily = 'Tokens pr. dag'; hToday = 'I dag pr. time'
        hModels = 'Modeller'; hProjects = 'Mest brugte projekter'; hTotal = 'I alt {0} · gns. {1}/dag'
        hNoData = 'Ingen data for perioden endnu'; hSince = 'Historik siden {0}'; noProject = 'Intet projekt'
        hTodayTotal = 'I dag {0} · mest brugt kl. {1:00}–{2:00}'
        cLabel = 'Ekstra kreditter: {0} af {1}'; cSub = '{0} tilbage · nulstilles {1}'; cSubLocal = '{0} brugt · {1} tilbage · nulstilles {2}'
        cOk = 'Inden for abonnementet – ingen kreditter bruges nu.'; cOkEta = 'Inden for abonnementet. I dette tempo nås 5-timersgrænsen om ~{0} (kl. {1}).'
        cUsing = 'Bruger kreditter nu: ~{0} i timen.'; cEmpty = ' I dette tempo er de brugt op om ~{0} (kl. {1}).'
        cResetFirst = ' Sessionen nulstilles før, om {0}.'; cOverIdle = 'Over grænsen – nye beskeder trækker kreditter.'
        cStopped = 'Kreditgrænsen er nået – Claude stopper, til {0} nulstilles.'
        cForecast = 'Prognose for perioden: {0}'; cSession = 'sessionen'; cWeek = 'ugegrænsen'
        cTooHigh = 'Claude svarer stadig, så overslaget er for højt. Angiv beløbet fra claude.ai (højreklik → Ekstra kreditter) og kalibrér grænserne fra /usage.'
        weekFixed = 'Ugegrænse: {0:0}%'; weekResets = ' · nulstilles {0}'; mWeekReset = 'Angiv hvornår ugegrænsen nulstilles…'
        paceTitle = 'Tempo denne uge'
        paceAhead = 'Hurtigere end jævnt tempo (+{0:0} %). I dette tempo nås ugegrænsen {1}.'
        paceOk = 'Inden for jævnt tempo ({0:+0;-0;0} %). Du kan bruge ~{1} pr. dag frem til {2}.'
        paceFull = 'Ugegrænsen er nået. Den nulstilles {0}.'
        paceTip = 'Grå stiplet: jævnt tempo frem til nulstilling · blå: dit forbrug · stiplet: prognose med dit gennemsnitstempo indtil nu'
        askWeekReset = 'Hvornår nulstilles ugegrænsen? Kopiér fra /usage (f.eks. "Oct 9, 3pm") eller skriv dag og klokkeslæt (f.eks. "tor 15:00"):'
        badTime = 'Kunne ikke læse tidspunktet. Prøv f.eks. "tor 15:00" eller "09.10 15:00".'
        noClaude = 'Denne widget viser forbrug fra Claude Code (kommandolinjeværktøjet), ikke fra Claude-appen, og den logger ind via Claude Code. Claude Code blev ikke fundet på denne computer. Installer det for at bruge widgetten (PowerShell: irm https://claude.ai/install.ps1 | iex), åbn et nyt vindue og prøv igen.'
        loginStart = 'Logger ind på Claude. Et browservindue skal åbne sig. Gør det ikke det, kopier linket der vises her og åbn det selv, og indsæt koden her. Du kan lukke dette vindue, når du er færdig.'
        calHint = 'Grænserne er ikke kalibreret, så kreditoverslaget kan være forkert. Højreklik → Kalibrér fra /usage.'
        mCredit = 'Ekstra kreditter'; mCreditLimit = 'Angiv kreditgrænse (USD)…'; mCreditSpent = 'Angiv brugte kreditter fra claude.ai…'; mCreditDay = 'Dag kreditterne nulstilles…'
        askCreditLimit = 'Månedlig grænse for ekstra kreditter i USD (0 skjuler afsnittet):'
        askCreditSpent = 'Kreditter brugt i perioden i USD, som claude.ai viser (Indstillinger → Forbrug):'
        askCreditDay = 'Dag i måneden kreditterne nulstilles (1–28):'
        minimize = 'Minimér'; restore = 'Forbrug i 5-timerssessionen · klik for at åbne'
        more = '▸ Vis mere'; less = '▾ Vis mindre'
    }
}
$langNames = [ordered]@{ en = 'English'; no = 'Norsk'; sv = 'Svenska'; da = 'Dansk' }
function T($key) { $s = $strings[$cfg.language]; if (-not $s) { $s = $strings.en }; $s[$key] }

# --- Reading the logs -------------------------------------------------------
# Parsed entries are cached per file and only re-read when the file changes.
$script:fileCache = @{}
# Sessions started outside a project (Windows folder, home folder, drive root) are grouped as '~' = "No project"
$noProject = '~'
function Get-ProjectName($cwd) {
    $p = $cwd.TrimEnd('\', '/')
    if ($p -match '^[A-Za-z]:$' -or $p -eq $env:USERPROFILE.TrimEnd('\') -or
        $p -eq $env:windir -or $p.StartsWith("$env:windir\", [StringComparison]::OrdinalIgnoreCase)) { return $noProject }
    Split-Path $p -Leaf
}
# API list prices in USD per million tokens: input, output, cache read. Extra usage on a
# subscription is billed at these rates. Cache writes cost 1.25x input (5 min) or 2x input (1 hour).
$prices = @(
    @('fable|mythos', 10, 50, 0.25), @('opus-5-5', 4, 20, 0.20), @('opus', 5, 25, 0.50),
    @('sonnet-5', 2, 10, 0.20), @('sonnet', 3, 15, 0.30), @('haiku', 1, 5, 0.10)
)
function Get-Cost($model, $u) {
    $p = $prices[1]; foreach ($row in $prices) { if ($model -match $row[0]) { $p = $row; break } }
    $w1h = [double]$u.cache_creation.ephemeral_1h_input_tokens; $w5 = [double]$u.cache_creation_input_tokens - $w1h
    ([double]$u.input_tokens * $p[1] + [double]$u.output_tokens * $p[2] + [double]$u.cache_read_input_tokens * $p[3] + $w5 * $p[1] * 1.25 + $w1h * $p[1] * 2) / 1e6
}
function Read-LogFile($f) {
    $list = New-Object System.Collections.Generic.List[object]
    try {
        foreach ($line in [IO.File]::ReadLines($f.FullName)) {
            if ($line -notmatch '"usage"') { continue }
            try { $o = $line | ConvertFrom-Json } catch { continue }
            $u = $o.message.usage; if (-not $u -or -not $o.timestamp) { continue }
            $n = [int64]$u.input_tokens + [int64]$u.output_tokens + [int64]$u.cache_creation_input_tokens
            if ($n -le 0) { continue }
            $proj = if ($o.cwd) { Get-ProjectName $o.cwd } else { $f.Directory.Name }
            $model = if ($o.message.model) { [string]$o.message.model } else { 'unknown' }
            $list.Add([pscustomobject]@{
                id = $o.message.id; a = $null; o = $null; n = $n; model = $model; project = $proj; cost = (Get-Cost $model $u)
                t = [datetime]::Parse($o.timestamp, $null, 'RoundtripKind').ToUniversalTime()
            })
        }
    } catch {}
    , $list
}
# --- Several Claude Code accounts at the same time -------------------------------------------------------------
# Each extra account runs in its own config folder (CLAUDE_CONFIG_DIR, e.g. %USERPROFILE%\.claude-work), with its own logs and sign-in.
# Folders named .claude-* in the profile that hold a .claude.json are found by themselves; others can be added from the menu.
$script:dirCache = @{ at = [datetime]::MinValue; dirs = @() }
$script:acctCache = @{}
function Get-ExtraDirs {
    if (((Get-Date) - $script:dirCache.at).TotalSeconds -lt 20) { return $script:dirCache.dirs }
    $set = New-Object System.Collections.Generic.List[string]
    foreach ($d in @($cfg.extraDirs)) { if ($d -and (Test-Path -LiteralPath $d) -and -not $set.Contains([string]$d)) { $set.Add([string]$d) } }
    foreach ($d in @(Get-ChildItem -LiteralPath $env:USERPROFILE -Directory -Filter '.claude-*' -Force -ErrorAction SilentlyContinue)) {
        if ((Test-Path -LiteralPath (Join-Path $d.FullName '.claude.json')) -and -not $set.Contains($d.FullName)) { $set.Add($d.FullName) }
    }
    $script:dirCache = @{ at = (Get-Date); dirs = @($set) }
    $script:dirCache.dirs
}
# The account signed in to Claude Code in a config folder (read from its own .claude.json), or a placeholder named after the folder
function Get-DirAccount($d) {
    $c = $script:acctCache[$d]
    if ($c -and ((Get-Date) - $c.at).TotalSeconds -lt 20) { return $c.a }
    $a = $null
    try {
        # Not ConvertFrom-Json: the file can hold keys that differ only by case, which PowerShell 5.1 rejects
        if ((Get-Content -LiteralPath (Join-Path $d '.claude.json') -Raw -ErrorAction Stop) -match '"oauthAccount"\s*:\s*\{[^}]*?"emailAddress"\s*:\s*"([^"]+)"') { $a = ($matches[1].ToLower() -replace '[^a-z0-9@._-]', '_') }
    } catch {}
    if (-not $a) { $a = 'ukjent@' + ((Split-Path $d -Leaf) -replace '[^A-Za-z0-9._-]', '_') }
    $script:acctCache[$d] = @{ at = (Get-Date); a = $a }
    $a
}
function Get-ExtraAccounts { @(Get-ExtraDirs | ForEach-Object { Get-DirAccount $_ }) }
# --- Desktop shortcuts: one per Claude account, named after its config folder, so it is clear which account you start ----------
# The shortcut opens a terminal with CLAUDE_CONFIG_DIR set to that account's folder (or cleared for the standard account),
# puts the account in the window title and starts Claude Code there.
function Get-FolderLabel($d) { if ($d) { ((Split-Path $d -Leaf) -replace '^\.claude-?', '') } else { 'standard' } }
function New-AccountShortcut($d) {
    $claude = Find-Claude; if (-not $claude) { return $null }
    $label = Get-FolderLabel $d
    if (-not $label) { $label = 'standard' }
    $acc = if ($d) { Get-DirAccount $d } else { Get-SignedIn }
    $title = 'Claude - ' + $label + $(if ($acc -and $acc -notlike 'ukjent@*') { ' (' + $acc + ')' } else { '' })
    $cmd = $(if ($d) { "`$env:CLAUDE_CONFIG_DIR='" + $d.Replace("'", "''") + "'; " } else { 'Remove-Item Env:CLAUDE_CONFIG_DIR -ErrorAction SilentlyContinue; ' })
    $cmd += "`$Host.UI.RawUI.WindowTitle='" + $title.Replace("'", "''") + "'; & '" + $claude.Replace("'", "''") + "'"
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) ('Claude - ' + $label + '.lnk')
    $sh = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
    $sh.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $sh.Arguments = '-NoExit -NoProfile -ExecutionPolicy Bypass -Command "' + $cmd + '"'
    $sh.WorkingDirectory = $env:USERPROFILE
    $sh.Description = $title
    if ($claude -like '*.exe') { $sh.IconLocation = $claude + ',0' }
    $sh.Save()
    $lnk
}
function New-AllShortcuts {
    $made = @()
    foreach ($d in @($null) + @(Get-ExtraDirs)) { try { $l = New-AccountShortcut $d; if ($l) { $made += $l } } catch {} }
    $made
}
# A new account: its own config folder (with the same status line, so the widget gets its exact figures) and a shortcut
function New-AccountFolder($name) {
    $n = ($name.ToLower() -replace '[^a-z0-9_-]', '')
    if (-not $n) { return $null }
    $d = Join-Path $env:USERPROFILE ('.claude-' + $n)
    New-Item -ItemType Directory -Path $d -Force | Out-Null
    $sj = Join-Path $d 'settings.json'
    if (-not (Test-Path $sj)) {
        $sl = ((Join-Path $dir 'statusline.ps1') -replace '\\', '/')
        $o = [ordered]@{ statusLine = [ordered]@{ type = 'command'; command = ('powershell -NoProfile -ExecutionPolicy Bypass -File "' + $sl + '"') } }
        $o | ConvertTo-Json -Depth 5 | Set-Content $sj -Encoding UTF8
    }
    $script:dirCache.at = [datetime]::MinValue
    [void](New-AccountShortcut $d)
    $d
}
function Update-Data {
    $live = @{}
    $roots = @(@{ path = $logRoot; owner = $null })
    foreach ($d in (Get-ExtraDirs)) { $roots += @{ path = (Join-Path $d 'projects'); owner = (Get-DirAccount $d) } }
    foreach ($r in $roots) {
        foreach ($f in Get-ChildItem -LiteralPath $r.path -Recurse -Filter *.jsonl -ErrorAction SilentlyContinue) {
            $live[$f.FullName] = 1
            $stamp = "$($f.LastWriteTimeUtc.Ticks)-$($f.Length)-$($r.owner)"
            $c = $script:fileCache[$f.FullName]
            if (-not $c -or $c.stamp -ne $stamp) {
                $items = Read-LogFile $f
                if ($r.owner) { foreach ($i in $items) { $i.a = $r.owner } }
                $script:fileCache[$f.FullName] = @{ stamp = $stamp; items = $items }
            }
        }
    }
    foreach ($k in @($script:fileCache.Keys)) { if (-not $live[$k]) { $script:fileCache.Remove($k) } }
    $seen = @{}; $all = New-Object System.Collections.Generic.List[object]
    foreach ($c in $script:fileCache.Values) {
        foreach ($i in $c.items) {
            if ($i.id) { if ($seen[$i.id]) { continue }; $seen[$i.id] = 1 }
            $all.Add($i)
        }
    }
    @($all | Sort-Object t)
}

# Anthropic resets the weekly limit at a fixed time every 7 days (shown by /usage). When the user
# has entered that time, weeks run from that anchor; otherwise the last 7 days are used.
function Get-WeekAnchor {
    if (-not $cfg.weeklyReset) { return $null }
    try { [datetime]::Parse($cfg.weeklyReset, $inv, 'RoundtripKind').ToUniversalTime() } catch { $null }
}
function Get-WeekStart($t, $anchor) { $anchor.AddDays(7 * [math]::Floor(($t - $anchor).TotalDays / 7)) }
# Reads a reset time as /usage shows it ("Oct 9, 3pm"), as day and time ("tor 15:00") or as a date ("09.10 15:00").
# Returns local time, or $null.
function ConvertFrom-ResetText($text) {
    $x = ($text -replace '\(.*?\)', '' -replace '(?i)resets?|kl\.?', '').Trim().ToLower()
    $now = Get-Date
    $months = 'jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'
    if ($x -match '([a-z]{3})[a-z]*\.?\s+(\d{1,2}),?\s+(?:at\s+)?(\d{1,2})(?::(\d{2}))?\s*(am|pm)?') {
        $mo = [array]::IndexOf($months, $matches[1]) + 1
        if ($mo -gt 0) {
            $h = [int]$matches[3]; if ($matches[5] -eq 'pm' -and $h -lt 12) { $h += 12 }; if ($matches[5] -eq 'am' -and $h -eq 12) { $h = 0 }
            $d = Get-Date -Year $now.Year -Month $mo -Day ([int]$matches[2]) -Hour $h -Minute ([int]$matches[4]) -Second 0 -Millisecond 0
            if ($d -lt $now.AddDays(-180)) { $d = $d.AddYears(1) }
            return $d
        }
    }
    if ($x -match '^(\d{1,2})[./](\d{1,2})(?:[./](\d{2,4}))?\s+(\d{1,2})[:.](\d{2})') {
        $y = if ($matches[3]) { [int]$matches[3] } else { $now.Year }; if ($y -lt 100) { $y += 2000 }
        return Get-Date -Year $y -Month ([int]$matches[2]) -Day ([int]$matches[1]) -Hour ([int]$matches[4]) -Minute ([int]$matches[5]) -Second 0 -Millisecond 0
    }
    $days = @{ mon = 1; man = 1; mån = 1; tue = 2; tir = 2; tis = 2; wed = 3; ons = 3; thu = 4; tor = 4; fri = 5; fre = 5; sat = 6; lør = 6; lör = 6; sun = 0; søn = 0; sön = 0 }
    if ($x -match '^(\p{L}{3})\p{L}*\.?\s+(\d{1,2})(?:[:.](\d{2}))?\s*(am|pm)?') {
        $dow = $days[$matches[1]]
        if ($null -ne $dow) {
            $h = [int]$matches[2]; if ($matches[4] -eq 'pm' -and $h -lt 12) { $h += 12 }; if ($matches[4] -eq 'am' -and $h -eq 12) { $h = 0 }
            $d = $now.Date.AddHours($h).AddMinutes([int]$matches[3])
            while ([int]$d.DayOfWeek -ne $dow -or $d -le $now) { $d = $d.AddDays(1) }
            return $d
        }
    }
    $null
}
# The status line script (statusline.ps1) saves the exact usage Claude Code reports - the same
# figures as /usage - to live.json. When present, the widget uses Claude's own windows and
# recalibrates the limits from them, so no manual calibration is needed.
function Get-LivePath { if ($script:acct) { Join-Path $dir "live-$($script:acct).json" } else { Join-Path $dir 'live.json' } }
function Get-Live {
    $livePath = Get-LivePath
    if (-not (Test-Path $livePath)) { return $null }
    try { $l = Get-Content $livePath -Raw | ConvertFrom-Json } catch { return $null }
    $o = @{ at = [datetime]::Parse($l.at, $inv, 'RoundtripKind').ToUniversalTime() }
    foreach ($k in 'five_hour', 'seven_day') {
        if ($l.$k) { $o[$k] = @{ pct = [double]$l.$k.pct; reset = [DateTimeOffset]::FromUnixTimeSeconds([int64]$l.$k.resets_at).UtcDateTime } }
    }
    $o
}
# statusline.ps1 also logs each new weekly percentage to live-log.csv (time,pct,reset), for the pace chart
function Get-LiveLog($reset) {
    $liveLogPath = if ($script:acct) { Join-Path $dir "live-log-$($script:acct).csv" } else { Join-Path $dir 'live-log.csv' }
    if (-not (Test-Path $liveLogPath)) { return @() }
    foreach ($line in Get-Content $liveLogPath) {
        $f = $line.Split(','); if ($f.Count -lt 3) { continue }
        try {
            if ([math]::Abs(([DateTimeOffset]::FromUnixTimeSeconds([int64]$f[2]).UtcDateTime - $reset).TotalHours) -gt 1) { continue }
            [pscustomobject]@{ t = [DateTimeOffset]::FromUnixTimeSeconds([int64]$f[0]).UtcDateTime; pct = [double]::Parse($f[1], $inv) }
        } catch {}
    }
}
function Get-Tokens($items, $from, $to) { $sum = [int64]0; foreach ($i in $items) { if ($i.t -ge $from -and $i.t -le $to) { $sum += $i.n } }; $sum }
# Limit = tokens Claude had seen when it reported the percentage. Small percentages are too coarse,
# and Claude reports at most 100 %, so at 100 % the real usage may be higher and the last limit is kept.
function Set-LiveLimit($which, $tokens, $pct) {
    if ($pct -lt 3 -or $pct -ge 99.5 -or $tokens -le 0) { return $false }
    $new = [int64]($tokens * 100 / $pct); $old = [double]$cfg["$($which)Limit"]
    if ([math]::Abs($new - $old) / [math]::Max(1, $old) -gt 0.01) { $cfg["$($which)Limit"] = $new; $script:cfgDirty = $true }
    $true
}
function Get-Usage($all) {
    $now = (Get-Date).ToUniversalTime()
    $recent = @($all | Where-Object { $_.t -ge $now.AddDays(-7) })
    $live = Get-Live; $sPct = $null; $wPct = $null
    $f = if ($live) { $live.five_hour }
    if ($f -and $f.reset -gt $now) {
        $wStart = $f.reset.AddHours(-5); $reset = $f.reset
        $wTok = Get-Tokens $recent $wStart $now
        [void](Set-LiveLimit 'session' (Get-Tokens $recent $wStart $live.at) $f.pct)
        # Claude's own figure, plus what was used after Claude Code last reported it
        $sPct = $f.pct + 100 * (Get-Tokens $recent $live.at.AddTicks(1) $now) / [double]$cfg.sessionLimit
    } else {
        # 5-hour windows start at the first message after the previous window ended
        $wStart = $null; $wTok = 0
        foreach ($i in $recent) {
            if (-not $wStart -or $i.t -ge $wStart.AddHours(5)) { $wStart = $i.t; $wTok = 0 }
            $wTok += $i.n
        }
        if (-not $wStart -or $now -ge $wStart.AddHours(5)) { $wTok = 0; $reset = $null } else { $reset = $wStart.AddHours(5) }
    }
    $sv = if ($live) { $live.seven_day }
    if ($sv -and $sv.reset -gt $now) {
        $iso = $sv.reset.ToString('o')
        if ($cfg.weeklyReset -ne $iso) { $cfg.weeklyReset = $iso; $script:cfgDirty = $true }
        [void](Set-LiveLimit 'weekly' (Get-Tokens $recent $sv.reset.AddDays(-7) $live.at) $sv.pct)
        $wPct = $sv.pct + 100 * (Get-Tokens $recent $live.at.AddTicks(1) $now) / [double]$cfg.weeklyLimit
    }
    if ($script:cfgDirty) { Save-Config; $script:cfgDirty = $false }
    $anchor = Get-WeekAnchor; $weekReset = $null; $weekItems = $recent
    if ($anchor) {
        $ws = Get-WeekStart $now $anchor; $weekReset = $ws.AddDays(7)
        $weekItems = @($recent | Where-Object { $_.t -ge $ws })
    }
    $week = ($weekItems | Measure-Object n -Sum).Sum; if (-not $week) { $week = 0 }
    # Tokens used in the current window during the last hour, for the "limit reached in ..." forecast
    $hourTok = 0; if ($reset) { foreach ($i in $recent) { if ($i.t -ge $wStart -and $i.t -ge $now.AddHours(-1)) { $hourTok += $i.n } } }
    [pscustomobject]@{ session = $wTok; reset = $reset; week = $week; weekReset = $weekReset; hourTok = $hourTok; sPct = $sPct; wPct = $wPct; liveAt = $(if ($live) { $live.at }) }
}

# --- Extra credits ----------------------------------------------------------
# Messages sent while the 5-hour window or the last 7 days are already over the limit are
# paid from extra credits. Their cost is estimated from the API prices above. If the user
# enters the amount claude.ai shows, that amount replaces the estimate up to that moment.
function Get-CreditPeriod {
    $now = Get-Date; $d = [math]::Max(1, [math]::Min(28, [int]$cfg.creditResetDay))
    $start = (Get-Date -Year $now.Year -Month $now.Month -Day $d).Date
    if ($start -gt $now) { $start = $start.AddMonths(-1) }
    @{ start = $start; end = $start.AddMonths(1) }
}
function Get-Credit($all) {
    $per = Get-CreditPeriod
    $startU = $per.start.ToUniversalTime(); $nowU = (Get-Date).ToUniversalTime()
    $baseAt = $null
    if ($cfg.creditBaseAt) { $baseAt = [datetime]::Parse($cfg.creditBaseAt, $inv, 'RoundtripKind').ToUniversalTime(); if ($baseAt -lt $startU) { $baseAt = $null } }
    $items = @($all | Where-Object { $_.t -ge $startU.AddDays(-7) })
    $wStart = $null; $wTok = 0; $weekTok = 0; $q = 0; $lastHour = 0.0; $anchor = Get-WeekAnchor; $curWeek = $null
    $spent = if ($baseAt) { [double]$cfg.creditBase } else { 0.0 }
    # Claude stops once the credit limit is reached. Messages over the limit after the estimate
    # has passed it prove the estimate is too high (usually because the limits are not calibrated).
    $crossed = $spent -ge [double]$cfg.creditLimit; $afterCap = 0
    foreach ($i in $items) {
        if (-not $wStart -or $i.t -ge $wStart.AddHours(5)) { $wStart = $i.t; $wTok = 0 }
        if ($anchor) { $ws = Get-WeekStart $i.t $anchor; if ($ws -ne $curWeek) { $curWeek = $ws; $weekTok = 0 } }
        else { while ($items[$q].t -lt $i.t.AddDays(-7)) { $weekTok -= $items[$q].n; $q++ } }
        $extra = $wTok -ge $cfg.sessionLimit -or $weekTok -ge $cfg.weeklyLimit
        $wTok += $i.n; $weekTok += $i.n
        if (-not $extra -or $i.t -lt $startU) { continue }
        if ($i.t -ge $nowU.AddHours(-1)) { $lastHour += $i.cost }
        if ($baseAt -and $i.t -le $baseAt) { continue }
        if ($crossed) { $afterCap++ }
        $spent += $i.cost
        if ($spent -ge [double]$cfg.creditLimit) { $crossed = $true }
    }
    $elapsed = ((Get-Date) - $per.start).TotalDays; $length = ($per.end - $per.start).TotalDays
    $forecast = if ($elapsed -ge 1) { $spent * $length / $elapsed } else { $spent }
    [pscustomobject]@{ spent = $spent; perHour = $lastHour; forecast = $forecast; end = $per.end; estimated = -not $baseAt; tooHigh = $afterCap -ge 3 }
}

# Exchange rates from Norges Bank, fetched once a day. The download runs as a .NET task and
# Refresh (on the UI thread) picks up the result, so no PowerShell code runs on a worker thread.
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$script:fxTask = $null; $script:http = $null
$localCurrency = @{ no = 'NOK'; sv = 'SEK'; da = 'DKK' }
function Update-Fx {
    $today = (Get-Date).ToString('yyyy-MM-dd', $inv)
    if ($script:fxTask -and $script:fxTask.IsCompleted) {
        try {
            $r = $script:fxTask.Result | ConvertFrom-Json; $st = $r.data.structure
            $dims = @($st.dimensions.series); $pos = [array]::IndexOf(@($dims | ForEach-Object { $_.id }), 'BASE_CUR')
            $curs = @($dims[$pos].values | ForEach-Object { $_.id })
            $multIdx = [array]::IndexOf(@($st.attributes.series | ForEach-Object { $_.id }), 'UNIT_MULT')
            $nok = @{ NOK = 1.0 }
            foreach ($p in $r.data.dataSets[0].series.psobject.Properties) {
                $obs = @($p.Value.observations.psobject.Properties | Sort-Object { [int]$_.Name })[-1].Value
                $mult = 0; if ($multIdx -ge 0 -and $null -ne $p.Value.attributes[$multIdx]) { $mult = [int]$st.attributes.series[$multIdx].values[$p.Value.attributes[$multIdx]].id }
                $nok[$curs[[int]($p.Name -split ':')[$pos]]] = [double]::Parse($obs[0], $inv) / [math]::Pow(10, $mult)
            }
            # Local currency per USD
            $cfg.fx = [pscustomobject]@{ NOK = $nok.USD; SEK = $nok.USD / $nok.SEK; DKK = $nok.USD / $nok.DKK }
            $cfg.fxDate = $today; Save-Config
        } catch {}
        $script:fxTask = $null
    }
    if (-not $script:fxTask -and $cfg.fxDate -ne $today -and $localCurrency[$cfg.language]) {
        if (-not $script:http) { $script:http = New-Object Net.Http.HttpClient; $script:http.Timeout = [TimeSpan]::FromSeconds(15) }
        $script:fxTask = $script:http.GetStringAsync('https://data.norges-bank.no/api/data/EXR/B.USD+SEK+DKK.NOK.SP?format=sdmx-json&lastNObservations=1')
    }
}
function Usd([double]$v) { '$' + $v.ToString('0.00', [Globalization.CultureInfo]::CurrentCulture) }
function Local([double]$v) {
    $c = $localCurrency[$cfg.language]; if (-not $c -or -not $cfg.fx -or -not $cfg.fx.$c) { return $null }
    '{0:N0} kr' -f ($v * $cfg.fx.$c)
}
function Duration([double]$minutes) {
    $m = [int][math]::Max(1, $minutes); $h = if ($cfg.language -in 'no', 'da') { 't' } else { 'h' }
    if ($m -ge 60) { '{0}{1} {2:00}m' -f [math]::Floor($m / 60), $h, ($m % 60) } else { "${m}m" }
}

# Time left for the weekly limit: more than a day shows only whole days (3d), otherwise 1d 0h 0m / 4h 12m / 9m
function DurationLong([double]$minutes) {
    $m = [int][math]::Max(1, $minutes); $h = if ($cfg.language -in 'no', 'da') { 't' } else { 'h' }
    $d = [math]::Floor($m / 1440); $hh = [math]::Floor(($m % 1440) / 60); $mm = $m % 60
    if ($m -gt 1440) { "${d}d" } elseif ($d -gt 0) { "${d}d ${hh}${h} ${mm}m" } elseif ($hh -gt 0) { "${hh}${h} ${mm}m" } else { "${mm}m" }
}

# --- History ----------------------------------------------------------------
# Claude Code deletes old logs (30 days by default), so daily totals are kept in
# history.json. A day is only overwritten when the logs show more usage for it.
function ConvertTo-Counts($o) { $h = @{}; if ($o) { $o.psobject.Properties | ForEach-Object { $h[$_.Name] = [int64]$_.Value } }; $h }
$script:history = @{}
function Get-HistPath { if ($script:acct) { Join-Path $dir "history-$($script:acct).json" } else { Join-Path $dir 'history.json' } }
function Load-History {
    $script:history = @{}
    $path = Get-HistPath
    # The first account inherits the history from before accounts were tracked
    if (-not (Test-Path $path) -and $script:acct -and $script:timeline.Count -and $script:timeline[0].a -eq $script:acct) { $path = Join-Path $dir 'history.json' }
    if (-not (Test-Path $path)) { return }
    try {
        (Get-Content $path -Raw | ConvertFrom-Json).days.psobject.Properties | ForEach-Object {
            $v = $_.Value
            $hours = if ($v.hours.value) { $v.hours.value } else { $v.hours }
            $projects = ConvertTo-Counts $v.projects
            # Older versions stored the Windows folder name itself
            foreach ($old in 'system32', 'SysWOW64') {
                if ($projects.ContainsKey($old)) { $projects[$noProject] = [int64]$projects[$noProject] + $projects[$old]; $projects.Remove($old) }
            }
            $script:history[$_.Name] = @{ total = [int64]$v.total; hours = [int64[]]@($hours); models = (ConvertTo-Counts $v.models); projects = $projects }
        }
    } catch {}
}

# --- Accounts ---------------------------------------------------------------
# statusline.ps1 appends "time,account" to accounts.csv whenever the signed-in account changes. Each account
# gets its own live figures, weekly log, history and limits, and every log line is counted for the account that
# was signed in at that time (the Claude Code logs themselves are shared). Without accounts.csv nothing changes.
$accPath = Join-Path $dir 'accounts.csv'
$script:acct = $null; $script:signed = $null; $script:timeline = @(); $script:activity = @{}
$script:limits = @{}
if ($cfg.limits) { $cfg.limits.psobject.Properties | ForEach-Object { $script:limits[$_.Name] = $_.Value } }
function Read-Timeline {
    $tl = New-Object System.Collections.Generic.List[object]
    if (Test-Path $accPath) {
        foreach ($l in Get-Content $accPath) {
            $f = $l.Split(',')
            if ($f.Count -ge 2) { try { $tl.Add([pscustomobject]@{ t = [DateTimeOffset]::FromUnixTimeSeconds([int64]$f[0]).UtcDateTime; a = $f[1].Trim() }) } catch {} }
        }
    }
    , $tl.ToArray()
}
function Get-AccountNames { @(@($script:timeline | ForEach-Object { $_.a }) + @(Get-ExtraAccounts) | Where-Object { $_ } | Select-Object -Unique) }
# Is Claude Code using this account right now? (the account signed in to ~\.claude, or one signed in to an extra config folder)
function Test-InUse($n) { [bool]($n -and ($n -eq $script:signed -or (@(Get-ExtraAccounts) -contains $n))) }
function Switch-Account($new) {
    if ($script:acct) { $script:limits[$script:acct] = @{ sessionLimit = $cfg.sessionLimit; weeklyLimit = $cfg.weeklyLimit; weeklyReset = $cfg.weeklyReset } }
    $l = $script:limits[$new]
    if ($l) { $cfg.sessionLimit = $l.sessionLimit; $cfg.weeklyLimit = $l.weeklyLimit; $cfg.weeklyReset = $l.weeklyReset }
    elseif ($script:acct) { $cfg.sessionLimit = 1000000; $cfg.weeklyLimit = 15000000; $cfg.weeklyReset = $null }  # a new account is calibrated from its own /usage figures
    $script:acct = $new
    $cfg.limits = $script:limits
    Load-History; Save-Config
}
# The signed-in account is read from Claude Code's own file, so a new login shows up here at once (not only after the next reply).
function Get-SignedIn {
    try {
        $p = Join-Path $env:USERPROFILE '.claude.json'
        if ($env:CLAUDE_CONFIG_DIR -and (Test-Path (Join-Path $env:CLAUDE_CONFIG_DIR '.claude.json'))) { $p = Join-Path $env:CLAUDE_CONFIG_DIR '.claude.json' }
        # Not ConvertFrom-Json: the file can hold keys that differ only by case, which PowerShell 5.1 rejects
        if ((Get-Content $p -Raw) -match '"oauthAccount"\s*:\s*\{[^}]*?"emailAddress"\s*:\s*"([^"]+)"') { return ($matches[1].ToLower() -replace '[^a-z0-9@._-]', '_') }
    } catch {}
    $null
}
function Sync-SignedIn {
    $a = Get-SignedIn; if (-not $a) { return }
    $last = if (Test-Path $accPath) { @(Get-Content $accPath -Tail 1)[0] }
    if ($last -and $last.Split(',')[1] -eq $a) { return }
    $t = if ($last) { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() } else { 0 }
    try { Add-Content $accPath ('{0},{1}' -f $t, $a) -Encoding ASCII } catch {}
}
# Opens Claude Code's login in a terminal (the browser opens from there). With an email the login page is pre-filled.
# The sign-in runs "claude auth login" in a terminal. Windows terminals started from here may not have claude on their PATH
# (a native install puts it in ~\.local\bin, npm in %APPDATA%\npm), so find it ourselves and run it by its full path.
function Find-Claude {
    $c = Get-Command claude -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($c -and $c.Source) { return $c.Source }
    foreach ($p in @(
        (Join-Path $env:USERPROFILE '.local\bin\claude.exe'),
        (Join-Path $env:APPDATA 'npm\claude.cmd'),
        (Join-Path $env:USERPROFILE '.claude\local\claude.exe'),
        (Join-Path $env:USERPROFILE '.claude\local\claude.cmd'),
        (Join-Path $env:LOCALAPPDATA 'Programs\claude\claude.exe'),
        (Join-Path $env:LOCALAPPDATA 'AnthropicClaude\claude.exe')
    )) { if ($p -and (Test-Path $p)) { return $p } }
    # The Claude desktop app carries its own copy of Claude Code (Microsoft Store install, or the classic installer): use the newest.
    $bundled = @(Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA 'Packages\Claude_*\LocalCache\Roaming\Claude\claude-code\*\claude.exe'), (Join-Path $env:APPDATA 'Claude\claude-code\*\claude.exe') -ErrorAction SilentlyContinue)
    if ($bundled.Count) { return ($bundled | Sort-Object { try { [version]$_.Directory.Name } catch { [version]'0.0' } } -Descending | Select-Object -First 1).FullName }
    $null
}
function Start-Login($email) {
    $exe = Find-Claude
    if (-not $exe) { [void][Windows.MessageBox]::Show((T 'noClaude'), (T 'title')); return }
    # A script file instead of -Command: no quoting trouble with spaces in the path, and the window explains what it is doing.
    # "claude auth login" waits quietly for the browser, and older versions do not have that command: then plain "claude" is
    # started, which asks the user to sign in the first time (or type /login).
    $lines = @(
        '$ErrorActionPreference = "Continue"',
        "Write-Host '$((T 'loginStart') -replace "'", "''")' -ForegroundColor Cyan",
        'Write-Host ""',
        "`$exe = '$($exe -replace "'", "''")'",
        'Write-Host "claude: $exe"',
        '& $exe --version',
        'Write-Host ""',
        $(if ($email) { "& `$exe auth login --email '$($email -replace "'", "''")'" } else { '& $exe auth login' }),
        'if ($LASTEXITCODE -ne 0) { Write-Host ""; Write-Host "Exit code $LASTEXITCODE. Starting claude: choose to sign in, or type /login." -ForegroundColor Yellow; & $exe }'
    )
    $file = Join-Path $dir 'login.ps1'
    [IO.File]::WriteAllText($file, ($lines -join "`r`n"), (New-Object Text.UTF8Encoding $true))
    Start-Process powershell.exe -WorkingDirectory $env:USERPROFILE -ArgumentList '-NoExit', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $file
}
function Select-Account {
    Sync-SignedIn
    $script:signed = Get-SignedIn
    $script:timeline = Read-Timeline
    $names = Get-AccountNames
    if (-not $names.Count) { return }
    if (-not $script:signed) { $script:signed = $(if ($script:timeline.Count) { $script:timeline[-1].a } else { $names[0] }) }
    $want = if ($cfg.account -and $names -contains $cfg.account) { $cfg.account } else { $script:signed }
    if ($want -ne $script:acct) { Switch-Account $want }
}
# Marks every usage line with its account (o): lines from an extra config folder carry their own account, the rest of the lines
# belong to whoever was signed in to ~\.claude at that time (accounts.csv)
function Set-Owners($all) {
    $tl = $script:timeline; $k = 0
    foreach ($i in $all) {
        if ($i.a) { $i.o = $i.a; continue }
        if (-not $tl.Count) { $i.o = $null; continue }
        while ($k + 1 -lt $tl.Count -and $tl[$k + 1].t -le $i.t) { $k++ }
        $i.o = $tl[$k].a
    }
}
# What each account did last: the project of its latest usage line and when (so it is clear which account works on what)
function Get-Activity($all) {
    $h = @{}
    foreach ($i in $all) { if ($i.o) { $h[$i.o] = @{ t = $i.t; project = $i.project } } }
    $script:activity = $h
}
# Keeps only the usage from the selected account (only needed when more than one account has been seen)
function Select-Items($all) {
    if (-not $script:acct -or @(Get-AccountNames).Count -lt 2) { return $all }
    $out = New-Object System.Collections.Generic.List[object]
    foreach ($i in $all) { if ($i.o -eq $script:acct) { $out.Add($i) } }
    $out.ToArray()
}
# One line per account: its 5-hour and weekly usage and when each limit resets, from the last figures Claude Code reported
# while that account was signed in. A window whose reset time has passed has started over, so it shows no figure.
# Words for the account lines and the minimized view, per language: 5-hour, week, reset, frozen, log in
$script:accWords = @{
    en = @{ last = 'last'; now = 'now'; s = '5h'; w = 'week'; reset = 'reset'; frozen = 'frozen'; inuse = 'In use now in Claude Code'; same = 'In use now: {0}'; differ = 'Showing {0}. Claude Code is using {1}.' }
    no = @{ last = 'sist'; now = 'n' + [char]0xE5 + ''; s = '5t'; w = 'uke'; reset = 'nullstilt'; frozen = 'fryst'; inuse = 'I bruk n' + [char]0xE5 + ' i Claude Code'; same = 'I bruk n' + [char]0xE5 + ': {0}'; differ = 'Viser {0}. Claude Code bruker {1}.' }
    sv = @{ last = 'senast'; now = 'nu'; s = '5h'; w = 'vecka'; reset = 'nollst' + [char]0xE4 + 'llt'; frozen = 'fryst'; inuse = 'Anv' + [char]0xE4 + 'nds nu i Claude Code'; same = 'Anv' + [char]0xE4 + 'nds nu: {0}'; differ = 'Visar {0}. Claude Code anv' + [char]0xE4 + 'nder {1}.' }
    da = @{ last = 'sidst'; now = 'nu'; s = '5t'; w = 'uge'; reset = 'nulstillet'; frozen = 'frosset'; inuse = 'I brug nu i Claude Code'; same = 'I brug nu: {0}'; differ = 'Viser {0}. Claude Code bruger {1}.' }
}
function Get-AccWords { $x = $script:accWords[[string]$cfg.language]; if ($x) { $x } else { $script:accWords.en } }
function Get-AccountLines {
    $aw = Get-AccWords
    $wS = $aw.s; $wW = $aw.w
    $now = (Get-Date).ToUniversalTime()
    foreach ($n in @(Get-AccountNames)) {
        $parts = @()
        $path = Join-Path $dir "live-$n.json"
        $l = $null; if (Test-Path $path) { try { $l = Get-Content $path -Raw | ConvertFrom-Json } catch {} }
        foreach ($w in @(@('five_hour', $wS), @('seven_day', $wW))) {
            $x = if ($l) { $l.($w[0]) }
            if (-not $x) { $parts += "$($w[1]) -"; continue }
            $r = [DateTimeOffset]::FromUnixTimeSeconds([int64]$x.resets_at).LocalDateTime
            if ($r -le (Get-Date)) { $parts += "$($w[1]) 0% ($($aw.reset))"; continue }
            $when = if ($r.Date -eq (Get-Date).Date) { $r.ToString('HH:mm') } else { $r.ToString('ddd d. HH:mm') }
            $parts += ('{0} {1:0}% {2} {3}' -f $w[1], [double]$x.pct, [char]0x2192, $when)
        }
        $mark = if (Test-InUse $n) { [char]0x25CF } else { [char]0x25CB }
        '{0} {1}: {2}' -f $mark, (Short-Account $n), ($parts -join (' ' + [char]0x00B7 + ' '))
        $act = $script:activity[$n]
        if ($act -and $act.t) {
            $m = [int][math]::Max(0, ((Get-Date).ToUniversalTime() - $act.t).TotalMinutes)
            if ($m -lt 10080) {
                $ago = if ($m -lt 1) { $aw.now } elseif ($m -lt 60) { "$m min" } elseif ($m -lt 1440) { '{0} h' -f [math]::Floor($m / 60) } else { '{0} d' -f [math]::Floor($m / 1440) }
                '   {0} {1}: {2} {3} {4}' -f [char]0x21B3, $aw.last, $act.project, [char]0x00B7, $ago
            }
        }
    }
}
# Profile chips at the top: the full account name, the shown one highlighted. Clicking another one switches to it.
function Draw-Profiles {
    $names = @(Get-AccountNames)
    $el.profBar.Children.Clear()
    $el.profBar.Visibility = 'Visible'
    foreach ($n in $names) {
        $on = ($n -eq $script:acct)
        $b = New-Object Windows.Controls.Border
        $b.CornerRadius = 10; $b.Padding = '9,3'; $b.Margin = '0,0,6,4'; $b.Cursor = $(if ($names.Count -gt 1) { 'Hand' } else { 'Arrow' })
        $b.Background = Brush $(if ($on) { '#D97757' } else { '#2C2C2C' })
        $tb = New-Object Windows.Controls.TextBlock
        $tb.FontSize = 12; $tb.Foreground = Brush $(if ($on) { '#1E1E1E' } else { '#BBB' }); $tb.FontWeight = $(if ($on) { 'SemiBold' } else { 'Normal' })
        $used = (Test-InUse $n)
        if ($used) { $dr = New-Object Windows.Documents.Run; $dr.Text = ([string][char]0x25CF) + ' '; $dr.Foreground = Brush $(if ($on) { '#1B7F3B' } else { '#4CC38A' }); [void]$tb.Inlines.Add($dr) }
        $nr = New-Object Windows.Documents.Run; $nr.Text = $n; [void]$tb.Inlines.Add($nr)
        $b.Child = $tb; $b.Tag = $n
        $b.ToolTip = $(if ($used) { (Get-AccWords).inuse } elseif ($on) { $n } elseif ($cfg.language -eq 'no') { "Bytt til $n" } else { "Switch to $n" })
        $b.Add_MouseLeftButtonDown({ param($s, $e) $e.Handled = $true; if ($s.Tag -ne $script:acct) { $cfg.account = $s.Tag; Save-Config; Refresh } })
        [void]$el.profBar.Children.Add($b)
    }
    # Which account Claude Code is using right now, and a warning when the widget shows another one
    if ($script:signed) {
        $aw = Get-AccWords
        $same = (Test-InUse $script:acct)
        $el.signedNote.Text = $(if ($same) { $aw.same -f $script:acct } else { $aw.differ -f $script:acct, $script:signed })
        $el.signedNote.Foreground = Brush $(if ($same) { '#4CC38A' } else { '#E5A24D' })
        $el.signedNote.Visibility = 'Visible'
    } else { $el.signedNote.Visibility = 'Collapsed' }
    # "+ Log in": one entry per known account (re-login with the email filled in) and one for another account
    $lb = New-Object Windows.Controls.Border
    $lb.CornerRadius = 10; $lb.Padding = '9,3'; $lb.Margin = '0,0,6,4'; $lb.Cursor = 'Hand'; $lb.Background = Brush '#2C2C2C'
    $lt = New-Object Windows.Controls.TextBlock; $lt.Text = '+ ' + $(if ($cfg.language -eq 'no') { 'Logg inn' } else { 'Log in' }); $lt.FontSize = 12; $lt.Foreground = Brush '#BBB'
    $lb.Child = $lt
    $lb.Add_MouseLeftButtonDown({ param($s, $e)
        $e.Handled = $true
        $m = New-Object Windows.Controls.ContextMenu
        $no = $cfg.language -eq 'no'
        foreach ($n in @(Get-AccountNames)) {
            $mi = New-Object Windows.Controls.MenuItem; $mi.Header = $(if ($no) { "Logg inn som $n" } else { "Log in as $n" }); $mi.Tag = $n
            $mi.Add_Click({ Start-Login $this.Tag }); [void]$m.Items.Add($mi)
        }
        $mi = New-Object Windows.Controls.MenuItem; $mi.Header = $(if ($no) { 'Logg inn på en annen konto…' } else { 'Log in to another account…' })
        $mi.Add_Click({ Start-Login $null }); [void]$m.Items.Add($mi)
        $m.PlacementTarget = $s; $m.IsOpen = $true
    })
    [void]$el.profBar.Children.Add($lb)
}
# Minimized: one line per account with its 5-hour usage and the time left until the next 5-hour session. An account that has
# used up its 5 hours is frozen (red) until then. The shown account uses the widget's own figures, the others their last live figures.
function Draw-Mini($sp, $u, $wp) {
    $names = @(Get-AccountNames)
    $aw = Get-AccWords
    $rows = @()
    if (-not $names.Count) {
        $rows += [pscustomobject]@{ n = ''; pct = $sp; wpct = $wp; wmins = $(if ($u.weekReset) { ($u.weekReset - (Get-Date).ToUniversalTime()).TotalMinutes } else { $null }); mins = $(if ($u.reset) { ($u.reset - (Get-Date).ToUniversalTime()).TotalMinutes } else { $null }) }
    } else {
        foreach ($n in $names) {
            if ($n -eq $script:acct) { $rows += [pscustomobject]@{ n = $n; pct = $sp; wpct = $wp; wmins = $(if ($u.weekReset) { ($u.weekReset - (Get-Date).ToUniversalTime()).TotalMinutes } else { $null }); mins = $(if ($u.reset) { ($u.reset - (Get-Date).ToUniversalTime()).TotalMinutes } else { $null }) }; continue }
            $l = $null; $path = Join-Path $dir "live-$n.json"
            if (Test-Path $path) { try { $l = Get-Content $path -Raw | ConvertFrom-Json } catch {} }
            $f = if ($l) { $l.five_hour }
            $mins = $null; $pct = 0
            if ($f) { $r = [DateTimeOffset]::FromUnixTimeSeconds([int64]$f.resets_at).UtcDateTime; $left = ($r - (Get-Date).ToUniversalTime()).TotalMinutes; if ($left -gt 0) { $mins = $left; $pct = [double]$f.pct } }
            # The weekly figure of another account counts only until its own weekly reset
            $wpct = $null; $wmins = $null; $wf = if ($l) { $l.seven_day }
            if ($wf) { $wl = ([DateTimeOffset]::FromUnixTimeSeconds([int64]$wf.resets_at).UtcDateTime - (Get-Date).ToUniversalTime()).TotalMinutes; if ($wl -gt 0) { $wpct = [double]$wf.pct; $wmins = $wl } }
            $rows += [pscustomobject]@{ n = $n; pct = $pct; wpct = $wpct; wmins = $wmins; mins = $mins }
        }
    }
    $el.miniPanel.Children.Clear()
    $mo = Get-MiniOpts
    foreach ($r in $rows) {
        $frozen = $r.pct -ge 99.5
        $dot = ' ' + [char]0x00B7 + ' '
        $a = @(); $b = @()
        if ($mo.pct5) { $a += '{0:0}%' -f $r.pct }
        if ($mo.time5 -and $null -ne $r.mins) { $a += Duration $r.mins }
        if ($mo.frozen -and $frozen) { $a += $aw.frozen }
        if ($null -ne $r.wpct) {
            if ($mo.pctW) { $b += '{0:0}%' -f $r.wpct }
            if ($mo.timeW -and $null -ne $r.wmins) { $b += DurationLong $r.wmins }
        }
        $txt = ($a -join $dot)
        if ($b.Count) { $txt += $(if ($txt) { '  ' + [char]0x2502 + '  ' } else { '' }) + ($b -join $dot) }
        if (-not $txt) { $txt = [char]0x2026 }
        if ($mo.acct -and $r.n) { $txt = (Short-Account $r.n) + '  ' + $txt }
        $tb = New-Object Windows.Controls.TextBlock
        $tb.FontSize = $(if ($rows.Count -gt 1) { 14 } else { 16 }); $tb.FontWeight = 'SemiBold'
        $tb.Foreground = Brush $(if ($frozen -or $r.pct -gt 100 -or $r.wpct -ge 99.5) { '#E5484D' } else { '#D97757' })
        # The account Claude Code is using now gets a green dot, whatever the Mini tab says about names; the others a grey ring
        if ($r.n) { $isUsed = (Test-InUse $r.n); if ($isUsed -or $rows.Count -gt 1) { $dr = New-Object Windows.Documents.Run; $dr.Text = $(if ($isUsed) { [string][char]0x25CF } else { [string][char]0x25CB }) + ' '; $dr.Foreground = Brush $(if ($isUsed) { '#4CC38A' } else { '#777777' }); [void]$tb.Inlines.Add($dr) } }
        $xr = New-Object Windows.Documents.Run; $xr.Text = $txt; [void]$tb.Inlines.Add($xr)
        if ($r.n) { $tb.ToolTip = $(if (Test-InUse $r.n) { $r.n + ' (' + (Get-AccWords).inuse + ')' } else { $r.n }) }
        [void]$el.miniPanel.Children.Add($tb)
    }
}
# What the minimized view shows, chosen on the Mini tab. Everything is on until the user turns it off.
$script:miniKeys = 'pct5', 'time5', 'frozen', 'pctW', 'timeW', 'acct'
function Get-MiniOpts {
    $o = @{}; foreach ($k in $script:miniKeys) { $o[$k] = $true }
    if ($cfg.miniShow) { foreach ($k in $script:miniKeys) { $v = $cfg.miniShow.$k; if ($null -ne $v) { $o[$k] = [bool]$v } } }
    $o
}
$script:miniWords = @{
    en = @{ hint = 'Choose what the minimized view shows. Drag it to move it.'; pct5 = '5-hour usage (%)'; time5 = 'Time left in the 5-hour session'; frozen = 'The word "frozen" when the 5 hours are used up'; pctW = 'Weekly usage (%)'; timeW = 'Time left of the weekly limit'; acct = 'Account name (with several accounts)' }
    no = @{ hint = 'Velg hva den minimerte visningen viser. Dra den for å flytte den.'; pct5 = 'Bruk i 5-timersøkta (%)'; time5 = 'Tid igjen av 5-timersøkta'; frozen = 'Ordet «fryst» når de 5 timene er brukt opp'; pctW = 'Bruk av ukekvoten (%)'; timeW = 'Tid igjen av ukekvoten'; acct = 'Kontonavn (ved flere kontoer)' }
    sv = @{ hint = 'V' + [char]0xE4 + 'lj vad den minimerade vyn visar. Dra den f' + [char]0xF6 + 'r att flytta den.'; pct5 = 'Anv' + [char]0xE4 + 'ndning i 5-timmarssessionen (%)'; time5 = 'Tid kvar av 5-timmarssessionen'; frozen = 'Ordet "fryst" n' + [char]0xE4 + 'r de 5 timmarna är slut'; pctW = 'Anv' + [char]0xE4 + 'ndning av veckokvoten (%)'; timeW = 'Tid kvar av veckokvoten'; acct = 'Kontonamn (vid flera konton)' }
    da = @{ hint = 'V' + [char]0xE6 + 'lg hvad den minimerede visning viser. Tr' + [char]0xE6 + 'k i den for at flytte den.'; pct5 = 'Forbrug i 5-timerssessionen (%)'; time5 = 'Tid tilbage af 5-timerssessionen'; frozen = 'Ordet "frosset" n' + [char]0xE5 + 'r de 5 timer er brugt'; pctW = 'Forbrug af ugekvoten (%)'; timeW = 'Tid tilbage af ugekvoten'; acct = 'Kontonavn (ved flere konti)' }
}
function Draw-MiniSettings {
    $w = $script:miniWords[[string]$cfg.language]; if (-not $w) { $w = $script:miniWords.en }
    $el.miniSetHint.Text = $w.hint
    $el.miniSetList.Children.Clear()
    $o = Get-MiniOpts
    foreach ($k in $script:miniKeys) {
        $cb = New-Object Windows.Controls.CheckBox
        $cb.Content = $w[$k]; $cb.Tag = $k; $cb.IsChecked = $o[$k]; $cb.Margin = '0,3,0,3'; $cb.Foreground = Brush '#DDD'; $cb.FontSize = 13
        $cb.Add_Click({
            $n = [ordered]@{}; $cur = Get-MiniOpts; foreach ($x in $script:miniKeys) { $n[$x] = $cur[$x] }
            $n[$this.Tag] = [bool]$this.IsChecked; $cfg.miniShow = $n; Save-Config; Refresh
        })
        [void]$el.miniSetList.Children.Add($cb)
    }
}
function Short-Account($a) { if ($a) { ($a -split '@')[0] } else { '' } }
Load-History
function Update-History($all) {
    $agg = @{}
    foreach ($i in $all) {
        $lt = $i.t.ToLocalTime(); $k = $lt.ToString('yyyy-MM-dd', $inv)
        # [int64[]]::new, not New-Object: a PSObject-wrapped array serializes as {"value":[...],"Count":24} in PS 5.1
        if (-not $agg[$k]) { $agg[$k] = @{ total = [int64]0; hours = [int64[]]::new(24); models = @{}; projects = @{} } }
        $d = $agg[$k]
        $d.total += $i.n; $d.hours[$lt.Hour] += $i.n
        $d.models[$i.model] = [int64]$d.models[$i.model] + $i.n
        $d.projects[$i.project] = [int64]$d.projects[$i.project] + $i.n
    }
    $changed = $false
    foreach ($k in $agg.Keys) {
        $old = $script:history[$k]
        if (-not $old -or $agg[$k].total -gt $old.total) { $script:history[$k] = $agg[$k]; $changed = $true }
    }
    $cutoff = (Get-Date).AddDays(-400).ToString('yyyy-MM-dd', $inv)
    foreach ($k in @($script:history.Keys)) { if ($k -lt $cutoff) { $script:history.Remove($k); $changed = $true } }
    if ($changed) { @{ version = 1; days = $script:history } | ConvertTo-Json -Depth 5 -Compress | Set-Content (Get-HistPath) -Encoding UTF8 }
}

function Fmt([double]$n) { if ($n -ge 1e6) { '{0:0.0}M' -f ($n/1e6) } elseif ($n -ge 1e3) { '{0:0}K' -f ($n/1e3) } else { "$n" } }
function ModelName($m) {
    if ($m -match '^claude-([a-z]+)-(\d+)-(\d{1,2})(-|$)') { (Get-Culture).TextInfo.ToTitleCase($matches[1]) + " $($matches[2]).$($matches[3])" }
    elseif ($m -match '^claude-([a-z]+)-(\d+)(-|$)') { (Get-Culture).TextInfo.ToTitleCase($matches[1]) + " $($matches[2])" }
    else { $m }
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        ShowInTaskbar="False" SizeToContent="WidthAndHeight" ResizeMode="NoResize">
  <Grid>
  <!-- Minimized: only the 5-hour session %, in the bottom-right corner of the screen -->
  <Border Name="mini" CornerRadius="8" Background="#1E1E1E" BorderBrush="#3A3A3A" BorderThickness="1" Padding="10,4" Cursor="Hand" Visibility="Collapsed">
    <StackPanel Name="miniPanel"/>
  </Border>
  <Border Name="root" CornerRadius="10" Background="#1E1E1E" BorderBrush="#3A3A3A" BorderThickness="1" Padding="16,12" Width="380">
    <StackPanel>
      <DockPanel Margin="0,0,0,6">
        <StackPanel Orientation="Horizontal" DockPanel.Dock="Right" VerticalAlignment="Center">
          <TextBlock Name="tabNow" FontSize="13" Cursor="Hand"/>
          <TextBlock Name="tabHist" FontSize="13" Cursor="Hand" Margin="8,0,0,0"/>
          <TextBlock Name="tabMini" FontSize="13" Cursor="Hand" Margin="8,0,0,0" Text="Mini"/>
          <TextBlock Name="minBtn" Text="–" Foreground="#777" FontSize="15" Cursor="Hand" Margin="12,-2,0,0" Background="Transparent"/>
        </StackPanel>
        <TextBlock Name="title" Foreground="#D97757" FontWeight="SemiBold" FontSize="16"/>
      </DockPanel>
      <WrapPanel Name="profBar" Margin="0,0,0,4" Visibility="Collapsed"/>
      <TextBlock Name="signedNote" FontSize="12" Margin="0,0,0,8" TextWrapping="Wrap" Visibility="Collapsed"/>
      <StackPanel Name="nowPanel">
        <TextBlock Name="sLabel" Foreground="#EEE" FontSize="14"/>
        <ProgressBar Name="sBar" Height="8" Maximum="100" Margin="0,3,0,2" Background="#333" BorderThickness="0" Foreground="#D97757"/>
        <TextBlock Name="sSub" Foreground="#999" FontSize="13" Margin="0,0,0,8" TextWrapping="Wrap"/>
        <TextBlock Name="wLabel" Foreground="#EEE" FontSize="14"/>
        <ProgressBar Name="wBar" Height="8" Maximum="100" Margin="0,3,0,2" Background="#333" BorderThickness="0" Foreground="#6A9BCC"/>
        <TextBlock Name="wSub" Foreground="#999" FontSize="13" TextWrapping="Wrap"/>
        <StackPanel Name="paceBox" Visibility="Collapsed">
          <TextBlock Name="pTitle" Foreground="#EEE" FontSize="14" Margin="0,10,0,0"/>
          <Canvas Name="cPace" Margin="0,4,0,0" Background="Transparent"/>
          <TextBlock Name="pText" FontSize="13" TextWrapping="Wrap"/>
        </StackPanel>
        <!-- Accordion: everything below is hidden until "Show more" is clicked -->
        <TextBlock Name="moreBtn" Foreground="#999" FontSize="13" Cursor="Hand" Margin="0,8,0,0" Background="Transparent" HorizontalAlignment="Left" Visibility="Collapsed"/>
        <StackPanel Name="moreBox" Visibility="Collapsed">
        <Border Name="cBox" Margin="0,10,0,0" Padding="0,8,0,0" BorderBrush="#3A3A3A" BorderThickness="0,1,0,0" Visibility="Collapsed">
          <StackPanel>
            <TextBlock Name="cLabel" Foreground="#EEE" FontSize="14"/>
            <!-- Solid part: used so far. Faint part: forecast for the whole period. -->
            <Grid Name="cTrack" Width="348" Height="9" Margin="0,3,0,2" Background="#333" HorizontalAlignment="Left">
              <Rectangle Name="cFore" HorizontalAlignment="Left" RadiusX="2" RadiusY="2"/>
              <Rectangle Name="cUsed" HorizontalAlignment="Left" RadiusX="2" RadiusY="2"/>
            </Grid>
            <TextBlock Name="cSub" Foreground="#999" FontSize="13" TextWrapping="Wrap"/>
            <TextBlock Name="cFc" Foreground="#999" FontSize="13" TextWrapping="Wrap"/>
            <TextBlock Name="cStatus" FontSize="13" TextWrapping="Wrap" Margin="0,4,0,0"/>
          </StackPanel>
        </Border>
        <TextBlock Name="overHint" Foreground="#E0B050" FontSize="13" TextWrapping="Wrap" Margin="0,8,0,0" Visibility="Collapsed"/>
        </StackPanel>
      </StackPanel>
      <StackPanel Name="miniSetPanel" Visibility="Collapsed">
        <TextBlock Name="miniSetHint" Foreground="#999" FontSize="13" TextWrapping="Wrap" Margin="0,0,0,8"/>
        <StackPanel Name="miniSetList"/>
      </StackPanel>
      <StackPanel Name="histPanel" Visibility="Collapsed">
        <DockPanel>
          <StackPanel Name="rangePanel" Orientation="Horizontal" DockPanel.Dock="Right"/>
          <TextBlock Name="hDaily" Foreground="#EEE" FontSize="14"/>
        </DockPanel>
        <Canvas Name="cDaily" Margin="0,4,0,0" ClipToBounds="False"/>
        <TextBlock Name="hTotal" Foreground="#999" FontSize="13" Margin="0,2,0,8"/>
        <TextBlock Name="hToday" Foreground="#EEE" FontSize="14"/>
        <Canvas Name="cToday" Margin="0,4,0,0"/>
        <TextBlock Name="hTodayTotal" Foreground="#999" FontSize="13" Margin="0,2,0,8"/>
        <TextBlock Name="hModels" Foreground="#EEE" FontSize="14"/>
        <StackPanel Name="pModels" Margin="0,2,0,8"/>
        <TextBlock Name="hProjects" Foreground="#EEE" FontSize="14"/>
        <StackPanel Name="pProjects" Margin="0,2,0,4"/>
        <TextBlock Name="hSince" Foreground="#666" FontSize="12"/>
      </StackPanel>
      <TextBlock Name="accInfo" Foreground="#999" FontSize="12" Margin="0,8,0,0" TextWrapping="Wrap" Visibility="Collapsed"/>
      <TextBlock Name="upd" Foreground="#666" FontSize="12" Margin="0,6,0,0" TextWrapping="Wrap"/>
      <TextBlock Name="updNew" Foreground="#E0B050" FontSize="12" Margin="0,6,0,0" Cursor="Hand" HorizontalAlignment="Left" Background="Transparent" TextDecorations="Underline" Visibility="Collapsed"/>
    </StackPanel>
  </Border>
  </Grid>
</Window>
'@
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$el = @{}
'root','title','tabNow','tabHist','tabMini','miniSetPanel','miniSetHint','miniSetList','nowPanel','histPanel','sLabel','sBar','sSub','wLabel','wBar','wSub','overHint','upd','accInfo','profBar','signedNote','paceBox','pTitle','cPace','pText','cBox','cLabel','cTrack','cFore','cUsed','cSub','cFc','cStatus','moreBtn','moreBox','minBtn','mini','miniPanel',
'rangePanel','hDaily','cDaily','hTotal','hToday','cToday','hTodayTotal','hModels','pModels','hProjects','pProjects','hSince' | ForEach-Object { $el[$_] = $win.FindName($_) }
$updNew = $win.FindName('updNew')
$win.Left = $cfg.left; $win.Top = $cfg.top; $win.Topmost = [bool]$cfg.topmost
$script:last = $null

# --- Chart helpers ----------------------------------------------------------
$brushConv = New-Object Windows.Media.BrushConverter
function Brush($c) { $brushConv.ConvertFromString($c) }
function Add-Bar($canvas, $x, $w, $h, $areaH, $color, $tip, $y0 = 0) {
    $r = New-Object Windows.Shapes.Rectangle
    $r.Width = [math]::Max(1, $w); $r.Height = $h; $r.Fill = Brush $color
    [Windows.Controls.Canvas]::SetLeft($r, $x); [Windows.Controls.Canvas]::SetTop($r, $y0 + $areaH - $h)
    [void]$canvas.Children.Add($r)
    # Full-height transparent strip so small bars are still easy to hover
    $hit = New-Object Windows.Shapes.Rectangle
    $hit.Width = [math]::Max(1, $w); $hit.Height = $areaH; $hit.Fill = [Windows.Media.Brushes]::Transparent; $hit.ToolTip = $tip
    [Windows.Controls.Canvas]::SetLeft($hit, $x); [Windows.Controls.Canvas]::SetTop($hit, $y0)
    [void]$canvas.Children.Add($hit)
}
function Add-Label($canvas, $text, $x, $y, $align = 'left') {
    $tb = New-Object Windows.Controls.TextBlock
    $tb.Text = $text; $tb.FontSize = 11; $tb.Foreground = Brush '#777'
    $tb.Measure((New-Object Windows.Size ([double]::PositiveInfinity), ([double]::PositiveInfinity)))
    $w = $tb.DesiredSize.Width
    if ($align -eq 'right') { $x -= $w } elseif ($align -eq 'center') { $x -= $w / 2 }
    $x = [math]::Max(0, [math]::Min($x, $canvas.Width - $w))
    [Windows.Controls.Canvas]::SetLeft($tb, $x); [Windows.Controls.Canvas]::SetTop($tb, $y)
    [void]$canvas.Children.Add($tb)
}
function Add-ShareRow($panel, $label, $value, $share, $color, $width) {
    $row = New-Object Windows.Controls.DockPanel; $row.Margin = New-Object Windows.Thickness 0, 2, 0, 0
    $name = New-Object Windows.Controls.TextBlock
    $name.Text = $label; $name.Width = 135; $name.FontSize = 13; $name.Foreground = Brush '#CCC'; $name.TextTrimming = 'CharacterEllipsis'; $name.ToolTip = $label
    $val = New-Object Windows.Controls.TextBlock
    $val.Text = '{0} ({1:0}%)' -f (Fmt $value), ($share * 100); $val.Width = 98; $val.FontSize = 13; $val.Foreground = Brush '#999'; $val.TextAlignment = 'Right'
    [Windows.Controls.DockPanel]::SetDock($name, 'Left'); [Windows.Controls.DockPanel]::SetDock($val, 'Right')
    $bar = New-Object Windows.Shapes.Rectangle
    $bar.Height = 6; $bar.RadiusX = 2; $bar.RadiusY = 2; $bar.Fill = Brush $color
    $bar.Width = [math]::Max(2, ($width - 245) * $share); $bar.HorizontalAlignment = 'Left'; $bar.VerticalAlignment = 'Center'
    [void]$row.Children.Add($name); [void]$row.Children.Add($val); [void]$row.Children.Add($bar)
    [void]$panel.Children.Add($row)
}

$histWidth = 420; $chartW = $histWidth - 32
$rangeButtons = foreach ($days in 7, 30, 90) {
    $b = New-Object Windows.Controls.TextBlock
    $b.Text = "${days}d"; $b.Tag = $days; $b.FontSize = 13; $b.Cursor = 'Hand'; $b.Margin = New-Object Windows.Thickness 6, 0, 0, 0
    $b.Add_MouseLeftButtonDown({ param($s, $e) $cfg.historyRange = [int]$s.Tag; Save-Config; Draw-History; $e.Handled = $true })
    [void]$el.rangePanel.Children.Add($b); $b
}

function Draw-History {
    $N = [int]$cfg.historyRange; if ($N -notin 7, 30, 90) { $N = 30 }
    $today = (Get-Date).Date
    foreach ($b in $rangeButtons) { $b.Foreground = Brush $(if ([int]$b.Tag -eq $N) { '#D97757' } else { '#777' }) }
    foreach ($k in 'hDaily', 'hToday', 'hModels', 'hProjects') { $el[$k].Text = T $k }

    # Tokens per day
    $keys = for ($j = $N - 1; $j -ge 0; $j--) { $today.AddDays(-$j).ToString('yyyy-MM-dd', $inv) }
    $vals = foreach ($k in $keys) { if ($script:history[$k]) { [int64]$script:history[$k].total } else { [int64]0 } }
    $max = ($vals | Measure-Object -Maximum).Maximum
    $c = $el.cDaily; $c.Children.Clear(); $c.Width = $chartW; $dayH = 64; $padTop = 16; $c.Height = $padTop + $dayH + 17
    $bw = $chartW / $N; $gap = [math]::Max(1, $bw * 0.2)
    for ($j = 0; $j -lt $N; $j++) {
        $date = [datetime]::ParseExact($keys[$j], 'yyyy-MM-dd', $inv)
        $h = if ($max -gt 0) { $dayH * $vals[$j] / $max } else { 0 }; if ($vals[$j] -gt 0 -and $h -lt 2) { $h = 2 }
        Add-Bar $c ($j * $bw) ($bw - $gap) $h $dayH $(if ($j -eq $N - 1) { '#F0A07F' } else { '#D97757' }) ('{0}: {1}' -f $date.ToString('ddd d. MMM'), (Fmt $vals[$j])) $padTop
    }
    if ($max -gt 0) { Add-Label $c (Fmt $max) $chartW 0 'right' }
    Add-Label $c ([datetime]::ParseExact($keys[0], 'yyyy-MM-dd', $inv).ToString('d. MMM')) 0 ($padTop + $dayH + 1)
    Add-Label $c ($today.ToString('d. MMM')) $chartW ($padTop + $dayH + 1) 'right'

    $total = ($vals | Measure-Object -Sum).Sum
    $first = @($script:history.Keys | Sort-Object)[0]
    $span = $N
    if ($first) { $span = [math]::Min($N, ($today - [datetime]::ParseExact($first, 'yyyy-MM-dd', $inv)).Days + 1) }
    $el.hTotal.Text = if ($total -gt 0) { (T 'hTotal') -f (Fmt $total), (Fmt ($total / [math]::Max(1, $span))) } else { T 'hNoData' }

    # Today by hour
    $td = $script:history[$today.ToString('yyyy-MM-dd', $inv)]
    $hours = if ($td) { $td.hours } else { [int64[]]::new(24) }
    $hmax = ($hours | Measure-Object -Maximum).Maximum
    $c = $el.cToday; $c.Children.Clear(); $c.Width = $chartW; $H2 = 38; $padTop = 16; $c.Height = $padTop + $H2 + 16
    $hw = $chartW / 24; $now = (Get-Date).Hour
    for ($j = 0; $j -lt 24; $j++) {
        $h = if ($hmax -gt 0) { $H2 * $hours[$j] / $hmax } else { 0 }; if ($hours[$j] -gt 0 -and $h -lt 2) { $h = 2 }
        Add-Bar $c ($j * $hw) ($hw - 2) $h $H2 $(if ($j -eq $now) { '#9DBEE0' } else { '#6A9BCC' }) ('{0:00}:00–{1:00}:00: {2}' -f $j, ($j + 1), (Fmt $hours[$j])) $padTop
    }
    foreach ($j in 0, 6, 12, 18) { Add-Label $c ('{0:00}' -f $j) ($j * $hw) ($padTop + $H2 + 1) }
    Add-Label $c '24' $chartW ($padTop + $H2 + 1) 'right'
    if ($hmax -gt 0) {
        Add-Label $c (Fmt $hmax) $chartW 0 'right'
        $peak = [array]::IndexOf($hours, [int64]$hmax)
        $el.hTodayTotal.Text = (T 'hTodayTotal') -f (Fmt ($hours | Measure-Object -Sum).Sum), $peak, ($peak + 1)
    } else { $el.hTodayTotal.Text = T 'hNoData' }

    # Models and projects over the selected range
    $models = @{}; $projects = @{}
    foreach ($k in $keys) {
        $d = $script:history[$k]; if (-not $d) { continue }
        foreach ($m in $d.models.Keys) { $name = ModelName $m; $models[$name] = [int64]$models[$name] + $d.models[$m] }
        foreach ($p in $d.projects.Keys) { $projects[$p] = [int64]$projects[$p] + $d.projects[$p] }
    }
    $palette = '#D97757', '#6A9BCC', '#8FB573', '#C9A44C', '#A78BCF'
    $el.pModels.Children.Clear(); $el.pProjects.Children.Clear()
    $j = 0
    foreach ($e in ($models.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 5)) {
        Add-ShareRow $el.pModels $e.Key $e.Value ($e.Value / [double][math]::Max(1, $total)) $palette[$j % 5] $chartW; $j++
    }
    foreach ($e in ($projects.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 5)) {
        $none = $e.Key -eq $noProject
        Add-ShareRow $el.pProjects $(if ($none) { T 'noProject' } else { $e.Key }) $e.Value ($e.Value / [double][math]::Max(1, $total)) $(if ($none) { '#777' } else { '#6A9BCC' }) $chartW
    }
    $el.hModels.Visibility = $el.pModels.Visibility = $(if ($models.Count) { 'Visible' } else { 'Collapsed' })
    $el.hProjects.Visibility = $el.pProjects.Visibility = $(if ($projects.Count) { 'Visible' } else { 'Collapsed' })
    $el.hSince.Text = if ($first) { (T 'hSince') -f [datetime]::ParseExact($first, 'yyyy-MM-dd', $inv).ToString('d') } else { '' }
}

function Show-Tab($tab) {
    $hist = $tab -eq 'history'; $mini = $tab -eq 'mini'
    $el.nowPanel.Visibility = $(if ($hist -or $mini) { 'Collapsed' } else { 'Visible' })
    $el.miniSetPanel.Visibility = $(if ($mini) { 'Visible' } else { 'Collapsed' })
    $el.tabMini.Foreground = Brush $(if ($mini) { '#EEE' } else { '#777' })
    if ($mini) { Draw-MiniSettings }
    $el.histPanel.Visibility = $(if ($hist) { 'Visible' } else { 'Collapsed' })
    $el.root.Width = $(if ($hist) { $histWidth } else { 380 })
    $el.tabNow.Foreground = Brush $(if ($hist -or $mini) { '#777' } else { '#EEE' })
    $el.tabHist.Foreground = Brush $(if ($hist) { '#EEE' } else { '#777' })
    if ($hist) { Draw-History }
    if ($cfg.tab -ne $tab) { $cfg.tab = $tab; Save-Config }
}
$el.tabNow.Add_MouseLeftButtonDown({ param($s, $e) Show-Tab 'now'; $e.Handled = $true })
function Show-More {
    # The button only appears when there is something to unfold
    $has = $el.cBox.Visibility -eq 'Visible' -or $el.overHint.Visibility -eq 'Visible'
    $open = [bool]$cfg.expanded
    $el.moreBtn.Visibility = $(if ($has) { 'Visible' } else { 'Collapsed' })
    $el.moreBox.Visibility = $(if ($has -and $open) { 'Visible' } else { 'Collapsed' })
    $el.moreBtn.Text = T $(if ($open) { 'less' } else { 'more' })
}
$el.moreBtn.Add_MouseLeftButtonDown({ param($s, $e) $cfg.expanded = -not [bool]$cfg.expanded; Save-Config; Show-More; $e.Handled = $true })
$el.tabHist.Add_MouseLeftButtonDown({ param($s, $e) Show-Tab 'history'; $e.Handled = $true })
$el.tabMini.Add_MouseLeftButtonDown({ param($s, $e) Show-Tab 'mini'; $e.Handled = $true })

function Get-UsedText($used, $limit) {
    if ($used -le $limit) { (T 'usedLeft') -f (Fmt $used), (Fmt ($limit - $used)) } else { (T 'usedOver') -f (Fmt $used), (Fmt ($used - $limit)) }
}
function Set-Meter($label, $bar, $sub, $text, $pct, $color) {
    $over = $pct -gt 100
    $label.Text = $text
    $bar.Value = [math]::Min(100, $pct)
    $bar.Foreground = Brush $(if ($over) { '#E5484D' } else { $color })
    $label.Foreground = Brush $(if ($over) { '#E5484D' } else { '#EEE' })
    $sub.Foreground = Brush $(if ($over) { '#EE8A8D' } else { '#999' })
}
function Add-Line($canvas, $pts, $color, $thick, $dash) {
    $pl = New-Object Windows.Shapes.Polyline
    foreach ($p in $pts) { [void]$pl.Points.Add((New-Object Windows.Point $p[0], $p[1])) }
    $pl.Stroke = Brush $color; $pl.StrokeThickness = $thick; $pl.StrokeLineJoin = 'Round'
    if ($dash) { $pl.StrokeDashArray = New-Object Windows.Media.DoubleCollection (, [double[]]$dash) }
    [void]$canvas.Children.Add($pl)
}
# Weekly pace: usage so far against an even spread up to the reset, plus a forecast at the average
# pace so far. Shows whether you will run out before the reset, or have tokens to spare.
function Draw-Pace($all, $u, $wp) {
    if (-not $u.weekReset) { $el.paceBox.Visibility = 'Collapsed'; return }
    $el.paceBox.Visibility = 'Visible'; $el.pTitle.Text = T 'paceTitle'
    $nowU = (Get-Date).ToUniversalTime(); $end = $u.weekReset; $start = $end.AddDays(-7)
    $limit = [double]$cfg.weeklyLimit
    $c = $el.cPace; $c.Children.Clear(); $W = $el.cTrack.Width; $H = 60; $top = 16
    $c.Width = $W; $c.Height = $top + $H + 16; $c.ToolTip = T 'paceTip'
    $elapsed = [math]::Max(0.5, ($nowU - $start).TotalHours); $leftH = ($end - $nowU).TotalHours
    $rate = $wp / $elapsed
    $proj = $wp + $rate * $leftH
    $maxY = [math]::Min(200, [math]::Max(100, [math]::Max($wp, $proj)))
    $X = { param($t) $W * ($t - $start).TotalHours / 168 }
    $Y = { param($p) $top + $H - $H * [math]::Min($p, $maxY) / $maxY }
    # 100 % line, even pace and "now"
    Add-Line $c @(@(0, (& $Y 100)), @($W, (& $Y 100))) '#444' 1 $null
    Add-Line $c @(@(0, (& $Y 0)), @($W, (& $Y 100))) '#777' 1.5 @(3, 3)
    $xn = & $X $nowU
    Add-Line $c @(@($xn, $top), @($xn, ($top + $H))) '#3A3A3A' 1 $null
    # Usage so far: the weekly percentages Claude Code reported (the same as /usage). Before the first
    # of them, the local logs give the shape, scaled to meet that first figure.
    $samples = @(Get-LiveLog $end | Where-Object { $_.t -ge $start -and $_.t -le $nowU })
    $firstT = if ($samples) { $samples[0].t } else { $nowU }; $firstP = if ($samples) { $samples[0].pct } else { $wp }
    $pts = New-Object System.Collections.Generic.List[object]; $pts.Add(@(0, (& $Y 0)))
    $before = [double](Get-Tokens $all $start $firstT); $cum = 0.0
    if ($before -gt 0) {
        foreach ($i in $all) {
            if ($i.t -lt $start -or $i.t -gt $firstT) { continue }
            $cum += $i.n; $pts.Add(@((& $X $i.t), (& $Y ($firstP * $cum / $before))))
        }
    }
    foreach ($s in $samples) { $pts.Add(@((& $X $s.t), (& $Y $s.pct))) }
    $pts.Add(@($xn, (& $Y $wp)))
    Add-Line $c $pts.ToArray() '#6A9BCC' 2 $null
    # Forecast
    $tc = (Get-Date).ToLocalTime()
    if ($wp -ge 100) {
        $el.pText.Text = (T 'paceFull') -f $end.ToLocalTime().ToString('ddd HH:mm'); $el.pText.Foreground = Brush '#EE8A8D'
    } elseif ($proj -gt 100) {
        $hit = $nowU.AddHours((100 - $wp) / $rate)
        Add-Line $c @(@($xn, (& $Y $wp)), @((& $X $hit), (& $Y 100))) '#E5484D' 1.5 @(2, 2)
        $el.pText.Text = (T 'paceAhead') -f ($wp - 100 * ($nowU - $start).TotalHours / 168), $hit.ToLocalTime().ToString('ddd HH:mm')
        $el.pText.Foreground = Brush '#EE8A8D'
    } else {
        Add-Line $c @(@($xn, (& $Y $wp)), @($W, (& $Y $proj))) '#6A9BCC' 1.5 @(2, 2)
        $perDay = $limit * (100 - $wp) / 100 / [math]::Max(1 / 24, $leftH / 24)
        $el.pText.Text = (T 'paceOk') -f ($wp - 100 * ($nowU - $start).TotalHours / 168), (Fmt $perDay), $end.ToLocalTime().ToString('ddd HH:mm')
        $el.pText.Foreground = Brush '#8FB573'
    }
    Add-Label $c $start.ToLocalTime().ToString('ddd d. MMM') 0 ($top + $H + 2)
    Add-Label $c $end.ToLocalTime().ToString('ddd d. MMM') $W ($top + $H + 2) 'right'
    Add-Label $c '100%' $W ((& $Y 100) - 15) 'right'
}
function Draw-Credit($c, $u) {
    $limit = [double]$cfg.creditLimit; $spent = $c.spent; $left = [math]::Max(0.0, $limit - $spent); $frac = $spent / $limit
    $color = if ($c.tooHigh) { '#E0B050' } elseif ($frac -ge 1) { '#E5484D' } elseif ($frac -ge 0.75) { '#E0B050' } else { '#8FB573' }
    $el.cBox.Visibility = 'Visible'; $el.cSub.Visibility = 'Visible'
    # "≈" until the amount from claude.ai has been entered
    $el.cLabel.Text = (T 'cLabel') -f $(if ($c.estimated) { '≈ ' + (Usd $spent) } else { Usd $spent }), (Usd $limit)
    $el.cLabel.Foreground = Brush $(if ($frac -ge 1 -and -not $c.tooHigh) { '#E5484D' } else { '#EEE' })
    $w = $el.cTrack.Width
    $el.cUsed.Width = $w * [math]::Min(1, $frac); $el.cUsed.Fill = Brush $color
    $over = $c.forecast -gt $limit
    $el.cFore.Width = $w * [math]::Min(1, $c.forecast / $limit); $el.cFore.Fill = Brush $(if ($over) { '#E5484D' } else { $color }); $el.cFore.Opacity = 0.35
    $resetDate = $c.end.ToString('d. MMM')
    $leftTxt = Usd $left; $l = Local $left; if ($l) { $leftTxt += " (≈ $l)" }
    $el.cSub.Text = if (Local $spent) { (T 'cSubLocal') -f ('≈ ' + (Local $spent)), $leftTxt, $resetDate } else { (T 'cSub') -f $leftTxt, $resetDate }
    $fc = Usd $c.forecast; $l = Local $c.forecast; if ($l) { $fc += " (≈ $l)" }
    $el.cFc.Text = (T 'cForecast') -f $fc
    $el.cFc.Foreground = Brush $(if ($over) { '#EE8A8D' } else { '#999' })
    $el.cFc.Visibility = $(if ($spent -gt 0) { 'Visible' } else { 'Collapsed' })

    # What happens next, in plain words
    $nowL = Get-Date
    $sessOver = $u.session -ge $cfg.sessionLimit; $weekOver = $u.week -ge $cfg.weeklyLimit
    $toReset = if ($u.reset) { ($u.reset - $nowL.ToUniversalTime()).TotalMinutes } else { 0 }
    if ($c.tooHigh) {
        $status = T 'cTooHigh'; $sc = '#E0B050'; $el.cFc.Visibility = 'Collapsed'; $el.cSub.Visibility = 'Collapsed'
    } elseif ($left -le 0 -and ($sessOver -or $weekOver)) {
        $status = (T 'cStopped') -f $(if ($weekOver) { T 'cWeek' } else { T 'cSession' }); $sc = '#E5484D'
    } elseif ($sessOver -or $weekOver) {
        $sc = '#E0B050'
        if ($c.perHour -gt 0) {
            $toEmpty = 60 * $left / $c.perHour
            $status = (T 'cUsing') -f (Usd $c.perHour)
            if (-not $weekOver -and $u.reset -and $toReset -lt $toEmpty) { $status += (T 'cResetFirst') -f (Duration $toReset) }
            else { $status += (T 'cEmpty') -f (Duration $toEmpty), $nowL.AddMinutes($toEmpty).ToString('HH:mm') }
        } else { $status = T 'cOverIdle' }
    } else {
        $sc = '#8FB573'; $status = T 'cOk'
        if ($u.reset -and $u.hourTok -gt 0) {
            $toLimit = 60 * ($cfg.sessionLimit - $u.session) / $u.hourTok
            if ($toLimit -lt $toReset) { $status = (T 'cOkEta') -f (Duration $toLimit), $nowL.AddMinutes($toLimit).ToString('HH:mm') }
        }
    }
    $el.cStatus.Text = $status; $el.cStatus.Foreground = Brush $sc
}
function Refresh {
    Update-Fx
    Select-Account
    $raw = Update-Data
    Set-Owners $raw; Get-Activity $raw
    $all = Select-Items $raw
    Update-History $all
    $u = Get-Usage $all; $script:last = $u
    # Percentages are not capped: above 100 % you are either on extra credits, or the real limit is higher
    # than the one set here. The bar is then full and red, and "x over the limit" is shown instead of "0 left".
    $sp = 100 * $u.session / [double]$cfg.sessionLimit; if ($null -ne $u.sPct -and ($u.sPct -lt 99.5 -or $sp -lt $u.sPct)) { $sp = $u.sPct }
    $wp = 100 * $u.week / [double]$cfg.weeklyLimit; if ($null -ne $u.wPct -and ($u.wPct -lt 99.5 -or $wp -lt $u.wPct)) { $wp = $u.wPct }
    $el.title.Text = (T 'title') + ''
    Update-AccountMenu; Draw-Profiles
    $lines = @(Get-AccountLines)
    $el.accInfo.Text = $lines -join "`n"
    $el.accInfo.Visibility = $(if ($lines.Count -gt 0) { 'Visible' } else { 'Collapsed' })
    $el.tabNow.Text = T 'tabNow'; $el.tabHist.Text = T 'tabHist'
    $resetTxt = if ($u.reset) { $m = [int]($u.reset - (Get-Date).ToUniversalTime()).TotalMinutes; (T 'resets') -f [math]::Floor($m/60), ($m % 60) } else { '' }
    $el.sSub.Text = (Get-UsedText $u.session $cfg.sessionLimit) + $resetTxt
    $el.wSub.Text = Get-UsedText $u.week $cfg.weeklyLimit
    if ($u.weekReset) { $el.wSub.Text += (T 'weekResets') -f $u.weekReset.ToLocalTime().ToString('ddd d. MMM HH:mm'); $el.wSub.Text += ' (' + (DurationLong ($u.weekReset - (Get-Date).ToUniversalTime()).TotalMinutes) + ')' }
    Set-Meter $el.sLabel $el.sBar $el.sSub ((T 'session') -f $sp) $sp '#D97757'
    Draw-Mini $sp $u $wp
    Set-Meter $el.wLabel $el.wBar $el.wSub ((T $(if ($u.weekReset) { 'weekFixed' } else { 'week' })) -f $wp) $wp '#6A9BCC'
    $uncalibrated = -not $u.liveAt -and [int64]$cfg.sessionLimit -eq 1000000
    Draw-Pace $all $u $wp
    if ([double]$cfg.creditLimit -gt 0) {
        Draw-Credit (Get-Credit $all) $u
        $el.overHint.Text = T 'calHint'; $show = $uncalibrated
    } else {
        $el.cBox.Visibility = 'Collapsed'
        $el.overHint.Text = T 'overHint'; $show = $sp -gt 100 -or $wp -gt 100
    }
    $el.overHint.Visibility = $(if ($show) { 'Visible' } else { 'Collapsed' })
    Show-More
    $el.upd.Text = (T 'updated') -f (Get-Date -Format t)
    $updNew.Text = T 'updNew'; $updNew.Visibility = $(if ($script:updateAvailable) { 'Visible' } else { 'Collapsed' })
    if ($cfg.tab -eq 'history') { Draw-History }
}

function Ask($prompt, $default) { [Microsoft.VisualBasic.Interaction]::InputBox($prompt, (T 'title'), "$default") }
function Calibrate($which) {
    $used = if ($which -eq 'session') { $script:last.session } else { $script:last.week }
    $p = Ask (T "askCal_$which") ''
    if ($p -as [double] -and [double]$p -gt 0 -and $used -gt 0) {
        $cfg["$($which)Limit"] = [int64]($used * 100 / [double]$p); Save-Config; Refresh
    }
}
function SetLimit($which) {
    $v = Ask (T "askLimit_$which") $cfg["$($which)Limit"]
    if ($v -as [int64]) { $cfg["$($which)Limit"] = [int64]$v; Save-Config; Refresh }
}

$menu = New-Object Windows.Controls.ContextMenu
$menuItems = @{}
function AddItem($key, $action, $parent = $menu) { $mi = New-Object Windows.Controls.MenuItem; $mi.Add_Click($action); [void]$parent.Items.Add($mi); if ($key) { $menuItems[$key] = $mi }; $mi }
AddItem 'mRefresh' { Refresh } | Out-Null
# Update without needing install.ps1 on disk: the installer is fetched from GitHub, stops this widget and starts the new one.
AddItem 'mUpdate' { Start-Update } | Out-Null
AddItem 'mCalSession' { Calibrate 'session' } | Out-Null
AddItem 'mCalWeekly' { Calibrate 'weekly' } | Out-Null
AddItem 'mNewAcct' {
    $v = Ask (T 'askNewAcct') ''
    if (-not $v) { return }
    $d = New-AccountFolder $v
    if ($d) { Refresh; [void][Windows.MessageBox]::Show(((T 'newAcctDone') -f $d, ('Claude - ' + (Get-FolderLabel $d))), (T 'title')) }
} | Out-Null
AddItem 'mShortcuts' {
    $made = @(New-AllShortcuts)
    [void][Windows.MessageBox]::Show($(if ($made.Count) { ((T 'shortcutsDone') -f $made.Count, (($made | ForEach-Object { Split-Path $_ -Leaf }) -join ', ')) } else { T 'noClaude' }), (T 'title'))
} | Out-Null
AddItem 'mExtraDirs' {
    $v = Ask (T 'askExtraDirs') (@($cfg.extraDirs) -join ';')
    if (-not $v) { return }
    $cfg.extraDirs = $(if ($v.Trim() -eq '-') { @() } else { @($v -split ';' | ForEach-Object { $_.Trim().Trim('"') } | Where-Object { $_ }) })
    $script:dirCache.at = [datetime]::MinValue; Save-Config; Refresh
} | Out-Null
AddItem 'mSetSession' { SetLimit 'session' } | Out-Null
AddItem 'mSetWeekly' { SetLimit 'weekly' } | Out-Null
AddItem 'mWeekReset' {
    $v = Ask (T 'askWeekReset') ''
    if (-not $v) { return }
    $d = ConvertFrom-ResetText $v
    if ($d) { $cfg.weeklyReset = $d.ToUniversalTime().ToString('o'); Save-Config; Refresh }
    else { [void][Windows.MessageBox]::Show((T 'badTime'), (T 'title')) }
} | Out-Null
$creditMenu = AddItem 'mCredit' {}
AddItem 'mCreditLimit' {
    $v = Ask (T 'askCreditLimit') $cfg.creditLimit
    if ($null -ne ($v -replace ',', '.' -as [double])) { $cfg.creditLimit = [double]::Parse(($v -replace ',', '.'), $inv); Save-Config; Refresh }
} $creditMenu | Out-Null
AddItem 'mCreditSpent' {
    $v = Ask (T 'askCreditSpent') ''
    if ($v -and $null -ne ($v -replace ',', '.' -as [double])) {
        $cfg.creditBase = [double]::Parse(($v -replace ',', '.'), $inv); $cfg.creditBaseAt = (Get-Date).ToUniversalTime().ToString('o'); Save-Config; Refresh
    }
} $creditMenu | Out-Null
AddItem 'mCreditDay' {
    $v = Ask (T 'askCreditDay') $cfg.creditResetDay
    if ($v -as [int] -and [int]$v -ge 1 -and [int]$v -le 28) { $cfg.creditResetDay = [int]$v; Save-Config; Refresh }
} $creditMenu | Out-Null
$top = AddItem 'mTopmost' { $win.Topmost = -not $win.Topmost; $this.IsChecked = $win.Topmost; $cfg.topmost = $win.Topmost; Save-Config }
$top.IsChecked = $win.Topmost
$langMenu = AddItem 'mLanguage' {}
$langItems = @{}
foreach ($code in $langNames.Keys) {
    $li = AddItem $null { $cfg.language = $this.Tag; Save-Config; Set-MenuText; Refresh } $langMenu
    $li.Tag = $code; $li.Header = $langNames[$code]; $langItems[$code] = $li
}
$accMenu = New-Object Windows.Controls.MenuItem
[void]$menu.Items.Add($accMenu)
function Update-AccountMenu {
    $names = @(Get-AccountNames)
    $accMenu.Visibility = $(if ($names.Count -gt 1) { 'Visible' } else { 'Collapsed' })
    $accMenu.Header = $(if ($cfg.language -eq 'no') { 'Konto' } else { 'Account' })
    $accMenu.Items.Clear()
    foreach ($n in @('') + $names) {
        $mi = New-Object Windows.Controls.MenuItem
        $mi.Header = $(if ($n) { $n } elseif ($cfg.language -eq 'no') { 'Automatisk (den som er innlogget)' } else { 'Automatic (the signed-in one)' })
        $mi.Tag = $n; $mi.IsChecked = ($n -eq [string]$cfg.account) -or (-not $n -and -not $cfg.account)
        $mi.Add_Click({ $cfg.account = $this.Tag; Save-Config; Refresh })
        [void]$accMenu.Items.Add($mi)
    }
}
AddItem 'mClose' { $win.Close() } | Out-Null
function Set-MenuText {
    foreach ($k in $menuItems.Keys) { $menuItems[$k].Header = T $k }
    foreach ($c in $langItems.Keys) { $langItems[$c].IsChecked = ($c -eq $cfg.language) }
    $el.minBtn.ToolTip = T 'minimize'; $el.mini.ToolTip = T 'restore'
}
Set-MenuText
$win.ContextMenu = $menu

$win.Add_MouseLeftButtonDown({ $win.DragMove(); $cfg.left = $win.Left; $cfg.top = $win.Top; Save-Config })

# The History tab is larger than Now. Place the window at the position the user chose
# (cfg.left/top), shifted only as far as needed to stay inside that monitor's work area.
# The shifted position is not saved, so switching back to Now returns to the chosen spot.
function Keep-OnScreen {
    if ($cfg.minimized) { Place-Mini; return }
    $src = [Windows.PresentationSource]::FromVisual($win)
    $sx = 1.0; $sy = 1.0
    if ($src) { $m = $src.CompositionTarget.TransformToDevice; $sx = $m.M11; $sy = $m.M22 }
    $pt = New-Object Drawing.Point ([int]($cfg.left * $sx)), ([int]($cfg.top * $sy))
    $wa = [Windows.Forms.Screen]::FromPoint($pt).WorkingArea
    $left = [math]::Max($wa.Left / $sx, [math]::Min([double]$cfg.left, $wa.Right / $sx - $win.ActualWidth))
    $top  = [math]::Max($wa.Top / $sy,  [math]::Min([double]$cfg.top,  $wa.Bottom / $sy - $win.ActualHeight))
    if ($win.Left -ne $left) { $win.Left = $left }
    if ($win.Top -ne $top) { $win.Top = $top }
}
$win.Add_SizeChanged({ Keep-OnScreen })

# Minimized, the widget is just the session % in the bottom-right corner of the monitor it was on.
# Clicking it opens the full widget again at the position the user chose.
function Place-Mini {
    $src = [Windows.PresentationSource]::FromVisual($win)
    $sx = 1.0; $sy = 1.0
    if ($src) { $m = $src.CompositionTarget.TransformToDevice; $sx = $m.M11; $sy = $m.M22 }
    $pt = New-Object Drawing.Point ([int]($cfg.left * $sx)), ([int]($cfg.top * $sy))
    $wa = [Windows.Forms.Screen]::FromPoint($pt).WorkingArea
    if ($null -ne $cfg.miniLeft -and $null -ne $cfg.miniTop) {
        # The spot the user dragged it to, on whichever monitor it was left, kept inside that monitor's work area
        $mp = New-Object Drawing.Point ([int]([double]$cfg.miniLeft * $sx)), ([int]([double]$cfg.miniTop * $sy))
        $wa = [Windows.Forms.Screen]::FromPoint($mp).WorkingArea
        $win.Left = [math]::Max($wa.Left / $sx, [math]::Min([double]$cfg.miniLeft, $wa.Right / $sx - $win.ActualWidth))
        $win.Top = [math]::Max($wa.Top / $sy, [math]::Min([double]$cfg.miniTop, $wa.Bottom / $sy - $win.ActualHeight))
        return
    }
    $win.Left = $wa.Right / $sx - $win.ActualWidth - 12
    $win.Top = $wa.Bottom / $sy - $win.ActualHeight - 12
}
function Set-Minimized($on) {
    $cfg.minimized = $on; Save-Config
    $el.root.Visibility = $(if ($on) { 'Collapsed' } else { 'Visible' })
    $el.mini.Visibility = $(if ($on) { 'Visible' } else { 'Collapsed' })
    $win.UpdateLayout(); Keep-OnScreen
}
$el.minBtn.Add_MouseLeftButtonDown({ param($s, $e) Set-Minimized $true; $e.Handled = $true })
# Minimized: drag to move (the spot is saved in the settings), a plain click opens the full widget
$el.mini.Add_MouseLeftButtonDown({ param($s, $e)
    $e.Handled = $true
    $l0 = $win.Left; $t0 = $win.Top
    $win.DragMove()
    if ([math]::Abs($win.Left - $l0) -lt 4 -and [math]::Abs($win.Top - $t0) -lt 4) { Set-Minimized $false; return }
    $cfg.miniLeft = $win.Left; $cfg.miniTop = $win.Top; Save-Config
})
# ---------- updates ----------
# Update without needing install.ps1 on disk: the installer is fetched from GitHub, stops this widget and starts the new one.
function Start-Update {
    $l = if ($cfg.language -in @('en', 'no', 'sv', 'da')) { $cfg.language } else { 'en' }
    $c = "`$env:CLAUDEUSAGE_LANG = '$l'; `$h = @{ Accept = 'application/vnd.github.raw'; 'User-Agent' = 'ClaudeUsage' }; `$s = try { irm -Headers `$h 'https://api.github.com/repos/saysphilippe/ClaudeUsage/contents/install.ps1?ref=main' } catch { irm 'https://raw.githubusercontent.com/saysphilippe/ClaudeUsage/main/install.ps1' }; iex `$s"
    Start-Process powershell.exe -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', $c
}
# The widget compares itself with the file on GitHub (ignoring line endings and BOM). A .NET task fetches it; a timer picks it up.
$script:updateAvailable = ($env:CLAUDEUSAGE_FAKEUPDATE -eq '1')
$script:updTask = $null
$script:updHttp = $null
$script:updCheckedAt = [datetime]::MinValue
function Get-NormHash($text) {
    $sha = [Security.Cryptography.SHA256]::Create()
    [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(($text -replace "`r", '').TrimStart([char]0xFEFF))))
}
function Start-UpdateCheck {
    if ($script:updTask -or -not $scriptPath -or $env:CLAUDEUSAGE_FAKEUPDATE) { return }
    if (-not $script:updHttp) {
        $script:updHttp = New-Object Net.Http.HttpClient; $script:updHttp.Timeout = [TimeSpan]::FromSeconds(20)
        [void]$script:updHttp.DefaultRequestHeaders.UserAgent.ParseAdd('ClaudeUsage'); [void]$script:updHttp.DefaultRequestHeaders.Accept.ParseAdd('application/vnd.github.raw')
    }
    $script:updCheckedAt = Get-Date
    # The API is not cached like raw.githubusercontent.com, which can be a few minutes behind a push
    $script:updTask = $script:updHttp.GetStringAsync('https://api.github.com/repos/saysphilippe/ClaudeUsage/contents/ClaudeUsageWidget.ps1?ref=main')
}
function Receive-UpdateCheck {
    if (-not $script:updTask -or -not $script:updTask.IsCompleted) { return }
    $t = $script:updTask; $script:updTask = $null
    if ($t.IsFaulted -or $t.IsCanceled) { return }
    try {
        $remote = Get-NormHash $t.Result
        $local = Get-NormHash ([IO.File]::ReadAllText($scriptPath, [Text.Encoding]::UTF8))
        $script:updateAvailable = ($remote -ne $local)
        $updNew.Text = T 'updNew'; $updNew.Visibility = $(if ($script:updateAvailable) { 'Visible' } else { 'Collapsed' })
    } catch {}
}
# A click on the notice updates; it must not start a window drag
$updNew.Add_PreviewMouseLeftButtonDown({ param($s, $e) $e.Handled = $true; Start-Update })
$updTimer = New-Object Windows.Threading.DispatcherTimer
$updTimer.Interval = [TimeSpan]::FromSeconds(2)
$updTimer.Add_Tick({
    Receive-UpdateCheck
    # Every six hours; every ten minutes while the notice is showing, because GitHub's raw files are cached for a few minutes
    # and a freshly pushed version can look "new" to a widget that already has it
    $wait = if ($script:updateAvailable) { 10 } else { 360 }
    if (-not $script:updTask -and ((Get-Date) - $script:updCheckedAt).TotalMinutes -ge $wait) { Start-UpdateCheck }
})
$updTimer.Start()

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromSeconds(60); $timer.Add_Tick({ Refresh }); $timer.Start()
Refresh
Show-Tab $cfg.tab
if ($cfg.minimized) { Set-Minimized $true }
[void]$win.ShowDialog()
