# QPaper (com.quantumpaper) — Feature Discovery Report

> Analysis only. No source code, assets, images, logos, text content, question papers or book
> content is reproduced. No API keys, secrets, tokens or credentials are reported.
> API operations are described as paths + abstract data shapes only.

---

## A. App summary

QPaper is an Android app (label "QPaper") for teachers that combines a **question-paper
generator**, a **worksheet generator**, a **screen/camera video-recording tool**, and a
**content store** that distributes other educational apps (subject-wise, publisher-wise,
standard-wise) as downloadable ZIP packages. The store covers standards 8–12 with Science /
Commerce streams and multiple publishers, with Gujarati and English media. Access is gated by
a mobile-number + OTP login with an optional password, and roles (student/parent vs teacher).
Monetisation is entirely server-side and web-based (wallet, price list, external store pages) —
there is no in-app billing SDK. Architecturally it is a **hybrid**: the store module is normal
Kotlin/Java + Room + Retrofit, while the generator module's UI and logic are **not present in
the DEX at all** — they are driven from a native library (`libqp.so`) with PDFium/FreeType for
rendering. The app is **not ProGuard/R8-obfuscated** (class, method and resource names are
readable). Version 9.8.4.0 (code 9840), minSdk 26, targetSdk 36.

---

## B. Tech stack and libraries

| Area | Technology | Evidence | Confidence |
|---|---|---|---|
| Language / VM | Kotlin + Java on ART; 4 DEX files (~57 MB code) | dex dump | High |
| Native | `libqp.so` (custom engine, JNI), `libmodpdfium`/`libjniPdfium` (PDF render), `libmodft2` (FreeType), `libmodpng` | split APK `lib/arm64-v8a/` | High |
| Obfuscation | None visible — readable names throughout; native module partially opaque | jadx output | High |
| Not used | Not Flutter, not React Native, not a pure WebView shell | manifest + dex | High |
| WebView | Used for Help / Notifications / Price pages, and a `webViewK` inside the generator shell | `QHelp`, `activity_kselection` | High |
| Networking | Retrofit 2 + OkHttp 3 (+ RxJava call adapters) | `retrolib/QuantumApi`, `Lretrofit2/*` | High |
| JSON | Gson (`@SerializedName` models) | `store/model/*.java` | High |
| Async | RxJava 2, Kotlin coroutines/Flow | `io.reactivex`, `kotlin/coroutines` | High |
| Local DB | Room (SQLite) `app_database`, DAO `AppDao`, migration 1→2, `MultiInstanceInvalidationService` | `room/db`, manifest | High |
| Background | WorkManager (SystemJob/Alarm services in manifest) | manifest | High |
| Push / analytics | Firebase Cloud Messaging, Firebase Analytics, Firebase Installations, Datatransport/CCT; Play Services measurement + install-referrer | manifest components | High |
| Image loading | Glide (OkHttp integration) **and** Picasso | manifest meta-data + `PicassoProvider` | High |
| Video playback | ExoPlayer/Media3 (`exo_*` strings) + a hand-rolled `MediaPlayer`/SurfaceView player (`QVideoPlayerActivity`, `VideoControllerView`) | classes + layouts | High |
| Camera | CameraX (`androidx.camera.extensions`), custom `RoundedCameraPreview`, `FixedAspectRatioFrameLayout` | classes | High |
| Media capture | `MediaRecorder`-style settings (encoder/fps/bitrate/format), MediaProjection foreground service for screen record | `cd_pref_*` arrays, manifest FGS type | High |
| Crop / pick / permissions | uCrop, `com.github.dhaval2404.imagepicker`, Dexter | manifest | High |
| UI | Material Components, Navigation Component, TabLayout/ViewPager, Preference lib, SwipeRefreshLayout, in-house `TouchImageView` | layouts/menus | High |
| PDF | Native PDFium + FreeType; PDF created/previewed natively | native libs + `activity_pdf` | High |
| Misc | `org.apache.http.legacy` (optional), slf4j strings, **JUnit test code shipped in release DEX** | manifest + dex | High |
| Ads / IAB | **No** ads SDK, **no** Play Billing, no third-party payment SDK | class scan = 0 hits | High |

---

## C. Permissions

