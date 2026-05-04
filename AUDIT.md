I have comprehensive data on both sides. Now I'll write the audit report directly as the final response.

---

# iOS Port Audit — 2026-05-04

## Summary
- **Total Android Composable screens:** 21 (Home, History/Symptoms, LogSymptom, LogDetail, Analysis Runner, AnalysisHistory, AnalysisDetail, DoctorList, DoctorVisitDetail, DoctorVisitEditor, MedicationList, MedicationEditor, TrendVisualisation, HealthDashboardSection [embedded on Home], HealthMetricDetail, HealthDataSettings, HealthConditions, DemographicProfile, HealthReport, ReportHistory, BiometricLock, Onboarding, Settings)
- **iOS screens implemented:** ~14 surfaces (counting nested ones in Settings) of 23. Roughly **60% by screen count**, **~25% by feature depth.** Most existing iOS screens are skeletal Form/List shells that omit charts, hero gradients, severity sliders, photo galleries, environmental/AI metadata, doctor-cleared/linked sections, dose history, range pickers, multi-overlay dropdowns and active-filter chip rows.
- **Top 5 most severe gaps:**
  1. **All charts/graphs are missing or trivial.** Home has no 7-day bar chart, no Health Connect mini-cards with 7-day sparkline, no Trends preview card. Trends tab is a single Swift Charts point cloud with no range picker, no overlays, no window navigation, no legend, no symptom selector. The fullscreen per-metric detail screen (with Day/Week/Month/Year toggle + summary stats) doesn't exist at all.
  2. **History filter sheet doesn't exist.** No search bar, no severity range slider, no date-range pickers, no context-tag filter chips, no sort radio group, no active-filter chip row, no per-condition section grouping. iOS just shows a flat List with `Ongoing` / `Recent` sections.
  3. **LogSymptom photo attachments and location/weather capture are entirely absent.** No camera button, no gallery picker, no thumbnail strip, no 3-photo cap, no remove-with-confirm, no FileProvider/permissions wiring, no place-name reveal. Severity slider on iOS is a plain `Slider` with no large coloured numeric readout, no segmented row snap-targets, no "Mild/Moderate/Severe" auto label.
  4. **Doctor visit editor and detail are stubs.** No "Cleared symptoms" section, no diagnosis array editor, no log-picker bottom sheet, no per-diagnosis label/notes/linked-logs, no cascade-delete warning. iOS DoctorVisitDetail simply says "No diagnoses recorded yet."
  5. **AI Analysis depth is missing.** No gradient hero (mint/amber/red tier), no "GEMINI · PRIVATE" eyebrow, no "ON DEVICE ONLY" pill, no markdown summary renderer, no NHS-reference disclaimer card, no "Health data considered" chip row, no DOB picker producing an age range, no notification-permission inline grant. iOS AnalysisRunner just has metric toggles + simulated "Analysing" delay.

Other top-severity items: missing **Onboarding flow** entirely, missing **Biometric Lock gate**, missing **Medication dose-event 30-day history feed** with Pending/Snoozed/Taken/Missed pills, missing **ReportHistory list**, missing **PDF preview**, missing **HomeInsights dashboard** (severity ring + StatBlocks + 7-day bar chart + day labels).

---

## Per-screen audit

### 1. HomeScreen
**Android file:** `/Users/steffanthomas/Projects/c-24053582-24053582-mob-dev-portfolio/4-application/app/src/main/java/com/example/mob_dev_portfolio/ui/home/HomeScreen.kt`
**iOS file:** `/Users/steffanthomas/Projects/AuraHealthCrossPlatform/aura-health-cross-platform/Aura/Aura/Features/Home/HomeView.swift`
**Status:** Partial — wrong direction in places

**Android has:**
- Custom `GreetingRow` at top: launcher icon (40dp circle) + "Aura Health" eyebrow + "Your daily check-in" title. **No timestamp salutation** ("Good morning/afternoon").
- `HeroCard` — mint→ink gradient `Box` (no Card chrome), `THIS WEEK` eyebrow + `N entries` count + white "Log" pill button.
- `InsightsDashboard` Card containing:
  - "Insights" title + "7 DAYS" eyebrow.
  - `SeverityRing` ring graphic (canvas-drawn) on the left showing avg severity 1–10.
  - Two `StatBlock`s: "Total" with bar-chart icon, "Top symptom" with monitor-heart icon + `Nx` count helper.
  - HorizontalDivider.
  - "LAST 7 DAYS" header with mono-formatted total count.
  - **`TrendChart` — a custom Canvas-drawn 7-bar bar chart** with rounded-rect bars, vertical gradient brush, peak-scaled heights, empty-state stroked outlines.
  - `TrendLabels` row — 7 day-of-week initials.
- `TrendPreviewCard` (embedded card): green tinted icon + "Trends" + "<symptom> · last 7 days" subtitle + chevron right + small inline preview chart of the chosen overlay.
- `HealthDashboardSection` — collapsible "Health data" section with `7 DAYS`/`N METRICS` toggle, animated chevron, `MetricMiniCard`s (one per enabled HC metric: coloured swatch, display label, headline caption, big mono number with unit, **7-day sparkline chart per metric**).
- `QuickActionCard`s with leading icon-tile + chevron right: "View history", "Medication reminders", "Generate health report", "Settings".
- "Recent" header + up to 3 `RecentLogRow`s (severity-edge bar + symptom name + relative time + SeverityPill).
- AuraMonoFamily on quantitative readouts.

**iOS has:**
- `heroCard` — mint→sage rounded rectangle gradient with `greeting` ("Good morning, name"), prose subtitle, "Log a symptom" capsule button. Different copy, different shape, no "THIS WEEK · N entries" stat line.
- `metricsSection` — horizontal `ScrollView` of `metricCard`s sized 140×_, showing SF Symbol + display name + value/unit + trend arrow icon. **No sparkline chart inside any card**.
- `analysisInsightCard` — `SectionCard` with "ATTENTION/CLEAR" eyebrow + headline + relative timestamp. **Not present in Android Home** (Android shows past runs only on the Analysis tab).
- `ongoingOrRecentSection` — "Recent symptoms" + up to 3 SymptomLogRow links + "See all" button (not wired). 
- `quickActionsGrid` — `LazyVGrid` 2-column tiles for Medications / Trends / Reports / Settings (each a smaller `ActionCard`). Different layout from Android's vertical stack.
- Toolbar gear icon → SettingsView push.

**Gaps:**
- [ ] Missing: **Insights Card entirely** — no severity ring, no Total/Top-symptom stat blocks, no 7-day bar chart, no day-of-week label row.
- [ ] Missing: **TrendPreviewCard** — Android dedicates a whole card to the Trends entry; iOS only has a "Trends" tile in the 2x2 quick-action grid.
- [ ] Missing: **Health Connect mini-cards with sparklines.** iOS metric cards have a trend-arrow icon but no actual line/bar chart; Android renders a `MetricChart` 72dp tall inside each card.
- [ ] Missing: **Collapsible "Health data" section header** with chevron + 7-DAYS/N-METRICS toggle.
- [ ] Wrong direction: iOS uses a `LazyVGrid` 2x2 for Medications/Trends/Reports/Settings; Android uses full-width vertical `QuickActionCard`s with leading icon-tile and chevron-right. The Android pattern is denser and matches the rest of the app's row metaphor.
- [ ] Wrong direction: iOS hero says "How are you feeling today?" with greeting prefix; Android hero is `THIS WEEK` + entry count statline + small white pill button. Different visual hierarchy.
- [ ] Missing: **AuraMonoFamily fallback** — Android uses JetBrains Mono for quantitative readouts (entry counts, trend totals, dates on recent rows). iOS uses default SF Pro for everything.
- [ ] iOS-only surface: `analysisInsightCard` on Home doesn't exist on Android Home (there it lives only inside the Analysis tab).

