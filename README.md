# Flutter Auth Dashboard — v3.0 (Offline Cache + State Management)

## Branch
`feature/offline-cache-and-state-manangement`

---

## Overview
This is an extension of the Flutter CRUD API integration assignment. v3.0 adds:
- **Offline-first data persistence** using `SharedPreferences`
- **Provider-based state management** replacing raw `setState`
- **Repository Pattern** for clean data-source abstraction
- **Optimistic UI Updates** with automatic rollback
- **UX improvements**: pull-to-refresh, search/filter, offline indicator, empty states

---

## Tools & Packages

| Package | Version | Purpose |
|---|---|---|
| `provider` | ^6.1.2 | State management (`ChangeNotifier` + `Consumer`) |
| `shared_preferences` | ^2.2.3 | Local persistence (offline cache) |
| `connectivity_plus` | ^6.0.3 | Network status detection |
| `http` | ^1.2.0 | REST API calls to JSONPlaceholder |

---

## Architecture

```
UI (Screens / Widgets)
        ↓  context.watch / context.read
Providers  (CourseProvider, AuthProvider)
        ↓  repository calls
Repository  (CourseRepository)
        ↓               ↓
API Service         Local DB
(CourseService)   (LocalCourseDb)
  HTTP calls       SharedPreferences
```

### Layer responsibilities

| Layer | File(s) | Responsibility |
|---|---|---|
| **UI** | `screens/`, `widgets/` | Display state; dispatch user actions |
| **Providers** | `providers/course_provider.dart`, `providers/auth_provider.dart` | Hold observable state; orchestrate business logic |
| **Repository** | `repositories/course_repository.dart` | Decide between network and cache; keep both in sync |
| **API Service** | `services/course_service.dart` | HTTP only — no state, no decisions |
| **Local DB** | `local_db/local_course_db.dart` | SharedPreferences read/write |

---

## Offline & State Management Approach

### Offline-First (SharedPreferences)
1. On `loadCourses()`, the Repository **always tries the network first**.
2. On success, it **saves the fresh list to SharedPreferences** (JSON-encoded).
3. On any network failure (`SocketException`, timeout, bad response), it **falls back to the cached list** and sets `isOffline = true`.
4. The dashboard shows an **"Offline" chip** in the AppBar when serving cached data.
5. **Create / Update / Delete** operations always go to the API first, then patch the local cache on success.
6. Auth "Remember Me" stores the user profile in SharedPreferences so the session survives restarts.

### State Management (Provider)
- `MultiProvider` at the root wraps `AuthProvider` and `CourseProvider`.
- `CourseProvider` exposes a `LoadState` enum: `idle | loading | success | error`.
- Screens use `Consumer<CourseProvider>` for reactive rebuilds; no `setState` for data.
- Search/filter is pure in-memory: no extra network call needed.

### Optimistic UI Updates
- **Delete**: item is removed from the list immediately before the API responds.  
  On API failure the item is re-inserted at its original index.
- **Create**: a temporary placeholder (with a timestamp-based id) is inserted at the top instantly.  
  On success it's replaced with the server's response; on failure it's removed.
- **Update**: the card title/body updates immediately.  
  On failure the original values are restored.

---

## Screenshots

> Run the app with `flutter run` to see the live UI.

| Screen | Features |
|---|---|
| Login | Remember Me (persisted), Provider-driven |
| Dashboard | Offline chip, Search bar, Pull-to-refresh, Optimistic deletes |
| Add / Edit | Bottom-sheet form, Optimistic inserts & updates |
| Course Detail | Unchanged from v2 |

---

## How to Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on a connected device / emulator
flutter run

# 3. To test offline mode, disable Wi-Fi after the first load
#    The app will display cached courses with the "Offline" chip
```

## What Changed from v2

| Feature | v2 | v3 |
|---|---|---|
| State management | `setState` + `ChangeNotifier` (manual listener) | `Provider` + `Consumer` |
| Data layer | `CourseService` called directly from controller | `CourseRepository` mediates API ↔ cache |
| Offline support | None | SharedPreferences fallback |
| Optimistic UI | None | Instant update + rollback on error |
| Search | None | In-memory filter on title & body |
| Pull-to-refresh | None | `RefreshIndicator` on course list |
| Remember Me | In-memory only | Persisted in SharedPreferences |
| Auth flow | `AuthController` (ChangeNotifier, no Provider) | `AuthProvider` via MultiProvider |
