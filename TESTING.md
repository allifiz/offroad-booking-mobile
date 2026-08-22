# Testing Guide

## Edge development

Start the Laravel API:

```powershell
cd C:\Projects\offroad-booking-api
php artisan serve --host=127.0.0.1 --port=8000
```

Start the driver app in Edge:

```powershell
cd D:\Projects\offroad-booking-mobile\apps\driver_app
flutter run -d edge `
  --web-port=5200 `
  --dart-define=APP_ENV=local `
  --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

For local Edge development, `API_BASE_URL` now defaults to
`http://127.0.0.1:8000/api/v1`, so this shorter command also works:

```powershell
flutter run -d edge
```

The explicit `--dart-define` form remains recommended when switching between
local, staging, and other environments. Android emulator development continues
to default to `http://10.0.2.2:8000/api/v1`.

Verified local driver:

```text
driver1@offroad.test / password
```

## Automated verification

```powershell
cd D:\Projects\offroad-booking-mobile\apps\driver_app
flutter analyze
flutter test
flutter build web --release `
  --dart-define=APP_ENV=local `
  --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

## Vehicle and document checklist

1. Login as a driver and open **Profil → Kendaraan & dokumen**.
2. Verify existing driver documents and their pending/approved/rejected status.
   The driver section contains personal documents only; vehicle documents such
   as STNK are shown inside the selected vehicle.
3. Add a vehicle with name, unique plate number, and capacity.
4. Verify the new vehicle appears with **Menunggu** status.
5. Open the vehicle, edit a sensitive field, and verify it remains or returns to
   pending verification.
6. Upload JPG/PNG vehicle photos for several sides.
7. Upload an STNK or KIR as JPG, PNG, or PDF no larger than 5 MB.
   Enter the required official document number and choose the optional expiry
   through the date picker. Verify a duplicate number for the same type is
   rejected, while the saved metadata is read-only in detail.
   Cancel the metadata dialog once, reopen it, and verify Edge does not show a
   red screen or `TextEditingController was used after being disposed`.
8. Approve the vehicle and document through the admin flow, then refresh Edge and
   verify **Disetujui**.
9. Reject a document with a reason, refresh Edge, and verify the reason plus
   **Unggah ulang** action.
10. Upload a replacement and verify the document returns to **Menunggu**.
11. Try deleting a vehicle with an active assignment and verify the backend
    conflict message is shown.
12. Disable the API or network and verify refresh/upload failures do not remove
    the last successfully loaded data.
13. Toggle **Siap Menerima Trip?**, refresh the page, and verify the status
    remains persisted from the backend. Try it with a non-approved driver and
    verify the validation message is shown.
14. Open **Profil → Data pribadi**, edit the supported fields, save, refresh,
    and verify the updated values remain.
15. In vehicle detail, move a photo up/down and delete a photo; verify the
    server-backed order and deletion remain after refresh.
16. From the driver login screen, open **Daftar sebagai driver**, complete all
    required account, identity, document, vehicle, and photo fields, submit,
    and verify the API returns a pending-approval response.

Do not use production data for normal development tests.

## Travel Group operational detail checklist

1. Open **Group**, select a proposal, and confirm the detail page uses the same
   package, date, status, and leader as Admin.
2. Before a booking is attached, verify the page says that Admin has not linked
   a customer booking yet.
3. For a group requiring two vehicles, verify the leader alone shows `1/2`.
4. Send one additional driver–vehicle offer from Admin, refresh the detail, and
   verify it shows `2/2` even while the additional assignment is `Ditawarkan`.
5. Reject or cancel that assignment and verify it remains visible but readiness
   returns to `1/2`.
6. Accept the replacement offer and verify the assignment reads `Diterima` and
   readiness returns to `2/2`.

## Assignment scope checklist

1. Create one offered assignment and one completed assignment for the driver.
2. Verify the Dashboard count includes only the offered/active assignment.
3. Tap **Kelola Trip** and verify **Aktif** is selected.
4. Tap **Riwayat Trip** from Dashboard and verify **Riwayat** is selected.
5. Switch among **Aktif**, **Riwayat**, and **Semua** and verify the completed
   booking appears only in History/All while the offered assignment appears in
   Active/All.
6. Create a new offer from Admin while another driver tab is open, return to
   **Trip**, and verify the list reloads without restarting the app.

## Driver registration metadata checklist

1. Open registration and verify the user cannot jump forward past an incomplete
   step, but can return to a completed step without losing data.
2. Select date of birth through the picker; only users at least 18 years old can
   be selected.
3. Enter NIK and SIM number, then verify they appear read-only as the KTP/SIM
   document numbers in the document step.
4. Select future SIM and STNK expiry dates through their date pickers.
5. Submit with KTP, SIM, STNK, profile photo, and vehicle photo, then inspect the
   database and confirm `document_number` and `expires_at` are not `NULL`.
6. Attempt another registration using an existing document number and verify a
   clear validation error is returned without creating partial records/files.

## Verification and document-opening checklist

1. Login as pending, rejected, approved, and suspended driver accounts and
   confirm each dashboard label describes the actual backend state.
2. For pending/rejected/suspended accounts, verify the availability switch is
   disabled and the explanation tells the driver what must happen next.
3. For a rejected driver, verify the Admin rejection reason is visible.
4. Open **Kendaraan & dokumen**, press **Buka dokumen** on a JPG and a PDF, and
   verify Edge opens the Laravel storage URL in a new tab.
5. Repeat document opening on Android local development and verify localhost is
   normalized to the configured `10.0.2.2` API host.
6. Build in release mode and verify the login email field is empty; debug local
   builds may still prefill the documented development driver account.

Latest automated acceptance (2026-08-22): pending, rejected, approved, and
suspended availability states passed against the local Laravel API. Rejected and
suspended states also passed at 390×844 with no horizontal overflow or Flutter
error overlay. The temporary rejected/suspended fixture was restored afterward.
The automation runtime is Chromium, so repeat the same short smoke test with
`flutter run -d edge` only when exact Edge-specific validation is required.

## Driver UI/UX regression checklist

1. Check login at mobile width and Edge desktop width; the desktop portal must
   stay centered and the mobile form must not require horizontal scrolling.
2. Open registration and move backward/forward through all four stages. Confirm
   progress, selected files, and entered values remain understandable.
3. Login and visit Home, Trip, Group, and Profile from the custom bottom nav.
   The selected destination must remain obvious and all four items stay visible.
4. Open an assignment, Travel Group detail, wallet/withdrawal, vehicle list,
   vehicle detail, document actions, and profile edit. Confirm status badges are
   readable on both white and navy surfaces and primary actions are unambiguous.
5. Repeat at approximately 390×844 and 1440×900. Confirm no clipped controls,
   horizontal overflow, blank page, or Flutter error overlay.
6. Install a fresh Android build and verify the launcher label and route-mark
   icon show as **Offroad Driver**, not the default Flutter identity.

Automated result (2026-08-23): all 19 driver tests and `flutter analyze` passed;
web release and Android debug APK builds completed successfully. Browser visual
QA passed at 390×844 and 1440×900 without an error overlay or horizontal
overflow across the representative screens listed above.