**Charts/graphs in Android Home, missing in iOS:**
- 7-day Canvas bar chart with vertical-gradient bars, rounded corners, peak-scaling, empty-state outlines.
- Per-metric sparkline (7-day MetricChart) inside each Health Connect card.
- Trend preview mini chart inside the entry-point card.
- Severity ring (canvas SVG-style donut over centred severity number).

---

### 2. HistoryScreen / "Symptoms" tab
**Android file:** `…/ui/history/HistoryScreen.kt`
**iOS file:** `…/Features/History/HistoryView.swift`
**Status:** Partial — fundamental filtering and grouping missing.

**Android has:**
- TopAppBar "Symptoms" + filter IconButton (with red Badge dot when filters are active).
- ExtendedFloatingActionButton "Log" (icon + text).
- `SearchBar` `OutlinedTextField` with leading search icon + clear button + 28dp rounded shape, placeholder "Search logs".
- `ActiveFilterChipRow` `FlowRow` of `InputChip`s with "x" trailing icon — one per active filter (query, severity range, date range, each tag) plus "Clear all" TextButton.
- LazyColumn with **three-tier section grouping**:
  1. "Ongoing symptoms" header + count chip (Surface circle).
  2. One section per user-declared health condition (e.g. "Type 2 Diabetes") with count chip.
  3. "Ended symptoms" / "Other ended symptoms" catch-all.
- `LogCard` Surface with severity-edge stripe, symptom title, mono-formatted timestamp, `SeverityPill`, optional description, **`FlowRow` of read-only TagChips for context tags**, optional medication line.
- `FilterSheet` `ModalBottomSheet`:
  - "Filters" title + "Clear" TextButton.
  - Search section.
  - Severity section: `RangeSlider` with `LogValidator.MIN_SEVERITY..MAX_SEVERITY` (1..10), step labels.
  - Date range section: two `DateRangeButton`s ("From" / "To") with surface-variant pills and "Clear" cross icons.
  - "Context tags" `FilterChip` `FlowRow` populated from `availableTags`.
  - "Sort" RadioButton group of `HistorySort` entries.
  - "Apply" filled button.
- DatePickerDialogs for From/To.
- Empty + No-matches differentiated states (with EventNote icon, copy, clear-filters CTA).

**iOS has:**
- Plain `List` `.insetGrouped` with two static sections: "Ongoing" and "Recent" / "Past episodes".
- `NavigationLink` rows using `SymptomLogRow` (no severity edge bar — iOS row uses different layout).
- Trailing toolbar `+` button → `LogSymptomView` sheet.
- Title "Symptoms".

**Gaps:**
- [ ] Missing: **filter button + filter bottom sheet entirely** (search/severity range/date range/context tags/sort).
- [ ] Missing: **ActiveFilterChipRow** showing chips for each active filter with x-to-remove and Clear-all.
- [ ] Missing: **Search bar** (iOS has no search at all).
- [ ] Missing: **Per-condition section grouping** — iOS does only Ongoing vs Past, never groups by `HealthCondition`.
- [ ] Missing: **Section count chips** (the "(N)" circle pill next to each section header).
- [ ] Missing: **Severity edge stripe** on rows; iOS uses a stock List row.
- [ ] Missing: **Tag chip flow row inline on each card**, **medication line inline on each card**, mono-formatted timestamps.
- [ ] Missing: **Extended FAB** ("Log" icon+text) — iOS uses a single bar-button `+`.
- [ ] Missing: differentiated empty vs no-matches states with circle illustration and CTAs.

---

### 3. LogSymptomScreen (the symptom editor)
**Android file:** `…/ui/log/LogSymptomScreen.kt`
**iOS file:** `…/Features/History/LogSymptomView.swift`
**Status:** Partial — large gaps in severity slider, photos, location, grouping, validation.

**Android has:**
- TopAppBar "Log a symptom" / "Edit log" + back button.
- ErrorBanner on validation failure (Card, error container, bullet list).
- Section: "Symptom" header + subtitle.
  - `SymptomPicker` `ExposedDropdownMenuBox` with read-only-by-default field (taps open dropdown, not keyboard) — preset list + "Other" toggles into custom-typing mode.
- Description `OutlinedTextField` (3-line min, error text supporting).
- HorizontalDivider.
- "When did it start?" section with `DateTimeRow`: two `PillButton`s (date pill with calendar icon, time pill with clock icon) — full date + 24h time.
- "Symptom has ended" Switch toggle row with rich semantics description.
- Conditional second `DateTimeRow` for end time.
- HorizontalDivider.
- "Severity" section.
  - **`SeveritySlider` with large coloured numeric readout (display-large size, 72sp, mono family, severityColor tint), "SEVERITY" eyebrow + Mild/Moderate/Severe label, gradient slider track with coloured thumb, segmented snap-target row, Mild/Moderate/Severe footer labels.**
- HorizontalDivider.
- "Context" `FlowRow` of preset `FilterChip`s with check-mark leading icon when selected.
- Medication `OutlinedTextField` (free text, optional).
- Notes `OutlinedTextField` (3-line, optional).
- Conditional "Group under condition" section with `GroupingPicker` — pin log to a HealthCondition or DoctorDiagnosis.
- HorizontalDivider.
- `LocationOptIn` Surface card: location pin icon + title + privacy explainer + Switch + permission warning text + "Saved location: <name>" preview.
- HorizontalDivider.
- **`PhotoAttachmentsEditor`** — 3-photo cap, camera + gallery buttons, thumbnail strip with x-to-remove, AlertDialog for camera-permission denied. Owns FileProvider URI staging in `cacheDir/camera_temp/`. Survives process death via `rememberSaveable`.
- Save Button (full-width, 56dp tall, "Saving…" state).

**iOS has:**
- `Form` with sections: Symptom (Picker + custom field if "Other" + description TextField), When (`DatePicker`s), severity Section (HStack + plain `Slider` + `SeverityPill`), Medication Picker, Context tag chips (custom `FlowLayout`), Notes TextField, location toggle.
- Cancel / Save toolbar buttons.

**Gaps:**
- [ ] Missing: **Photo attachments entirely.** No camera, no gallery, no thumbnail strip, no permission dialog, no 3-photo cap, no FileProvider equivalent (PhotoKit/UIImagePickerController).
- [ ] Missing: **Severity hero readout** — iOS just has a small `SeverityPill`. No large 72-pt severity number with severity-tinted colour, no Mild/Moderate/Severe automatic label, no segmented snap-target row, no gradient slider track.
- [ ] Missing: **Custom date+time pill buttons** — iOS uses inline iOS `DatePicker` rows which look very different from Android's pill buttons opening modal pickers.
- [ ] Missing: **Symptom-picker dropdown UX** — Android suppresses keyboard until "Other" is picked; iOS uses a plain `Picker` and a separate TextField that always shows.
- [ ] Missing: **Location explainer card with captured place-name preview.** iOS has just a Toggle with single-line footer.
- [ ] Missing: **Permission warning text + saved-location preview**.
- [ ] Missing: **Group-under-condition picker entirely.**
- [ ] Missing: **Validation error banner** (the error-container Card with bullet-list of validation failures).
- [ ] Missing: **Edit load states** — Android has Loading / NotFound / Failed / Loaded states for the edit flow. iOS just `onAppear` mutates state.
- [ ] Wrong direction: iOS Medication is a fixed `Picker` of `Catalog.commonMedications`; Android is a free-text `OutlinedTextField`.

---

### 4. LogDetailScreen (read-only log detail)
**Android file:** `…/ui/detail/LogDetailScreen.kt`
**iOS file:** `…/Features/History/SymptomDetailView.swift`
**Status:** Partial — major hero, badges, photo gallery, end-now flow missing.