| Permission | Likely purpose | Evidence | Confidence |
|---|---|---|---|
| `INTERNET` | Store API, content download, WebView help pages | manifest + Retrofit | High |
| `ACCESS_NETWORK_STATE` / `ACCESS_WIFI_STATE` | Offline detection ("You're offline" state), download gating | manifest + `NetworkChangeReceiver` | High |
| `FOREGROUND_SERVICE` + `FOREGROUND_SERVICE_MEDIA_PROJECTION` | Persistent screen-recording service | manifest (`TheScreenRecordService`, type `mediaProjection`) | High |
| `FOREGROUND_SERVICE_DATA_SYNC` + `DATA_SYNC` FGS type | Persistent download service with progress notification | manifest (`DownloadService`) | High |
| `CAMERA` | Face-cam overlay while recording video lessons | manifest + camera settings screens | High |
| `RECORD_AUDIO` | Narration/audio in recorded video | manifest + `cd_key_record_audio` | High |
| `POST_NOTIFICATIONS` | Download progress, push marketing/update notifications | manifest + FCM service | High |
| `RECEIVE_BOOT_COMPLETED` | Reschedule WorkManager jobs after reboot | manifest (WorkManager receiver) | High |
| `VIBRATE` | Notification/interaction haptics; also used as a dummy permission on API 30+ | manifest + `QHelp` static block | Medium |
| `WAKE_LOCK` | Keep device awake during download/record | manifest | High |
| `READ/WRITE_EXTERNAL_STORAGE` + `WRITE_INTERNAL_STORAGE` + `requestLegacyExternalStorage` | Saving generated PDFs/videos on pre-scoped-storage devices | manifest + `QMain.BASE_PATH` | High |
| `com.android.vending.CHECK_LICENSE` | Play licensing check | manifest | High |
| `BIND_GET_INSTALL_REFERRER_SERVICE` | Install referrer attribution | manifest | High |
| `c2dm.permission.RECEIVE` | FCM legacy delivery | manifest | High |
| `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX 13+ unexported receiver protection | manifest | High |

---

## D. Screen inventory + navigation map

### Generator module — `future.quantumpaper.aione.papergenerator`

| # | Component | Type | Observed / inferred purpose | Evidence | Confidence |
|---|---|---|---|---|---|
| G1 | `QMain` | Activity (launcher) | Splash (`activity_main`), creates `QUANTUMPAPER/Apps` data dir, checks an **embedded expiry date**, then either enters the generator or blocks with a forced Play-Store update dialog | manifest, `QMain.java` | High |
| G2 | `TheKSelection` | Activity | Main paper-composition shell: hamburger drawer, header with **marks pattern** display, `sliderContainer` progress slider, `webViewK` content area, marks keypad (1–5, `A/A`, `a+a`, `M'`), floating **PDF** and **video-lecture** FABs | `activity_kselection` layout | High |
| G3 | `ThePaper` | Activity | Paper rendering step (has native entry `l(int)`) | dex JNI symbol | Medium |
| G4 | `ThePreview` | Activity | **Video/annotation studio**: record–stop, chronometer, camera start/stop, pen/highlighter/brush palette, prev/next page, share, play | `activity_preview` layout, `menu_preview` | High |
| G5 | `TheWorksheet` | Activity | Worksheet generator: per-question line count, question stepper, "Auto SET", SAVE, share solution, settings dialog | `activity_worksheet`, `ws_dialog_setting` | High |
| G6 | `QVideoPlayerActivity` | Activity (landscape) | Plays generated/recorded videos with a custom controller | class + manifest | High |
| G7 | `QHelp` | Activity | WebView for Help / Notifications / Price pages (URL set statically by caller) | `QHelp.java`, `web_help` | High |
| G8 | `QFileExplorer`, `TheFileExplorerActivity` | Activities | In-app file browser for generated output | manifest, `fx_*` layouts | High |
| G9 | `TheLogin` | Activity | Mobile number → "Login With OTP" | `activity_login`, runtime | High |
| G10 | `TheLoginVerifyOTP` | Activity | Enter OTP, log in (also used as password-reset path per manifest label) | `activity_login_verify_otp` | High |
| G11 | `TheSignUpProfession` | Activity | Role pick + **Standard / Medium / Group / Subject / Teaching Medium** | `activity_signup_profession` | High |
| G12 | `TheSignUp` | Activity | Contact details: name, mobile, school/institute, pincode, area, taluka, district, state | `activity_signup` | High |
| G13 | `TheSignUpProfessionPassword` | Activity | OTP + set/re-enter password (min 8 chars) + Done | `activity_signup_profession_next` | High |
| G14 | `TheTimeActivity` | Activity | Device date/time sanity check (launch order observed at runtime) | runtime `dumpsys` | Medium |
| G15 | `QTheResetTime` (`More/`) | Activity | "Reset your date/time and restart" recovery screen | `activity_reset_time`, strings | High |
| G16 | `TheCameraSettingActivity` | Activity | Face-cam overlay: front/back, round/square/rectangle/vertical, size, position (left/right/bottom), side-by-side | `cm_*` layouts, `cm_pref_camera` | High |
| G17 | `TheRecordingSettingActivity` | Activity | Encoder, resolution, FPS, bitrate, output format, audio source, audio on/off | `cd_pref_recoding` + `cd_pref_*` arrays | High |
| G18 | `TheProfileActivity` | Activity | Profile screen (image pick + crop via ImagePicker/UCrop) | `cm_activity_profile`, `cm_profile_select_layout` | Medium |
| G19 | `ThePermissionActivity` | Activity | Runtime permission explanation screen | manifest label | High |
| G20 | `TheScreenRecordService` | Service (FGS `mediaProjection`) | Persistent screen recording | manifest | High |
| G21 | `TheAppKillDetectionService` | Service (`stopWithTask=false`) | Keeps detecting/respawning after task removal | manifest | High |
| G22 | `TheNotificationReceiver` | Receiver | "Stop recording" action from the recording notification | class code | High |

### Store module — `future.qp.store`

