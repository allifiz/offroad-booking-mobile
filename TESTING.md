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