**Android has:**
- TopAppBar "Log details" + back.
- DoctorAnnotationBadge — a tap-through Surface above the hero showing Cleared / LinkedToDiagnosis state with check-circle/medical-services icon.
- OngoingEndNowCard — TertiaryContainer Surface visible only when log is ongoing, with "End now" FilledTonalButton; Snackbar offers "Undo".
- **`SeverityHeroCard` — gradient `Box` painted from AuraInk → primary → severity colour, "SYMPTOM" eyebrow, big symptom name, mono-formatted start label, "Lasted Xd Yh" pill, big white severity number (display-large) + "/ 10" subscript on the right.**
- DetailRow Surfaces (label + value, surfaceVariant rounded rect): Description, Started, Ended, Medication.
- Context tags `FlowRow` of pill Surfaces.
- DetailRow for Notes.
- DetailRow for Approximate location (place name only — never raw lat/lon).
- **`PhotoAttachmentsGallery`** — read-only photo strip with fullscreen tap.
- Environment Surface — "Environmental conditions" with weather, temp °C, humidity %, pressure hPa, EAQI air quality.
- Edit Button (full-width 56dp, pencil icon).
- OutlinedButton Delete (error-tint, full-width 56dp, trash icon).
- AlertDialog confirm before delete; Snackbar with Retry on delete failure; transientError snackbar.

**iOS has:**
- `List` with sections:
  - Header section (severity pill, started, ended/Status, optional Medication) with symptom name in section header.
  - Notes section (description + notes if non-empty).
  - Context tags section (FlowLayout of TagChips).
  - Environment section (location, weather, temp, humidity, pressure, AQI).
- Toolbar Menu with Edit and Delete (destructive).

**Gaps:**
- [ ] Missing: **SeverityHeroCard entirely.** No gradient hero, no white "SYMPTOM" eyebrow, no big severity number readout, no "Lasted …" pill, no severity-tinted gradient.
- [ ] Missing: **DoctorAnnotationBadge** (Cleared / Linked-to-Diagnosis) — iOS has no concept of this on detail.
- [ ] Missing: **OngoingEndNowCard one-tap end action + Undo snackbar.**
- [ ] Missing: **Photo gallery strip + fullscreen viewer**.
- [ ] Missing: **Big edit/delete buttons at the bottom.** iOS uses a 3-dot menu in the toolbar.
- [ ] Missing: **Delete confirmation alert + retry-snackbar pattern.**
- [ ] Wrong direction: iOS `LabeledContent` rows in a `List` look completely different from Android's stacked label-on-top, value-below `DetailRow` Surface cards.
- [ ] Missing: **mono-family timestamps and the "Lasted Xd Yh" formatter.**

---

### 5. AnalysisRunner (the form to run a new analysis)
**Android file:** `…/ui/analysis/AnalysisScreen.kt`
**iOS file:** `…/Features/Analysis/AnalysisHistoryView.swift` (`AnalysisRunnerView` struct inside)
**Status:** Wrong direction — different field set, fake workflow.

**Android has:**
- TopAppBar "AI analysis".
- IntroCard — gradient `Box` (auraHeroGradient) with auto-awesome icon + "GEMINI · PRIVATE" mono eyebrow + "AI correlation check" headline + privacy explainer about names+DOB being stripped.
- ProfileCard:
  - "Your details" + "ON DEVICE ONLY" mono pill (primary container, rounded-pill).
  - Full name `OutlinedTextField`.
  - DOB read-only `OutlinedTextField` with "Set"/"Change" trailing TextButton → DatePickerDialog.
  - "We never send the date itself — just an age range like \"25-34\"." footnote.
- ContextCard — "Additional context" + "What should the AI know?" 3-line `OutlinedTextField`.
- TriggerRow — "Run AI analysis" 56dp Button with auto-awesome icon, becomes "Analysing…".
- AnalysisResultArea — Idle/Loading/Success card states; Success surfaces "AI summary" with bucket-coloured headline + markdown-rendered body + bold red NHS-disclaimer footnote. Notification permission request inline.

**iOS has:**
- `Form` with three sections:
  - "Context for the AI" — a `TextField` for `userContext`.
  - **"Health data to include" — `Toggle`s per `HealthMetric`** (this is duplicating the Settings opt-in; on Android the metric set is configured separately).
  - Bottom button "Run analysis" / "Analysing…" with simulated 1.5s `asyncAfter` delay.
- Title "New analysis".

**Gaps:**
- [ ] Missing: **IntroCard hero** entirely (gradient + sparkle + "GEMINI · PRIVATE" mono eyebrow).
- [ ] Missing: **ProfileCard with full name + DOB picker.** iOS doesn't collect either here — Android also surfaces the "ON DEVICE ONLY" pill and the age-range footnote which carry the privacy story.
- [ ] Missing: **POST_NOTIFICATIONS runtime permission gate before triggering.**
- [ ] Missing: **Markdown-rendered live result + NHS-disclaimer error-coloured footnote** (iOS shows nothing inline — only navigates back).
- [ ] Wrong direction: iOS shows per-metric toggles here. Android keeps that exclusively in HealthDataSettings; the metrics included in a run are taken from current settings.
- [ ] Missing: live transient-error Snackbar pattern.

---

### 6. AnalysisHistoryScreen
**Android file:** `…/ui/analysis/AnalysisHistoryScreen.kt`
**iOS file:** `…/Features/Analysis/AnalysisHistoryView.swift`
**Status:** Partial.

**Android has:**
- TopAppBar "AI analysis".
- ExtendedFloatingActionButton "Run analysis" (auto-awesome icon + text) when list non-empty.
- LazyColumn of bordered Surface rows with rounded 20dp corners, hairline outline-variant border. Each row: bold headline + mono-family completed timestamp; right side `GuidancePill` (CLEAR mint pill / SEEK ADVICE error pill) + chevron right.
- EmptyHistoryState: 120dp circle painted with auraHeroGradient + 56dp white sparkle icon, "No analyses yet" title, copy, ExtendedFloatingActionButton CTA.

**iOS has:**
- Plain `List` `.insetGrouped` with `AnalysisRunRow` — checkmark/exclamation icon + guidance text + small date + headline below. Toolbar wand-and-stars icon → `AnalysisRunnerView`.
- `ContentUnavailableView` for empty.

**Gaps:**
- [ ] Missing: **Extended FAB** with text label.
- [ ] Missing: **Mint/error CLEAR / SEEK ADVICE pill** at the right of each row (iOS uses an icon + raw guidance label only).
- [ ] Missing: **Empty-state hero** (gradient circle + sparkle).
- [ ] Wrong direction: iOS uses an `Image(systemName: "exclamationmark.circle.fill")`-style left icon; Android uses no leading icon and instead uses bordered Surface + right pill.

---

### 7. AnalysisDetailScreen
**Android file:** `…/ui/analysis/AnalysisDetailScreen.kt`
**iOS file:** `…/Features/Analysis/AnalysisHistoryView.swift` (`AnalysisDetailView` struct inside)
**Status:** Partial — missing every hero/disclaimer/health-data card.

**Android has:**
- TopAppBar "Analysis detail" + back + delete trailing icon.
- **GuidanceHero** — gradient or solid colour based on `SeverityTier` (AllClear: hero gradient; Watch: amber 0xFFB5651D; Urgent: red 0xFFB00020). Big "GEMINI · PRIVATE" eyebrow + headline + mono timestamp + GuidancePill.
- SummaryCard — "Correlations & contributing factors" + MarkdownContent renderer.
- NhsReferenceCard — error-container card with red title "Not a diagnosis — check the NHS for full symptom information" + body explaining 999 / 111.
- HealthDataConsideredCard — "Health data considered" mono chip row of metric short labels (with three-state copy: null / empty / list).
- "Generate health report" Button (full-width, description icon).
- LinkedLogsFooter — small mono row ("N symptom logs analysed").
- Delete AlertDialog with confirmation copy.