| # | Component | Type | Purpose | Evidence | Confidence |
|---|---|---|---|---|---|
| S1 | `NewHomeActivity` / `FireNewHomeActivity` | Activity (exported) | Store shell: toolbar, navigation drawer, **bottom nav (Store / My Apps / Notification)**, connectivity receivers, FCM token registration, download service binding | manifest + runtime | High |
| S2 | `FragmentStore` | Fragment | Standard chips + swipe-refresh app list grouped by standard-medium-publisher | `qpas_fragment_store`, runtime | High |
| S3 | `FragmentMyApps` | Fragment | Downloaded apps; empty state "No app downloaded yet!" | `qpas_fragment_my_apps`, runtime | High |
| S4 | `FragmentNotifications` | Fragment | Notification feed (image + title + description) persisted in Room | `qpas_fragment_notifications`, runtime | High |
| S5 | `TheAppDetailActivity` / `FireAppDetailActivity` | Activity | Icon, name, publisher, version, size, download count, **Install** button, screenshot pager, description | `qpas_activity_app_detail`, runtime | High |
| S6 | `TheDownloadedAppDetailActivity` | Activity | Detail + open/update/uninstall for an already-downloaded app | class + layout | Medium |
| S7 | `TheScreenshotViewer` | Activity | Full-screen screenshot gallery with pager + depth transform | class + layout | High |
| S8 | `DownloadService` | Service (FGS `dataSync`) | Queue → download with resume/range → extract ZIP → update Room stage → progress notification | class code | High |
| S9 | `QPFirebaseMessagingService` | Service | Push → local notification (with image); can **remotely rewrite the API base URL** via a payload field | class code | High |

### Navigation map

```mermaid
flowchart TD
    QMain["QMain (splash + expiry gate)"] -->|not expired| TK["TheKSelection<br/>paper composition shell"]
    QMain -->|expired| UPD["Forced Play-Store update dialog"]
    TK --> LOGIN["TheLogin (mobile + OTP)"]
    LOGIN --> OTP["TheLoginVerifyOTP"]
    OTP --> SIGNUP1["TheSignUpProfession<br/>role / std / medium / group / subject"]
    SIGNUP1 --> SIGNUP2["TheSignUp (contact details)"]
    SIGNUP2 --> SIGNUP3["TheSignUpProfessionPassword<br/>OTP + password"]
    SIGNUP3 --> TK
    LOGIN -->|guest / existing| TK

    TK --> PAPER["ThePaper (render)"]
    TK --> PDF["PDF output / PDF settings dialog"]
    TK --> PREV["ThePreview (record video + annotate)"]
    TK --> WS["TheWorksheet (worksheet builder)"]
    PREV --> VIDSET1["TheCameraSettingActivity"]
    PREV --> VIDSET2["TheRecordingSettingActivity"]
    PREV --> TITLE["Set Video Title dialog"]
    PREV --> PLAYER["QVideoPlayerActivity"]
    WS --> WSDLG["Worksheet settings dialog"]
    TK --> FEX["QFileExplorer / TheFileExplorerActivity"]

    TK --> DRAWER["Navigation drawer"]
    DRAWER --> HELP["QHelp (WebView)"]
    DRAWER --> PRICE["QHelp — price page"]
    DRAWER --> WALLET["External browser — wallet top-up"]
    DRAWER --> STOREX["External browser — book store"]
    DRAWER --> CONTACT["Contact dialog"]
    DRAWER --> STORE["Book Store (NewHomeActivity)"]

    STORE --> ST["FragmentStore"]
    STORE --> MA["FragmentMyApps"]
    STORE --> NT["FragmentNotifications"]
    ST --> DET["TheAppDetailActivity"]
    DET --> DL["DownloadService (queue → download → extract)"]
    DET --> SHOTS["TheScreenshotViewer"]
    MA --> DDET["TheDownloadedAppDetailActivity"]
    NT --> HELP
    FCM["FCM push"] --> NT
```

---

## E. Feature inventory

