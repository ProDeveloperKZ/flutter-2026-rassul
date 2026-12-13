# Practice 15 — GitHub Profile Audit, Warm-Up Log & Oral Practice Notes

## Level 1 — Honest 90-Second Audit of `@ProDeveloperKZ`

Inspected `https://github.com/ProDeveloperKZ` via GitHub API / browser before polishing:

### Current state observed
- **Display name:** `caskash` *(recommended change: update to `Rassul`)*
- **Bio:** `this git created executively for uni-tasks` *(recommended change: `Flutter developer · KBTU · 2026`)*
- **Location:** `Almaty, Kazakhstan` *(clear and accurate)*
- **Repositories:** `travel-planner` (public, description + 3 topics `flutter`, `dart`, `provider`, 6 merged PRs, signed Releases `v1.0.0` & `v1.0.1`) and `flutter-2026-rassul` (public course repository `practice_07`–`practice_15` + Practice 14 `v1.0.1` Release).

### What a 90-second reviewer sees first & action items for Rassul
1. On github.com -> **Edit profile**: change display name from `caskash` to **`Rassul`**, upload a real profile photo, and set bio to **`Flutter developer · KBTU · 2026`**.
2. Click **Customize your pins** and pin **`ProDeveloperKZ/travel-planner`** and **`ProDeveloperKZ/flutter-2026-rassul`** at the top.
3. Contribution graph note: commits span October 19 (`practice_07`) through December 13 (`practice_14`, `travel-planner`, `practice_15`), avoiding a single-night dump; however, finishing practices weekly avoids clustering large batches at term end — this observation itself is part of the `Decisions` mindset going forward.

---

## Classmate 90-Second Swap & Reviewer Feedback *(To Fill After Live Session)*

- **Private browser self-test (90s timer):**
  - *What was clear above the fold:* `travel-planner` title, one-sentence summary, two Pixel 7 screenshots (`list.png` and `offline.png`), `USE_FAKES=true` run command, and `v1.0.1` Release APK.
  - *What still needed fixing on GitHub web:* profile display name (`caskash` -> `Rassul`) and bio (`university tasks` -> `Flutter developer · KBTU · 2026`).
- **Classmate profile swap (90s timer + 3 questions to ask them):**
  - Classmate handle: `[to fill in session]`
  - Three questions prepared for their repo: (1) Why does your repository interface improve AAA tests? (2) Show where your timeout and error mapping live. (3) What happens on rotation or offline cold launch?
- **Two CV reviews ("What would you ask me first?"):**
  - Reviewer #1 (developer): `[record exact first question after showing docs/cv.pdf]`
  - Reviewer #2 (non-developer): `[record exact first question after showing docs/cv.pdf]`

---

## Level 3 & 5 — Voice Recording Self-Check *(To Complete Out Loud)*

Target: answer random questions (`1`–`20`) under **40 seconds** in **3 crisp sentences** without opening slides (`★` starred questions first: `Q10`, `Q12`, `Q14`, `Q19`), and tell one of the three stories from `INTERVIEW.md` under **90 seconds**.

- Recorded 5 spoken answers (phone voice memo): `[ ] Done`
- Filler / long pause #1 noticed to cut: `[write concrete phrase after listening]`
- Answer that drifted past 3 sentences to tighten: `[write question # after listening]`

---

## Level 4 — Live-Coding Warm-Up Tracker (Three Repositories/Folders Completed)

Starter working implementations and verified tests live in [`warmups/`](warmups/):
- `warmups/warmup_1_counter` — `CounterModel extends ChangeNotifier`, `ChangeNotifierProvider` above `MaterialApp`, 2 screens (`watch` in `build`, `read` in `onPressed`), unit + widget tests.
- `warmups/warmup_2_fake_list` — `FakeItemRepository({this.fail})`, `sealed class ItemsState` (`Loading`, `Error`, `Empty`, `Data`) rendered in one exhaustive `switch`, `ItemsModel(repo)`, Retry button, unit + widget tests.
- `warmups/warmup_3_form` — 2-field `Form` + `GlobalKey<FormState>`, controllers created and disposed in `State`, pure-function validators (`validateEmail`, `validateBudget`), plain unit + widget tests.

### Your timed 20-minute rehearsal log *(To Complete From Empty `flutter create`)*

| Attempt | Goal | Time Used | Where Stalled / Minute 18 Verbal Plan |
| --- | --- | --- | --- |
| Warm-up 1 (Counter) | Complete in <= 20 min | `[__ min]` | `[e.g. remember Provider above MaterialApp]` |
| Warm-up 2 (Attempt #1) | Complete in <= 20 min | `[__ min]` | `[e.g. exhaustively switch on sealed state]` |
| Warm-up 2 (Attempt #2, +2 days) | Repeat without notes | `[__ min]` | **Difference (`Attempt 1 - Attempt 2`):** `[__ min faster]` |
| Warm-up 3 (Form + Validators) | Complete in <= 20 min | `[__ min]` | `[e.g. controller disposal & validator return null]` |