**iOS has:**
- `ScrollView` with HStack icon + uppercase guidance + `Text(run.headline)` + completed-at + Divider + markdown-rendered summary `Text(.init(run.summaryMarkdown))`.
- Toolbar 3-dot Menu with "Generate report" link + Delete (destructive).

**Gaps:**
- [ ] Missing: **GuidanceHero gradient/amber/red tier.**
- [ ] Missing: **GEMINI · PRIVATE eyebrow + GuidancePill on hero.**
- [ ] Missing: **NhsReferenceCard** (the bold red "Not a diagnosis" disclaimer card).
- [ ] Missing: **HealthDataConsideredCard** (chip row of incorporated metrics).
- [ ] Missing: **LinkedLogsFooter** (number of logs analysed).
- [ ] Missing: **Inline "Generate health report" big button.** iOS hides this in a 3-dot menu.
- [ ] Wrong direction: iOS markdown rendering uses SwiftUI `Text(.init(...))` which renders only inline-bold/italic — Android's `MarkdownContent` handles headings, bullets, etc. richly.

---

### 8. DoctorListScreen
**Android file:** `…/ui/doctor/DoctorListScreen.kt`
**iOS file:** `…/Features/Doctor/DoctorListView.swift`
**Status:** Partial.

**Android has:**
- TopAppBar "Doctor visits".
- FAB plus icon.
- LazyColumn of `DoctorVisitCard`s (surface-variant, rounded): doctor name (semibold), formatted visit date, 2-line summary, **inline trash IconButton on the right**.
- AlertDialog with cascading-warning copy when delete tapped: "Linked symptoms will be un-cleared and their diagnosis tags will be removed."
- Empty state: medical-services icon (72dp) + "No visits logged yet" + copy.

**iOS has:**
- `List` `.insetGrouped` with rows: stethoscope-styled VStack (doctor name + date + 2-line summary).
- Toolbar `+` button → `DoctorVisitEditorView(editing: nil)`.
- `ContentUnavailableView` for empty.

**Gaps:**
- [ ] Missing: **Inline trash icon on each card.** iOS has no inline delete; user must navigate to detail.
- [ ] Missing: **Cascade-delete warning AlertDialog.**
- [ ] Wrong direction: empty state uses iOS native `ContentUnavailableView` rather than the matching custom layout.

---

### 9. DoctorVisitDetailScreen
**Android file:** `…/ui/doctor/DoctorVisitDetailScreen.kt`
**iOS file:** `…/Features/Doctor/DoctorListView.swift` (`DoctorVisitDetailView` inside)
**Status:** Wrong direction — entire purpose missing.

**Android has:**
- TopAppBar "Visit" + back + Edit + Delete actions.
- VisitHeader: doctor name (headline) + date + summary text.
- HorizontalDivider.
- **ClearedLogsSection** — "Reviewed & cleared" title + "The AI fully ignores these in future analyses." subtitle + list of `SymptomRow`s tapping into log detail. "No symptoms marked as cleared." empty.
- HorizontalDivider.
- **DiagnosesSection** — "Issues raised" title + "The AI treats linked symptoms as already-explained context." + list of `DiagnosisCard`s.
- Each `DiagnosisCard`: label (semibold, "(unlabelled issue)" placeholder), notes, list of linked SymptomRows or "No related symptoms linked.".
- Cascade-delete AlertDialog.

**iOS has:**
- `List` with sections:
  - "Visit": LabeledContent for Doctor and Date.
  - "Summary" if non-empty.
  - "Diagnoses": **single line "No diagnoses recorded yet."** — entirely empty stub.
- Toolbar Edit text button → editor.

**Gaps:**
- [ ] Missing: **"Reviewed & cleared" cleared-logs section** entirely. This is core data that drives the AI's behaviour and is the whole point of having a Doctor tab.
- [ ] Missing: **Diagnoses section with DiagnosisCard array** (label + notes + linked-symptom rows). iOS shows literally a placeholder string.
- [ ] Missing: **Tap-through to symptom detail from cleared / linked rows.**
- [ ] Missing: **Delete + cascade-warning AlertDialog.**

---

### 10. DoctorVisitEditorScreen
**Android file:** `…/ui/doctor/DoctorVisitEditorScreen.kt`
**iOS file:** `…/Features/Doctor/DoctorListView.swift` (`DoctorVisitEditorView` inside)
**Status:** Wrong direction — entire diagnosis/log linking flow missing.

**Android has:**
- TopAppBar "New visit"/"Edit visit" + back.
- Doctor's name `OutlinedTextField`.
- `DatePickerField` (read-only field with "Change" TextButton → DatePickerDialog).
- Summary `OutlinedTextField` (3-line min, placeholder e.g. "Reviewed headaches; no cause for concern.").
- HorizontalDivider.
- "Symptoms the doctor has cleared" SectionHeader + `CoveredLogsPanel` Card (with "Pick symptoms" TextButton → bottom sheet picker).
- HorizontalDivider.
- "Diagnoses given at this visit" SectionHeader + per-diagnosis `DiagnosisEditor` Cards (label, notes, linked-logs sub-list with "Link symptoms" picker, remove-x icon at top).
- "Add another diagnosis" TextButton.
- `LogPickerSheet` — `ModalBottomSheet` with `SelectableLogRow`s (Checkbox + rounded surface + selected-state colour change).
- error text + Save Button (with circular progress while saving).

**iOS has:**
- `Form` with two sections only:
  - "Visit details": doctor name TextField + visit-date DatePicker.
  - "Summary" TextField.
- "Delete visit" destructive button if editing.
- Toolbar Save.

**Gaps:**
- [ ] Missing: **"Cleared symptoms" section + log picker sheet entirely.**
- [ ] Missing: **Diagnoses array editor entirely** (per-diagnosis label, notes, linked-logs picker, remove icon).
- [ ] Missing: **"Add another diagnosis" button + multi-row form management.**
- [ ] Missing: **Modal bottom-sheet log picker with select/deselect and exclusion rules** (a log can only be in one bucket at a time).

---

### 11. MedicationListScreen
**Android file:** `…/ui/medication/MedicationListScreen.kt`
**iOS file:** `…/Features/Medication/MedicationListView.swift`
**Status:** Partial.

**Android has:**
- TopAppBar "Medication reminders" + back.
- FAB plus icon.
- LazyColumn split into two sections in one scroll:
  1. **GlobalDisabledBanner** when reminders globally paused (errorContainer Card).
  2. SectionHeader "Upcoming" + `ReminderCard`s.
  3. SectionHeader "History (30 days)" + `HistoryEventRow`s.
- `ReminderCard`: name + dosage line + Switch toggle + **next-fire timestamp formatted as "Today/Tomorrow at h:mm AM"** + frequency-label + time-of-day on second line + Edit/Delete TextButtons.
- **`HistoryEventRow`** — name + scheduled timestamp + (if Snoozed) "Snoozed until h:mm AM" line + `StatusPill` (Taken/Snoozed/Missed/Pending). Pending rows offer "Snooze 15m" and "Taken" inline action buttons.
- AlertDialog for delete confirm.

**iOS has:**
- `List` `.insetGrouped` "Active reminders" section only with `MedicationRow` — pills icon + name + "{dosage} · {scheduleText}" subtitle (Daily / Weekly / Once on date) + small "Off" pill if disabled.
- Toolbar `+` push.
- `ContentUnavailableView` empty state.