| ID | Module | Feature | Description | User flow | Evidence | Confidence | Priority |
|---|---|---|---|---|---|---|---|
| F01 | Onboarding | Splash + hard expiry gate | Startup checks a hard-coded validity date; if past, shows a non-dismissible "update" dialog that opens the Play Store and exits | Launch → expiry check → enter or force-update | `QMain.java` (bytecode) | High | MVP |
| F02 | Onboarding | Permission primer | Explains/requests camera, mic, storage before recording | First record → `ThePermissionActivity` → system dialogs | manifest label + `Dexter` | High | MVP |
| F03 | Auth | Login with OTP | Mobile number → OTP → session token stored in prefs | `TheLogin` → `TheLoginVerifyOTP` → session | layouts + `SimplePref.get_user_token` | High | MVP |
| F04 | Auth | Registration with role + teaching profile | Choose profession (Student/Parents/Other vs Teacher/Faculty), standard, medium, group, subject, teaching medium | `TheSignUpProfession` → `TheSignUp` → `TheSignUpProfessionPassword` | 3 signup layouts | High | MVP |
| F05 | Auth | Password set/reset | 8-char minimum password, re-entry, OTP confirmation | End of signup | `activity_signup_profession_next` | High | Phase2 |
| F06 | Auth | Guest entry | "NOT NOW" guest button + terms checkbox exists in a layout | Unclear — layout not referenced from DEX | `activity_main_next` | Low | Phase2 |
| F07 | Paper Generator | Composition shell | Drawer + header showing current **marks pattern** (e.g. `[3,4,0,0]`) + content area + marks keypad + two FABs | Open app → compose | `activity_kselection` | High | MVP |
| F08 | Paper Generator | Marks / question-type keypad | Buttons 1–5 (marks), `A/A` (either-or), `a+a` (both parts), `M'`, left/right steppers, pattern readout | Tap to build the paper's mark structure | `activity_kselection` IDs | High | MVP |
| F09 | Paper Generator | Chapter/question slider | `sliderContainer` shows selection progress across the paper (header / selected / remaining / footer / blank pages) | Select questions → slider updates | layout + notification diagram (runtime) | High | MVP |
| F10 | Paper Generator | Live PDF preview | Shows how many pages the current selection will produce, before generating | Select → live preview updates | runtime notification content (paraphrased) | High | MVP |
| F11 | Paper Generator | PDF generation | Generates a PDF with header/footer, paper size, optional answer key / solution / OMR / worksheet / 4-paper-set | Tap PDF FAB → configure → generate | `pdf_dialog_title`, `activity_pdf`, native PDFium | High | MVP |
| F12 | Paper Generator | Header customisation | School name, standard+subject, exam title, chapter list, total marks, date, time, footer text | PDF settings dialog | `pdf_dialog_title` | High | MVP |
| F13 | Paper Generator | Paper size | Minimum page size A4, A4/2, A4/3 (also `A4`/`Legal` string pair) | PDF settings | `pdf_dialog_title`, `paper_size_*` | High | MVP |
| F14 | Paper Generator | Output variants | Answer Key, Solution, OMR Sheet, Worksheet, 4 Paper Set with optional theory shuffle, "Hide Poster", "QuePaper" small-space/small-title styles | Toggle in PDF settings dialog | `pdf_dialog_title` | High | Phase2 |
| F15 | Paper Generator | Set labelling | Sets A / B / C / AC / BC (`preview_title_*`) and groups A / B / Both (`group_*`) | Choose set structure | strings | Medium | Phase2 |
| F16 | Paper Generator | Save/share/print | Save PDF to `QUANTUMPAPER/Apps/`, share via `FileProvider`, open in external PDF viewer | Generate → SAVE/share | `FileProvider` authority, `pdf_save`, `ExpandableListAdapter` PDF-viewer intent | High | MVP |
| F17 | Worksheet | Worksheet builder | Per-question line counts, question stepper (prev/next), "Auto SET", SAVE, share solution | Open worksheet → adjust lines → save | `activity_worksheet` | High | Phase2 |
| F18 | Worksheet | Line-per-mark rules | Theory and MCQ default lines per mark (1–5 marks → seekbars 1–30 … 1–150), "More Settings" | Worksheet settings dialog | `ws_dialog_setting` | High | Phase2 |
| F19 | Video | Record video lesson | Record the paper walkthrough with optional narration and optional face-cam overlay | Preview screen → record → stop | `activity_preview`, FGS mediaProjection | High | Phase2 |
| F20 | Video | Face-cam overlay | Front/back camera, round/square/rectangle/vertical shape, size presets, position left/right/bottom, side-by-side, full-screen size | Camera settings screen | `cm_controls_camera_*`, `cm_pref_camera` | High | Phase2 |
| F21 | Video | Recording quality | Encoder (H264/HEVC/VP8/…), resolution 240p→1080p or default, FPS 24–60 or default, bitrate Auto→12 Mbps, output MP4/3GPP/WEBM, audio source DEFAULT/CAMCORDER/MIC, record-audio on/off | Recording settings screen | `cd_pref_*` arrays | High | Phase2 |
| F22 | Video | Annotation tools | Pen / highlighter / colour brush palettes with stroke-fill-both modes, on-screen drawing over the preview | Toggle pen tool in preview toolbar | `ibtn_pen_*` IDs, `watermark_fill_stroke_*` | High | Phase2 |
| F23 | Video | Video title header | Set custom title composed of question title, a question unique-id, and the author's name, with live preview | "Set Video Title" menu | `preview_title_setting` | High | Phase2 |
| F24 | Video | Playback | Custom-controller video player (landscape), auto-play options after recording stops | Open recorded video | `QVideoPlayerActivity`, `recoder_setting.xml` | High | Phase2 |
| F25 | Store | Browse by standard | Chip row: All, 12th Sci, 11th Sci, 12th Comm, 11th Comm, 10th, 9th, 8th (server-driven) | Store → tap chip | runtime + `Std` model | High | MVP |
| F26 | Store | Browse grouped catalogue | Grouped list "Std (Medium) - Publisher" with numbered rows, icon, name, size, publisher | Scroll / tap group header | runtime + `AppResult` | High | MVP |
| F27 | Store | App detail + install | Version, size, download count, screenshots pager, description, Install → background download → extract | Tap row → detail → Install | runtime + `DownloadService` | High | MVP |
| F28 | Store | Download manager | Foreground service, queue, resume via HTTP Range, stage machine (queued/downloading/extracting/done/cancelled), progress notification | Install → notification progress | `Stage`, `DownloadService` | High | MVP |
| F29 | Store | My Apps | List of downloaded/installed content packages with empty state; update badge driven by version compare | Bottom-nav tab | `FragmentMyApps`, runtime | High | Phase2 |
| F30 | Store | Notifications feed | Persistent list of rich notifications (image, title, description, action URL), fetched from API and stored in Room | Bottom-nav tab | `QPNotification`, runtime | High | MVP |
| F31 | Store | Push notifications | FCM → big-picture local notification → deep-links into the store; foreground case just switches to the Notification tab | Receive push | `QPFirebaseMessagingService` | High | MVP |
| F32 | Store | Screenshot gallery | Full-screen swipeable screenshots with depth transform | Detail → tap screenshot | `TheScreenshotViewer` | High | Phase2 |
| F33 | Support | Help / price / notification pages | WebView screens loading server-hosted HTML pages | Drawer → HELP / App Price / Notifications | `QHelp`, `FireNewHomeActivity` | High | MVP |
| F34 | Support | Contact | Contact dialog → dial intent; separate WhatsApp deep link | Drawer → Contact Us | `contactUsDialog` | High | MVP |
| F35 | Support | Rate / share | Opens Play Store listing; share entry present but hidden | Drawer → Rate Us | `navRateUs`, menu `visible=false` | High | MVP |
| F36 | Support | Offline state | "You're offline — connect once" retry screen for the generator content | Airplane mode → screen appears | `dc_check_date.xml` | High | Phase2 |
| F37 | Settings | Drawer in generator | HELP, App Price, Add To Wallet, Communicate, Quantum Store (Book Store / Buy Book / Samsung Store), Files→Pdf | Open hamburger | `activity_main_drawer.xml` | High | Phase2 |
| F38 | Other | File explorer | Browse generated files inside the app's data folder | Drawer → Pdf / file explorer | `QFileExplorer`, `fx_*` | Medium | Later |
| F39 | Other | Profile | View/edit profile with image picker + crop | Profile screen | `TheProfileActivity`, ImagePicker/UCrop | Medium | Later |
| F40 | Other | Remote base-URL switch | A push payload field can silently rewrite the API base URL used by the store | Push received | `QPFirebaseMessagingService` | High | — (security note) |
| F41 | Other | Server-side upload of user output | Multipart endpoint accepting `user_id`, `file_type`, file, a config file and a preview image | Not reachable in DEX; inferred from API signature | `QuantumApi.uploadFile` | Medium | Later |

