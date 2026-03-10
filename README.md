## EFMS Mobile (Flutter) – Prototype

This is a **mobile UI** for the Internal **Enterprise File Management System (EFMS)**.

- **No direct DB access**: all operations go through EFMS backend APIs
- **JWT auth**: token attached to every request
- **RBAC + department visibility**: enforced server-side; UI gates admin-only actions

### What’s implemented

- **Authentication**: login (JWT), secure token storage, auto-logout on 401
- **Documents**:
  - list accessible documents
  - **multi-layer search/filter UI** (sent as query params; backend performs filtering)
  - upload (multipart)
  - download (saves into app documents directory)
  - delete (admin-only in UI; backend must still validate)
- **Audit logs**: view activity logs (admin-only in UI)
- **Settings**: account info + logout (password change is stubbed)

### Expected backend endpoints

Configure your Django + DRF backend to expose (or map) these endpoints:

- **POST** `/api/auth/login/` → `{ "access": "...", "refresh": "...", "user": { "id": "...", "username": "...", "department": "...", "role": "admin|user" } }`
- **GET** `/api/auth/me/` → `{ "id": "...", "username": "...", "department": "...", "role": "admin|user" }`
- **GET** `/api/documents/` → list (supports filters below; can be paginated with `results`)
- **GET** `/api/documents/{id}/` → metadata
- **POST** `/api/documents/` → multipart upload: `file`, `category`, `department`, optional `client_name`, `client_id`, `description`
- **GET** `/api/documents/{id}/download/` → file bytes
- **DELETE** `/api/documents/{id}/` → delete (admin/authorized only)
- **GET** `/api/activity-logs/` → list (admin/authorized only)

**Document filter query params (all optional):**

- `q`, `file_name`, `client_name`, `client_id`, `department`, `category`, `from`, `to`, `file_type`, `uploaded_by`

### Configure the backend base URL

This app reads the base URL from a Dart define:

- `EFMS_BASE_URL` (default is `http://10.0.2.2:8000` for Android emulator)

Example run command:

```bash
flutter run --dart-define=EFMS_BASE_URL=http://192.168.1.10:8000
```

### How to run (Windows)

1. Install Flutter (includes Dart): follow Flutter’s official docs.
2. In a terminal:

```bash
cd efms_mobile
flutter pub get
flutter run
```

If you don’t have Android/iOS platform folders yet, generate them once:

```bash
cd efms_mobile
flutter create .
```

Then run again.