**Gaps:**
- [ ] Missing: **30-day dose history feed entirely** — Pending/Snoozed/Missed/Taken status pills, inline "Snooze 15m" / "Taken" actions, "Snoozed until …" subtitle, scheduled-time formatting.
- [ ] Missing: **Per-card next-fire countdown line** ("Next: Today at 9:00 AM").
- [ ] Missing: **Inline Switch toggle on each row.** iOS shows "Off" only as a static text pill if disabled.
- [ ] Missing: **GlobalDisabledBanner (errorContainer Card) when reminders paused at the global level.**
- [ ] Missing: **Inline Edit/Delete TextButtons per reminder.**

---

### 12. MedicationEditorScreen
**Android file:** `…/ui/medication/MedicationEditorScreen.kt`
**iOS file:** `…/Features/Medication/MedicationListView.swift` (`MedicationEditorView` inside)
**Status:** Partial — frequency-specific UX simpler.

**Android has:**
- TopAppBar "New reminder"/"Edit reminder" + back.
- Name + Dosage `OutlinedTextField`s (singleLine).
- Time-of-day Card with "Pick time" `OutlinedButton` → `TimePickerDialog` with M3 `TimePicker`.
- Frequency Card with `SingleChoiceSegmentedButtonRow` (Daily/Weekly/One-off):
  - Daily: explanatory text "Fires every day at the selected time."
  - Weekly: `WeekdayChips` `FlowRow` of 7 `FilterChip`s (Mon–Sun) + error text "Pick at least one day." when mask=0.
  - One-off: date `OutlinedButton` → `DatePickerDialog`, explanatory note, defaults to tomorrow.
- Enabled Switch Card with helper text "Pausing a reminder keeps the schedule without firing it."
- error text.
- Save Button (full-width).
- "Delete reminder" OutlinedButton (error-tint, full-width) when editing.
- Delete confirmation AlertDialog.

**iOS has:**
- `Form` with sections:
  - Medication: Name + Dosage TextFields.
  - Schedule: segmented Picker (Daily / Weekly / One-off), `DatePicker` for time-of-day.
  - Toggle "Enabled".
  - Optional Delete destructive button when editing.
- Toolbar Save.
- **Weekly day-picker FlowRow / FilterChips: not implemented** — the segmented picker switches only the case, but no day chip selection or one-off date picking is rendered.

**Gaps:**
- [ ] Missing: **Weekday FilterChip row when "Weekly" is selected** — iOS form has no UI for choosing days at all.
- [ ] Missing: **One-off date `DatePicker` when "One-off" is selected.** iOS only ever shows the time picker.
- [ ] Missing: **Frequency-specific explanatory text below the segmented row.**
- [ ] Missing: **Delete confirmation alert.**
- [ ] Missing: **Bottom outlined error-tint Delete button.**

---

### 13. TrendVisualisationScreen ("Trends")
**Android file:** `…/ui/trends/TrendVisualisationScreen.kt`
**iOS file:** `…/Features/Trends/TrendsView.swift`
**Status:** Wrong direction — almost nothing implemented.

**Android has:**
- TopAppBar "Trends" + back.
- `HeaderCopy` — "Spot correlations" headline + body subtitle.
- **`RangeSegmented` SingleChoiceSegmentedButtonRow** with 5 entries: Day / Week / Month / 6m / Year.
- **`WindowNav` row** — Chevron-left IconButton + centered window-label text (e.g. "5 May – 11 May 2026") + Chevron-right (disabled when at "now") + "Today" AssistChip when not at current.
- `SymptomPicker` `ExposedDropdownMenuBox` — labeled "Symptom" with options showing "<name> Nx" log count.
- **`OverlaysDropdown` multi-select** — "Add overlays" labeled field, Checkbox per `OverlayOption` (humidity, temperature, pressure, AQI, plus Health Connect metrics), "Clear all" item, summary "<first>, <second> +N more".
- **`ChartCard` — `TrendLineChart` Canvas with multi-series colored polylines, axis labels (`AxisTimeLabels`), 240dp tall, hide-when-no-data EmptyNoSymptomsRow.**
- **`LegendCard`** — coloured dot + series label + range line ("X – Y units") + AssistKindBadge (Symptom/Env/Health) per series.

**iOS has:**
- `ScrollView` with single Text title "Severity over the last 14 days".
- A single Swift `Charts` chart with `PointMark`s coloured by severity, fixed Y-domain 0...10, fixed 14-day window. **No range picker, no overlays, no symptom selector, no window navigation, no legend.**
- Footer text "Tap a point in a future build to drill in."
- Title "Trends".

**Gaps:**
- [ ] Missing: **5-segment range picker (Day/Week/Month/6m/Year).**
- [ ] Missing: **Window navigation (prev / next / Today shortcut).**
- [ ] Missing: **Symptom dropdown picker with per-option log count.**
- [ ] Missing: **Overlay multi-select dropdown** (env metrics + Health Connect overlays + Clear all).
- [ ] Missing: **Multi-series line chart.** iOS draws a 14-day point cloud only.
- [ ] Missing: **Legend card with per-series colour + units + min-max range + Symptom/Env/Health pill.**
- [ ] Missing: **Axis labels strip below chart** (Hour-of-day / Day / Date / Month).
- [ ] Missing: **Empty state row** ("Log your first symptom from Home to unlock the chart.").
- [ ] Missing: **Header copy "Spot correlations" + subtitle**.

---

### 14. HealthMetricDetailScreen (per-metric fullscreen)
**Android file:** `…/ui/health/HealthMetricDetailScreen.kt`
**iOS file:** **MISSING**
**Status:** Missing entirely.

**Android has:**
- TopAppBar with metric `displayLabel` + back.
- `RangeToggle` SingleChoiceSegmentedButtonRow Day/Week/Month/Year.
- `ChartCard`:
  - Big mono headline value tinted with metric accent + unit label.
  - Either explanatory text (Height) or a 240dp `MetricChart` (line/bar depending on metric type).
  - Loading spinner state.
  - Axis legend strip ("X-axis: … · Y-axis: … · Press & hold to inspect").