---

## F. Paper generator spec

> Confidence is Medium overall: the generator's Java layer is empty (see §L), so this spec is
> assembled from layouts, strings, menus and runtime observation rather than control flow.

### Inputs the user picks
| Input | Options seen | Evidence | Confidence |
|---|---|---|---|
| Standard | 11th, 12th, "12th Finished" (signup); store side covers 8–12 with Sci/Comm streams | `standard_*`, runtime | High |
| Medium | Gujarati / English (`stumedium_*`); Guj / Eng / Both (`medium_*`) | strings | High |
| Subject | Phy, Che, Mat, Bio (signup); server-driven in store | `subject_*` | High |
| Group / stream | A, B, Both (`group_*`); Sci / Comm in store | strings, runtime | High |
| Marks pattern | `[3,4,0,0]` style pattern in the header; numeric mark buttons 1–5 | `activity_kselection` | High |
| Question relation | `A/A` (either/or), `a+a` (both parts), `M'` (method/marks modifier — meaning not fully certain) | `activity_kselection` | Medium |
| Set / preview title | A, B, C, AC, BC | `preview_title_*` | Medium |
| Paper size | A4, A4/2, A4/3 (minimum page size); A4 / Legal string pair | `pdf_dialog_title`, `paper_size_*` | High |
| Header fields | School name, standard+subject, exam title, chapters, total marks, date, time | `pdf_dialog_title` | High |
| Footer | Footer toggle + free-text footer | `pdf_dialog_title` | High |
| Output variants | QuePaper (small space / small title), Answer Key, Solution, OMR Sheet, Worksheet (basic), 4 Paper Set + "shuffle theory questions", "Hide Poster" | `pdf_dialog_title` | High |
| Worksheet line rules | Theory & MCQ default lines per 1–5 marks (seekbars, max 30/60/90/120/150) | `ws_dialog_setting` | High |
| Watermark style | Fill / Stroke / Both | `watermark_fill_stroke_*` | Low |

### Selection logic
- Questions are **selected interactively** (per-chapter lists rendered inside a WebView; a
  slider shows header / selected / remaining / footer / blank page counts) — the "Live PDF
  Preview" feature reports the resulting page count as you select. Confidence: High (runtime).
- A marks keypad builds the paper's **marks structure** rather than free-form text. Confidence: High.
- Whether questions are drawn **randomly from a fixed blueprint** vs. **manually picked** is
  **partly unknown**: manual selection is clearly supported; any random/blueprint auto-fill
  behaviour would live in the native module. Confidence: Low.
- "Auto SET" on the worksheet screen implies an automatic line/page fitting routine. Confidence: Medium.

### Outputs
- **PDF** (primary): generated natively (PDFium + FreeType), saved under the app's
  `QUANTUMPAPER/Apps/` external-files folder, shareable via `FileProvider`, openable in an
  external PDF viewer. Confidence: High.
- **Live preview** of page count before generating. Confidence: High.
- **Answer key / solution / OMR / worksheet** variants as optional tabs or separate outputs
  (`activity_pdf` has a TabLayout + ViewPager, suggesting multi-document output). Confidence: Medium.
- **Print** is not implemented directly; sharing/printing would go through an external PDF app.
  Confidence: Medium.
- No in-app answer *explanation* engine was observed beyond the "Solution" toggle. Confidence: Low.

### Customisation
Header (school, exam title, chapters, marks, date, time) and footer are configurable; a logo
picker exists (`ibtn_logoPicker`); watermark fill/stroke modes exist. Confidence: Medium-High.

---

## G. Video tools spec

"Video creation" here means **recording the teacher's own screen/lesson with optional face-cam
and on-screen annotation**, not slideshow or text-to-video generation.

| Aspect | Detail | Evidence | Confidence |
|---|---|---|---|
| Capture source | Screen recording via MediaProjection FGS, optionally composited with a live camera preview | manifest FGS type, `cd_activity_main_recorder_and_camera` | High |
| Start/stop | Record / stop buttons + chronometer in the preview toolbar; also stoppable from the notification | `activity_preview`, `TheNotificationReceiver` | High |
| Camera overlay | Front/back; shapes round/square/horizontal-rect/vertical-rect; size presets (30–50 %); position left/right/bottom; "side by side"; full-screen size option | `cm_controls_camera_*`, `cd_pref_camera_*` arrays | High |
| Audio | Record audio on/off; audio source DEFAULT / CAMCODER / MIC | `cd_pref_audio_source` | High |
| Video quality | Encoder DEFAULT/H264/H263/HEVC/MPEG_4_SP/VP8; resolution 426x240 → 1920x1080 or default; FPS 24/25/30/48/50/60 or default; bitrate Auto → 12 Mbps | `cd_pref_video_*` arrays | High |
| Container | DEFAULT / MPEG_4 / THREE_GPP / WEBM | `cd_pref_output_format` | High |
| Annotation | Pen, highlighter, colour brushes with Fill/Stroke/Both modes drawn over the preview | `ibtn_pen_*`, `watermark_fill_stroke_*` | High |
| Title header | Compose a video title from question title + question unique-id + author name, with a live preview line | `preview_title_setting` | High |
| Navigation | Prev/next page while recording; shutter counter; play button | `activity_preview` | High |
| Playback | Landscape player with custom transport controls; "Auto Play Video" and "Auto Play On Stop Recording" options | `QVideoPlayerActivity`, `recoder_setting.xml` | High |
| Export format | Whatever the recorder produces (MP4/3GPP/WEBM per settings); share affordance present (`ibtn_share`, share-solution drawable) | layouts | Medium |
| Editing | **No** timeline editor, trimming, transitions, templates, or text-to-video was found | class scan | High (absence) |

---

## H. Abstract data model

### Local (Room, database `app_database`)

**`app`** — a downloadable content package (one row per store item)
`id` PK, `name`, `zip_url`, `icon_url`, `publisher_name`, `sort_id`, `rating`, `size`,
`download`, `sub_code`, `current_version`, `old_version`, `is_update`, `is_online`, `review`,
`description`, `label`, `full_name`, `std_id`, `publisher_id`, `medium_id`, `stage`,
`screenshot_length`, `progress`, `screenshot_url`, `screenshot_thumb_url`, `tag_id`
— migration 1→2 replaced legacy `is_downloaded` / `is_interrupted` / `is_queued` / `new_version`
with the `stage` + `old_version` model. Confidence: High (migration SQL).

**`std`** (inferred from `Std` model + `addAllStds`) — `id`, `std_name`, `prefix`,
`postfix`, `actual_name`, `stream`, `publishers`, `order`, `publisher_id`. Confidence: High.

**`notification`** (inferred from `getAllNotification` returning `QPNotification`) — `id`,
`title`, `description`, `action_url`, `icon_url`, `image_url`, `timestamp`, `update_url`,
`type`. Confidence: Medium (DAO method exists; table DDL not captured).

**`app` ↔ `std`/`publisher`/`medium`**: many-to-one via `std_id`, `publisher_id`, `medium_id`.
`app` also stores a JSON `ArrayList<App>` converter (`Converters.fromApps/toApps`), used to
group apps per standard. Confidence: Medium.

**SharedPreferences** (`PrefStoreVer`, versioned keys `V1_SV1_*`): base URL, FCM token,
user mobile, user token, test-mode flag, recorder/camera settings. Confidence: High.

### Remote entities (inferred from API models)
| Entity | Key fields | Confidence |
|---|---|---|
| `App` | id, name, full_name, label, sub_code, zip_url, icon_url, publisher_name, publisher_id, std_id, medium_id, sort_id, rating, review, description, size, download, current_version, old_version, is_update, is_online, stage, progress, screenshot_url, screenshot_thumb_url, screenshot_length, tag_id | High |
| `AppResult` | id, std_name, actual_name, prefix, postfix, stream, medium, `apps[]` | High |
| `ListAppResult` | `app_result[]` | High |
| `ListApp` | `apps[]` | High |
| `Std` | id, std_name, prefix, postfix, actual_name, stream, publishers, order, publisher_id | High |
| `Medium` | id, medium | High |
| `Publishers` | id, publisher_name, publisher_icon, contact_no | High |
| `QPNotification` | id/title/description/action_url/icon_url/image_url/timestamp/update_url/type | High |
| `Stage` (client enum) | NOT_DOWNLOADED 0, QUEUE 1, DOWNLOADING 2, EXTRACTING 3, COMPLETED 4, USER_CANCELLED 5, CONNECTIVITY_CHANGE 6, DOWNLOADED 7 | High |

---

## I. Abstract API operation list

Base path is server-hosted; all store calls are `POST` **form-urlencoded** and carry a
`version` and a `token` (empty when logged out). Described as paths + shapes only.