- `SummaryCard`:
  - "Range statistics" title.
  - `StatRow`s for Total / Average / Maximum / Minimum / Latest (only those that apply per metric — steps have a meaningful total, weight doesn't).
  - "No readings in this range yet." empty state.

**Gaps:**
- [ ] Missing: **Entire screen.** No per-metric drill-in exists in iOS at all. The Home metric cards have no `NavigationLink`, and there is no `HealthMetricDetailView`.
- [ ] Missing: **Range toggle, headline value, large chart, summary stats card.**

---

### 15. HealthDataSettingsScreen (Health Connect / Apple Health configuration)
**Android file:** `…/ui/health/HealthDataSettingsScreen.kt`
**iOS file:** `…/Features/Settings/SettingsView.swift` (`HealthDataSettingsView` struct inside)
**Status:** Partial — no install/disconnect/grant nuance.

**Android has:**
- TopAppBar "Health data" + back.
- IntroCard explaining "AuraHealth can read metrics from Android Health Connect …".
- Three SDK-state branches:
  1. **InstallPromptCard** with tertiaryContainer + "Install" / "Update" CTA when SDK missing or stale (fires Play Store intent).
  2. **UnsupportedCard** when device incompatible.
  3. **MasterToggleCard** when SDK available — "Health Connect is linked"/not + Connect/Disconnect button + "Include in AI analysis" Switch.
- **MetricCategoriesSection** — "Select all"/"Deselect all" TextButton, then per-`HealthMetricCategory` Card with each `MetricRow` showing displayLabel + status subtitle + per-row "Grant" TextButton (when enabled but not granted) + per-row Switch.
- PrivacyFooter — "Permissions can be revoked any time from the Health Connect app. AuraHealth only reads — it never writes back."
- Snackbar for transient ("Disconnected") messages.

**iOS has:**
- `Form` with Section: per-metric Toggle (steps/heartRate/sleep) — title "Metrics to read from Apple Health".
- "Open Apple Health settings" button (no-op).
- "Disconnect all data" destructive button (no-op).

**Gaps:**
- [ ] Missing: **InstallPromptCard / UnsupportedCard branches** (irrelevant on iOS — but the equivalent "HealthKit unavailable" path is also missing).
- [ ] Missing: **Master toggle card** with explicit Connect / Disconnect, separate "Include in AI analysis" Switch.
- [ ] Missing: **Per-row "Grant" inline action when enabled-but-not-granted.**
- [ ] Missing: **HealthMetricCategory grouping** (Activity, Vitals, Body, Sleep, etc.).
- [ ] Missing: **"Select all" / "Deselect all" affordance.**
- [ ] Missing: **PrivacyFooter copy.**
- [ ] Missing: **Snackbar feedback when disconnecting.**

---

### 16. HealthConditionsScreen
**Android file:** `…/ui/condition/HealthConditionsScreen.kt`
**iOS file:** `…/Features/Settings/SettingsView.swift` (`HealthConditionsView` inside)
**Status:** Wrong direction — UI is read-only.

**Android has:**
- TopAppBar "Health conditions" + back.
- ExtendedFloatingActionButton "Add condition".
- `HelperCard` at top of LazyColumn — "What goes here?" copy explaining purpose.
- LazyColumn of `ConditionRow` Cards: name + notes + Edit IconButton + Delete IconButton (error tint).
- EmptyConditions state.
- **EditorDialog** — Card-style Dialog with name + notes `OutlinedTextField`s + Cancel / Save TextButtons.
- AlertDialog confirm before delete with explanatory copy.

**iOS has:**
- `List` of conditions (read-only VStack). 
- Toolbar `+` button toggles `showAdd` state but **opens no editor.**
- `ContentUnavailableView` empty state.

**Gaps:**
- [ ] Missing: **EditorDialog entirely** — there's no way to add or edit a condition.
- [ ] Missing: **Per-row Edit and Delete IconButtons.**
- [ ] Missing: **HelperCard.**
- [ ] Missing: **Delete confirmation AlertDialog with cascade-warning.**

---

### 17. DemographicProfileScreen
**Android file:** `…/ui/profile/DemographicProfileScreen.kt`
**iOS file:** `…/Features/Settings/SettingsView.swift` (`DemographicProfileView` inside)
**Status:** Partial.

**Android has:**
- TopAppBar "Profile" + back.
- DOB Card with explanatory text including **dynamic age-range preview ("Used to derive an age bracket (25-34)")** + `OutlinedButton` to open DatePickerDialog. Stored at UTC midnight.
- Biological sex Card with privacy-rationale subtitle + RadioButton group of `BiologicalSex` entries (Male/Female/Intersex/Prefer not to say).

**iOS has:**
- `Form` Section "About you" with displayName TextField + DatePicker (date-only) + Picker("Biological sex").
- Footer "This information helps your AI insights be more accurate. It's stored only on your device."

**Gaps:**
- [ ] Missing: **Age-range preview live string** ("25-34") — iOS DatePicker shows the date itself.
- [ ] Missing: **RadioButton row UX** — iOS uses an iOS Picker which is a wheel/menu rather than visible options.
- [ ] Missing: **Per-field privacy rationale per Card** ("'Prefer not to say' drops the field from the prompt entirely.").
- [ ] iOS-only surface: editable `displayName` field — Android keeps name editing only on the Analysis screen, not Profile.

---

### 18. HealthReportScreen
**Android file:** `…/ui/report/HealthReportScreen.kt`
**iOS file:** `…/Features/Reports/HealthReportView.swift`
**Status:** Wrong direction — combines Generate + History incorrectly, lacks PDF flow.

**Android has:**
- TopAppBar "Health report" + back + History trailing IconButton.
- Four state branches (Idle / Generating / Ready / Error).
- **Idle**:
  - HeroCard — auraHeroGradient `Box`, "OFFLINE · PDF" mono eyebrow, "Your health, ready to share" headline, copy.
  - 3 InfoCards (Chronological journal / Aggregated summary / Ready for your doctor).
  - **ClearedLogsToggleCard** — "Include doctor-cleared symptoms" Switch with state-aware subtitle and hidden-count.
  - "Generate report" Button (full-width 56dp).
  - "View past reports" OutlinedButton.
- **Generating**: centered CircularProgressIndicator + "Building your report…".
- **Ready**:
  - SummaryCard with three Metric tiles (Total entries, Avg severity, AI runs) + mono "Generated …" timestamp.
  - ClearedLogsToggleCard (with hidden-count).
  - "View past reports" OutlinedButton.
  - **`PdfPreview` rendered live** (taps any page → fullscreen Dialog with TopAppBar + close).
  - Bottom row: Regenerate OutlinedButton + Share Button (filled, share icon).
- **Error** branch with red errorContainer Card + Try-again Button.
- Share via `Intent.ACTION_SEND` with FileProvider URI + ClipData fallback for Gmail.
- Disposable cleanup of transient preview file.

**iOS has:**
- `List` `.insetGrouped`:
  - First section: an inline body text + "Generate report" `borderedProminent` button with simulated 1.2s delay.
  - "Past reports" Section listing each report's date + "{count} logs · avg severity X" line.
- No PDF preview, no share sheet, no real generation, no Idle/Generating/Ready state machine, no cleared-logs toggle.

**Gaps:**
- [ ] Missing: **Hero gradient card with "OFFLINE · PDF" eyebrow.**
- [ ] Missing: **Three InfoCards with leading icon-tile.**
- [ ] Missing: **ClearedLogsToggleCard with hidden-count subtitle.**
- [ ] Missing: **Idle/Generating/Ready/Error state machine.**
- [ ] Missing: **PDF preview with tap-to-fullscreen Dialog.**
- [ ] Missing: **SummaryCard with Metric tiles** (mono fonts, surfaceContainerLow tinted boxes).
- [ ] Missing: **Share button + actual share-sheet integration** (UIActivityViewController equivalent).
- [ ] Missing: **Regenerate / View-past-reports / Try-again buttons.**
- [ ] Wrong direction: iOS combines current report generation + history into one screen; Android keeps history on a separate screen reachable via back-arrow icon and OutlinedButton.

---

### 19. ReportHistoryScreen
**Android file:** `…/ui/report/ReportHistoryScreen.kt`
**iOS file:** **MISSING** (lives partially inline on `HealthReportView`).
**Status:** Missing as a separate screen.

**Android has:**
- TopAppBar "Report history" + back.
- LazyColumn of report rows backed by Room Flow.
- Each row: 3 IconButtons (Open, Share, Delete) — minimum 48dp touch targets.
- Delete AlertDialog with confirmation.
- Two-step delete (file then Room row).
- Toast for non-critical errors.

**Gaps:**
- [ ] Missing entire screen and per-row Open/Share/Delete actions.
- [ ] Missing tap-through to open a stored PDF.

---

### 20. BiometricLockScreen
**Android file:** `…/ui/lock/BiometricLockScreen.kt`
**iOS file:** **MISSING**
**Status:** Missing entirely.

**Android has:**
- Full-screen lock gate replacing AuraApp when `biometricEnabled=true` and session not unlocked.
- Centered Surface circle (96dp, primaryContainer) with 44dp lock icon.
- Headline "AuraHealth is locked" + subtitle.
- "Unlock" Button (52dp, fingerprint icon).
- Auto-triggers `BiometricPrompt` on mount and on `ON_START`.
- Error text below button on cancel/lockout.
- `ALLOWED_AUTHENTICATORS` = BIOMETRIC_STRONG | DEVICE_CREDENTIAL (PIN/pattern fallback).
- `biometricAvailability(context)` exposed for Settings to know whether to enable the toggle.
- AppLockController + `suppressNextRelock()` plumbing for camera/gallery/HC sibling activities.

**Gaps:**
- [ ] Missing: **Entire lock gate.** iOS has a Settings toggle but no LAContext-backed gate, no LocalAuthentication wiring.
- [ ] Missing: **suppress-next-relock pattern** for share-sheet, camera, photo picker.

---

### 21. OnboardingScreen
**Android file:** `…/ui/onboarding/OnboardingScreen.kt`
**iOS file:** **MISSING**
**Status:** Missing entirely.

**Android has:**
- 6-step wizard (Welcome / Notifications / Location / Health Connect / Conditions / Ready).
- Top step indicator: 6 4dp pill segments (primary when ≤current, surfaceVariant otherwise).
- WelcomeCard — auraHeroGradient `Box` (52dp white-circle waving-hand icon, headline + body in white).
- PermissionCard (×3) — 56dp primary-container icon tile + headline + rationale + Allow Button OR "Granted — you're all set" check row.
- HealthConditionsStepCard — health-and-safety icon tile + name `OutlinedTextField` + Add Button + `FlowRow` of removable `InputChip`s for each saved condition.
- ReadyCard — gradient with check icon.
- Bottom row: "Skip for now" TextButton (steps 1..N-2) + "Next"/"Start tracking" Button.
- Persists `onboardingComplete=true` in DataStore on finish.

**Gaps:**
- [ ] Missing: **Entire onboarding flow.** iOS launches straight into RootView.
- [ ] Missing: **Step indicator pills.**
- [ ] Missing: **Welcome / Permission / HC / Conditions / Ready cards.**
- [ ] Missing: **Inline Health-Connect (HealthKit equivalent) permission grant.**
- [ ] Missing: **Inline Health-Conditions add flow.**
- [ ] Missing: **DataStore-style "onboardingComplete" persistence.**

---

### 22. SettingsScreen
**Android file:** `…/ui/settings/SettingsScreen.kt`
**iOS file:** `…/Features/Settings/SettingsView.swift`
**Status:** Partial — visual hierarchy and biometric availability missing.

**Android has:**
- TopAppBar "Settings" + back.
- AppearanceCard — "Appearance" + `SingleChoiceSegmentedButtonRow` (System / Light / Dark) with active check icon and inactive sun/moon/brightness icons. Snackbar with Retry on theme save error.
- BiometricLockCard — Card with fingerprint primary-container icon-tile, dynamic subtitle (Active / setup-hint / unavailable), Switch (disabled if no enrolled biometrics, but always toggleable when on).
- MedicationRemindersCard — global Switch.
- SettingsNavCard rows with chevron right: Demographic profile (Person icon) / Health data (Favorite icon) / Health conditions (HealthAndSafety icon).

**iOS has:**
- `Form` with sections: Profile (Demographic profile + Health conditions NavLinks) / Health data (Apple Health integration NavLink) / Privacy (Lock with Face ID Toggle) / Reminders (Medication reminders Toggle) / Appearance (Theme `Picker`) / About NavLink to a "About Aura" placeholder.

**Gaps:**
- [ ] Missing: **SegmentedButton for theme** with active-check vs inactive-icon affordance — iOS uses a plain `Picker`.
- [ ] Missing: **Biometric availability gating** — iOS Toggle is always tappable regardless of LAContext support; Android disables when `BiometricAvailability.NoneEnrolled`/`Unavailable` and surfaces an explanatory subtitle.
- [ ] Missing: **Theme save error snackbar with Retry.**
- [ ] Missing: **Per-card icon tile + chevron right** for nav rows — iOS uses default `Label` styling.
- [ ] Wrong direction: iOS has an "About" section that doesn't exist on Android.

---

## Cross-cutting gaps

### Theme / typography / density
- **Severity gradient is faithful** — iOS `AuraSeverity.scale` matches Android's 10 hex codes exactly (mint→coral). Good.
- **Severity application is very different.** Android paints severity onto: severity-edge stripes on cards, slider tracks, slider thumbs, segmented snap rows, large display-large-72sp severity numerals on LogSymptom hero, the SeverityHero gradient on LogDetail (`AuraInk → primary → severity`), the SeverityRing on Home insights. iOS only uses it inside `SeverityPill` (small chip). Most surfaces where Android paints severity, iOS paints nothing or `AuraPalette.primary`.
- **Material 3 colour roles ported faithfully** — `AuraPalette` mirrors Android's tokens 1:1 (primary, primaryContainer, surface, surfaceVariant, outline, severityScale, surface containers low/medium/high/highest). Good.
- **Typography is meaningfully different.** Android uses Plus Jakarta Sans + JetBrains Mono. iOS deliberately drops these for SF Pro per the comment in `AuraTypography.swift`. The mono family is *load-bearing* on Android — every quantitative readout (timestamps on history rows, severity 72sp value, "Lasted Xd Yh" pill, mono "Generated …" timestamps on report, mono "ON DEVICE ONLY" pill, mono labels on hero eyebrows like "GEMINI · PRIVATE" / "OFFLINE · PDF" / "THIS WEEK") uses `AuraMonoFamily`. iOS only uses `Font.system(.body, design: .monospaced)` in one constant (`metricSmall`) and never actually applies it. The brand is losing its "clinical" feel because of this.
- **Density is much sparser on iOS.** Android packs more into each card: 4–10dp internal spacing, FlowRows of chips inline on log rows, multiple stat blocks side-by-side. iOS is `.insetGrouped` Form/List driven which is more spacious by default and feels less info-dense. Multiple Android cards become single iOS rows.
- **Hero gradient (`auraHeroGradient`)** appears on Home hero, Analysis intro, Onboarding welcome+ready, AnalysisHistory empty, AnalysisDetail hero, Report hero. iOS Home hero uses `LinearGradient([primaryContainer, secondaryContainer])` but no other surface uses any gradient. The whole "AuraInk → Primary → Severity" 3-stop hero treatment is missing on iOS.

### Navigation / cross-tab flow
- Android uses `NavigationSuiteScaffold` with a single shared NavHost. iOS uses iOS-conventional per-tab `NavigationStack`. That's a defensible iOS-native choice, but specific deep-link/cross-tab flows that do exist on Android need consideration:
  - "Generate report" from AnalysisDetail (Android pushes onto the same back stack; iOS would need to push within the Analysis tab).
  - DoctorAnnotationBadge tap from LogDetail to DoctorVisitDetail (Android works via back stack push). On iOS, `NavigationLink` from a LogDetail in the Symptoms tab to a DoctorVisitDetail in the Doctor tab would either need cross-tab navigation or duplicating the destination view. Not implemented either way.
  - DeepLink targets (notification-tap → AnalysisDetail; HealthDataSettings system-rationale intent) — iOS would need URL scheme + scene handling. Currently absent.

### Missing platform integrations
- **HealthKit** — iOS has zero HealthKit wiring. Android's full HealthConnect integration covers ~10+ metric types (steps, heart rate, sleep, body, vitals categories). The existing iOS `HealthMetric` is mock-only.
- **Camera + photo library** — iOS has no PHPicker / UIImagePickerController integration; the LogSymptom photo flow doesn't exist.
- **Location + weather** — iOS has no CLLocationManager wiring and no weather/AQI fetch on save.
- **Notifications** — iOS has no UNUserNotificationCenter wiring; medication reminders cannot fire, analysis-complete can't post.
- **LocalAuthentication / Face ID** — iOS Settings has the toggle but no LAContext gate exists.
- **PDFKit preview** — iOS has no PDF generation or preview wiring; the entire HealthReport flow is skeleton only.
- **Share sheet** — iOS has no `UIActivityViewController` integration for sharing the PDF.
- **Markdown renderer** — iOS uses SwiftUI `Text(.init(string))` which only handles inline `**bold**`/`*italic*`/links. Android's `MarkdownRenderer.kt` handles headings, bullets, numbered lists. Analysis summaries will render flat on iOS.

### Specific charts/visualizations missing
- 7-day bar chart on Home Insights (canvas with rounded bars + gradient).
- Severity ring SVG-style donut.
- Per-Health Connect-metric 7-day sparkline cards.
- Trends preview line chart on Home.
- Trends fullscreen multi-series line chart with axis labels.
- Per-metric fullscreen line/bar chart with hold-to-inspect.
- PDF page rendering thumbnails.

### Severity slider treatment
Android's SeveritySlider is a critical brand surface — 72-pt mono numeric, severity-tinted, with eyebrow "SEVERITY", auto label (Mild/Moderate/Severe), gradient track, segmented snap row, scale labels at the bottom. iOS uses a stock `Slider` with a small `SeverityPill` next to "Severity". This is the single biggest visual identity gap on the editing flow.

### Photo galleries and capture
Photo capture (camera or gallery) is a 3-photo-cap flow on Android with thumbnail strip, FileProvider URIs, AlertDialog rationale, encryption-in-storage, and read-only fullscreen gallery on detail. **None of this exists on iOS.**

### Cards on Home
Android Home stack: GreetingRow → HeroCard (gradient, mono "THIS WEEK") → InsightsDashboard (severity ring + StatBlocks + bar chart) → TrendPreviewCard → HealthDashboardSection (collapsible, per-metric cards w/ sparklines) → QuickActionCards (full-width with icon-tile + chevron-right) → Recent rows. iOS stack: heroCard → metricsSection (horizontal scroll, no charts) → analysisInsightCard → ongoingOrRecentSection → quickActionsGrid (2-col tiles, no chevrons). The two are structurally and visually different.

### Dose-event history feed
Android shows 30-day rolling dose history with Pending/Snoozed/Taken/Missed pills, inline action buttons, snooze-until timestamps. iOS shows none of it.

### Linked-data sections
Android exposes:
- "Reviewed & cleared" + "Issues raised" sections on DoctorVisitDetail (rich, navigable).
- DoctorAnnotationBadge on LogDetail.
- "Health data considered" chip strip on AnalysisDetail.
- "Group under condition" picker on LogSymptomScreen.

iOS exposes: **none of the above.** This is the connective tissue of the AI pipeline and is entirely missing.

### Filter chips, context tags
Android uses `FilterChip` (with check leading icon) + `InputChip` (dismissible) extensively: log-symptom context picker, history filter sheet tags + active-filter chips, onboarding conditions chip row, medication weekday chips. iOS reproduces the LogSymptom context tags via a custom `FlowLayout` + `TagChip` button, but ActiveFilterChipRow + Weekday FilterChips are missing.

### Date pickers vs the iOS DatePicker styling
Android uses Material `DatePickerDialog` opened from custom pill buttons (LogSymptom, History From/To, Analysis DOB, Report). iOS uses SwiftUI `DatePicker` rows directly inside Forms, which renders inline as a tappable row that pops a wheel. The visual feel is dramatically different — Android's "pill button → modal" pattern is more deliberate and matches the "show a picker only when needed" mental model.

---

## Severity ranking

### Critical (app feels broken / unusable)
- **Trends tab is non-functional** — `Charts` placeholder with no controls, no overlays, no range. The headline feature is visibly broken vs Android.
- **DoctorVisitDetail / DoctorVisitEditor** — the cleared-logs and diagnoses-with-linked-logs flow is completely absent. Without it, the Doctor tab has no purpose.
- **HealthMetricDetail screen missing** — Home metric cards are tappable on Android into a fullscreen detail; on iOS the cards aren't even links.
- **Onboarding flow missing** — first-launch experience does not exist.
- **BiometricLock gate missing** — Settings has a toggle but tapping it does nothing functional.
- **PDF report generation + preview + share missing** — clicking "Generate report" runs a 1.2s fake delay.
- **Photo attachments missing** — both capture and detail-view gallery.
- **Medication 30-day dose history missing** — only the reminder list exists.
- **HealthKit integration missing** — the entire health-data backbone is mock data.

### High (visible feature parity blocker)
- **History filter sheet + active-filter chip row + search bar.**
- **HomeInsights dashboard (severity ring + bar chart + stat blocks).**
- **SeveritySlider 72-pt readout + segmented row + gradient track on LogSymptom.**
- **SeverityHeroCard on LogDetail.**
- **AnalysisDetail GuidanceHero + NhsReferenceCard + HealthDataConsideredCard + LinkedLogsFooter.**
- **Analysis Runner ProfileCard (DOB + age range) + IntroCard hero + markdown live result + NHS disclaimer.**
- **DoctorAnnotationBadge on LogDetail + cross-tab nav into Doctor visit.**
- **Group-under-condition picker on LogSymptom.**
- **Health Conditions editor dialog (currently just read-only).**
- **HealthDataSettings: connect/disconnect, per-row Grant, category grouping.**
- **Medication editor: weekly day chips, one-off date picker.**

### Medium (polish, secondary screens)
- **Mono-family ramp** — restoring JetBrains Mono (or `Font.system(design: .monospaced)`) for quantitative readouts.
- **Custom date+time pill buttons on LogSymptom** vs inline iOS DatePicker.
- **GreetingRow without timestamp salutation** — Android header is more "brand surface"; iOS "Good morning" is fine but loses brand voice.
- **Section count chips on history.**
- **MetricsCard sparklines on Home.**
- **TrendPreviewCard between hero and Health Data.**
- **Inline trash-icon delete on doctor list.**
- **Inline Edit/Delete buttons on medication reminder cards.**
- **Theme picker SegmentedButton vs Picker.**
- **Settings biometric availability gating.**
- **Severity edge stripe on history rows.**
- **Tag chip flow row inline on each history card.**

### Low (nice-to-have)
- **Cascade-warning dialog copy** ("Linked symptoms will be un-cleared …").
- **"ON DEVICE ONLY" pill, "GEMINI · PRIVATE", "OFFLINE · PDF" mono eyebrows.**
- **Empty-state custom illustrations** (gradient circle with icon) vs `ContentUnavailableView`.
- **Snackbar with Retry pattern** (theme save errors, delete errors).
- **AppLockController suppress-next-relock plumbing.**
- **DeepLinkEvents + notification deep-links into AnalysisDetail and HealthDataSettings.**
- **Step indicator pill row in onboarding.**
- **Per-card "What goes here?" helper card on Conditions screen.**
- **Hidden-cleared-count subtitle on report toggle.**

---

### Files referenced
- Android UI root: `/Users/steffanthomas/Projects/c-24053582-24053582-mob-dev-portfolio/4-application/app/src/main/java/com/example/mob_dev_portfolio/ui/`
- iOS UI root: `/Users/steffanthomas/Projects/AuraHealthCrossPlatform/aura-health-cross-platform/Aura/Aura/Features/`
- Android theme palette / severity scale: `…/ui/theme/Color.kt`
- iOS theme palette / severity scale: `…/Aura/Aura/DesignSystem/AuraColor.swift`
- iOS typography: `…/Aura/Aura/DesignSystem/AuraTypography.swift` (note the explicit comment dropping Plus Jakarta Sans + JetBrains Mono)
- iOS root tab shell: `…/Aura/Aura/Navigation/RootView.swift`
- Android AuraApp + nav graph: `…/ui/AuraApp.kt`, `…/ui/navigation/Routes.kt`