| # | Operation | Path | Request (shape) | Response (shape) | Confidence |
|---|---|---|---|---|---|
| I1 | List publishers | `getPublisherList.php` | `{version, token}` | `{result, mPublishers: [{id, publisher_name, publisher_icon, contact_no}]}` | High |
| I2 | List standards for publisher | `getAllStandards.php` | `{version, token, publisher_id}` | `{mStds: [Std]}` | High |
| I3 | List media | `getAllMedium.php` | `{version, token}` | `{mMediums: [{id, medium}]}` | High |
| I4 | List all apps (grouped) | `getAllAppWithAllStandard.php` | `{version, token, flag}` | `{app_result: [AppResult]}` | High |
| I5 | List all apps (flat, newer) | `getAllApps.php` | `{version, token, flag, testmode}` | `{apps: [App]}` | High |
| I6 | App detail | `getSingleAppDetailByAppID.php` | `{version, token, app_id}` | `App` | High |
| I7 | Increment download counter | `downloadCounter.php` | `{version, token, app_id}` | body | High |
| I8 | Register push token | `saveFCMToken.php` | `{version, token}` | body | High |
| I9 | Fetch notifications | `getAllNotification.php` | `{token, version}` | `[QPNotification]` | High |
| I10 | Remote update/config settings | `getUpdateSettings.php` | `{token, version, package_name}` | server-controlled update/config payload | High |
| I11 | Stream a file | absolute file URL (`@Url`), `GET`, streaming | — | binary stream | High |
| I12 | Download with resume | absolute file URL with `Range` header | — | partial binary stream | High |
| I13 | Upload user output | `UploadLocalFileToServer.php` multipart | `{user_id, file_type, file, configFile, preview_image_path, file(name)}` | body | Medium |
| I14 | Server-hosted HTML pages | `/apps/help/`, `/apps/notification/`, `/apps/price/`, `/apps/payment/`, `/apps/list/` | GET | HTML | High |
| I15 | External store menus | `/sl/menu/qp_store/`, `/sl/menu/samsung_store/` with `version_code` + `token` query params | GET | HTML | High |

**Content delivery**: content packages are served as **plain ZIP files** over HTTP(S), downloaded
by a foreground service with Range-resume, then **extracted to app-private storage** and tracked
in Room. No encryption, DRM, per-device activation, signature verification or integrity check
was found on the package. Confidence: High.

---

## J. Monetisation / access rules

| Aspect | Finding | Evidence | Confidence |
|---|---|---|---|
| Login method | Mobile number + OTP; optional password (≥8 chars) after registration; session token kept in SharedPreferences | `activity_login*`, `SimplePref` | High |
| Roles | Two: "Student/Parents/Other" and "Teacher/Faculty"; role is part of the signup profile (standard, medium, group, subject, teaching medium) | `profession_*`, `activity_signup_profession` | High |
| Guest access | A "NOT NOW" guest button exists in a layout, but that layout isn't referenced from DEX — unclear whether reachable | `activity_main_next` | Low |
| Free vs paid | Generator appears free-to-use for logged-in users; **content packages in the store are separately monetised** | store install flow, no billing SDK | Medium |
| Payments | Entirely **web-based**: wallet top-up, price list and purchase pages are opened in an external browser / WebView. No Play Billing, Razorpay, Paytm, Stripe or PayPal SDK | class scan = 0 hits, `navAddToWallet` | High |
| Coupons/offers | Not observed in-app; price/offer pages are server-hosted HTML | `navAppPrice` | Medium |
| Device limits | **No** device-limit or per-device activation logic found | class scan | High (absence) |
| Licensing / expiry | Hard-coded validity date checked at every launch; past date ⇒ forced Play-Store update dialog with support contact, app exits | `QMain.expired()`, `ConstTemp.lastDate/lastMonth/lastYear` | High |
| Store access without login | Store APIs are called with an **empty token**, so browsing/installing works logged-out | `FragmentStore`, `FragmentNotifications` call sites | High |
| Remote control | Base URL can be rewritten remotely by a push field; a `testmode` flag exists on the app-list API | `QPService`, `PrefStoreVer.TEST_MODE` | High |

---

## K. Pain points and improvement opportunities

| # | Area | Problem (evidence) | Opportunity |
|---|---|---|---|
| K1 | Maintainability | Generator module's Java layer is empty; all behaviour lives in `libqp.so` — impossible to debug, test or extend | Rebuild generator in Kotlin with a documented domain model |
| K2 | Security | `usesCleartextTraffic=true`; base URL mutable by push payload; no package integrity check on downloaded content | HTTPS-only, signed remote config, verify package checksums |
| K3 | Security/privacy | `allowBackup=false` (good) but token in plain SharedPreferences | Encrypted SharedPreferences / DataStore |
| K4 | UX | Store list repeats group headers (observed at runtime); detail screen shows an internal code as the title and "X" for downloads | Fix grouping, show friendly name and real counts |
| K5 | UX | No in-app search or filter beyond standard chips; publisher/medium chosen only through the chip row | Add search + publisher/medium filters |
| K6 | UX | Notifications are a flat image-heavy feed with no read/unread, categories or deep-link detail | Add notification model with actions and read state |
| K7 | UX | Guest path unclear; login wall appears immediately on every cold start | Allow limited offline guest use |
| K8 | UX | Forced update dialog is non-dismissible and exits the app | Graceful degradation / in-app update prompt |
| K9 | Accessibility | No content descriptions on icon-only buttons; fixed 40–50 dp toolbars; no TalkBack testing evident | Add semantics, min touch targets, scaling |
| K10 | Design | Two visual systems (teal generator vs. dark store) and mixed en/Guj strings in one screen | Unified design system + proper localisation |
| K11 | Platform | `targetSdk 36` but legacy storage flags, `WRITE_INTERNAL_STORAGE`, requestLegacyExternalStorage | Adopt scoped storage + MediaStore/SAF |
| K12 | Quality | JUnit test classes shipped in release DEX; `WRITE_*` permission strings unused | Strip test code, prune permissions |
| K13 | Offline | Only a blunt "connect once" offline screen; no partial offline cache UX | Full offline library with sync indicators |
| K14 | Analytics | Firebase Analytics/Crashlytics-style transport is present, but only Google's — no first-party telemetry pipeline or dashboard for the product team | Add product analytics + crash reporting owned by the team |
| K15 | Modern features | No AI assistance, no cloud sync of papers, no collaborative editing, no tablet layout optimisation | Phase 2 candidates |
| K16 | Video | No trimming/editing/timeline; export format limited to recorder output | Add trim, cover image, aspect presets |
| K17 | Payments | Wallet/top-up leaves the app entirely — high drop-off | In-app purchase flow with clear receipts |

---

## L. Open questions / things I could not determine

| # | Question | What I know | Evidence |
|---|---|---|---|
| Q1 | **Where does the generator's code actually live?** | `TheLogin`, `TheSignUp*`, `TheTimeActivity`, `ThePermissionActivity`, `TheFileExplorerActivity`, `Runner`, `FringeActivity`, `TheScreenRecordService` are byte-for-byte empty (verified at DEX bytecode level: `Runner.run` is a single `return-void`). No DEX code references `R.layout.activity_login` / `activity_main_next`, yet those layouts render at runtime (verified by `uiautomator`: `com.quantumpaper:id/et_mobile` present). `libqp.so` exports only 2 JNI methods (`TheKSelection.l()`, `ThePaper.l(int)`) but does contain `JNIEnv::CallVoidMethod/CallIntMethod/CallBooleanMethod/NewObject` helpers and an apparently obfuscated string pool. | dexdump, uiautomator, `nm`/`strings` on `libqp.so` |
| Q2 | Who inflates the login/signup/worksheet screens? | Not any DEX code. Most likely native code with a non-plaintext string table, or dynamically delivered code. No `DexClassLoader`/`PathClassLoader` reference exists in DEX. | see Q1 |
| Q3 | What are `assets/0..3/<n>` (37 files, ~1.3 MB, raw "data", no known magic)? | Read by no Java code — presumably consumed by `libqp.so` (fonts / glyph or question data). | `file`, `getAssets()` grep |
| Q4 | Exact question-selection algorithm (random vs blueprint vs manual) | Manual selection confirmed; auto/random behaviour unknown (native). | layouts |
| Q5 | Meaning of the `M'` keypad button and `[3,4,0,0]` pattern grammar | Partial: numbers = marks, `A/A` = either-or, `a+a` = both; `M'` unverified. | `activity_kselection` |
| Q6 | Whether answer-key/solution/OMR generation is rule-based or template-based | Only the option toggles are visible. | `pdf_dialog_title` |
| Q7 | Guest/"NOT NOW" path reachability | Layout exists, unreferenced in DEX. | `activity_main_next` |
| Q8 | Google Sign-In | `common_signin_button_text` strings exist (play-services-base) but no sign-in flow observed. | strings, runtime |
| Q9 | Full DDL for `notification` table and any non-`app` tables | DAO exposes `getAllNotification()`; migration SQL only documents `app`. | Room migration |
| Q10 | `Buy Book` vs `Book Store` vs `Samsung Store` destinations | All open external browser URLs; contents are server-side. | `FireNewHomeActivity` |
| Q11 | Behaviour behind `getUpdateSettings` payload | Could force update, change base URL, or show config; not exercised (no bypass attempted). | API signature |
| Q12 | armeabi-v7a / x86 builds | Only `arm64_v8a` split was present on this device. | `pm path` |

**Not attempted (per rules):** OTP/login bypass, payment flows, licence checks, DRM,
and any extraction of keys/tokens/credentials. Firebase/Google configuration values present in
`strings.xml` are deliberately omitted.

---

## M. Suggested MVP feature cut

**Recommendation: ship a "generator-first" MVP plus a minimal catalogue — cut everything that
depends on the store's commercial machinery and on video.**

### MVP (must ship)
1. **Auth**: mobile + OTP login, profile with role/standard/medium/subject (F03, F04, F01 without the hard expiry).
2. **Paper composition shell** with marks keypad, chapter/question selection and the
   **live page-count preview** (F07–F10) — this is the app's differentiator.
3. **PDF generation** with header/footer customisation, A4 / A4-2 / A4-3 paper size,
   save + share + external print (F11–F13, F16).
4. **Catalogue browse + install** (standards chips, grouped list, detail, background download
   with progress and resume) (F25–F28) — needed because content is the reason users open the app.
5. **Notifications feed + push deep-link** (F30, F31) and **Help/Price WebView** (F33).
6. **Offline handling**: cache catalogue in Room, clear "connect once" state (F36).

*Reasoning:* these are the flows fully evidenced in layouts/runtime, they need only the
already-known API shapes (I1–I10), and they deliver the core value (make a paper, get content)
without any payment integration.

### Phase 2
- Worksheet builder with line-per-mark rules (F17, F18).
- PDF output variants: answer key, solution, OMR, 4-paper set with shuffle (F14, F15).
- Video recording with face-cam overlay, annotation, quality settings and playback (F19–F24).
- My Apps management with update badges (F29), screenshot gallery (F32).
- Wallet/price pages in-app, contact/rate/share polish (F34, F35, F37).

### Later
- In-app payments and receipts (replace the browser jump).
- User-content upload/publishing (I13 / F41).
- AI-assisted paper drafting, cloud sync of papers, analytics dashboard, tablet layout.
- File explorer and profile image editing (F38, F39).

### Explicitly do **not** rebuild
- The native `libqp.so` architecture (rebuild natively only if PDF layout performance demands it,
  but keep the domain logic in Kotlin with tests).
- Remote base-URL rewriting by push (replace with signed remote config).
- Cleartext traffic, legacy-storage flags, or shipping test classes in the release build.
