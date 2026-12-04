# Trio - Phases 1-3 (Auth, Chat, Feed with photos, Stories, Team Tasks)

Backend: NestJS + PostgreSQL + Socket.IO. App: Flutter.

## Run the backend
1. `docker compose up -d`      (starts PostgreSQL)
2. `cd backend && cp .env.example .env`  (set a long random JWT_SECRET)
3. `npm install && npm run start:dev`    (API + WebSocket on port 3000)

## Run the app
1. Install Flutter, then in `app/` run `flutter create . --project-name trio` once
   (generates android/ios folders; keep the existing lib/ and pubspec.yaml)
2. Edit `lib/config.dart` if you use a real phone (use your computer's LAN IP)
3. `flutter pub get && flutter run`
4. Create two accounts (two emulators/phones), then tap the pencil button
   and enter the other person's email to start chatting live.

## API
- POST /auth/register, POST /auth/login, GET /auth/me, GET /auth/lookup?email=
- GET /conversations, POST /conversations, GET /conversations/:id/messages
- GET/POST /posts, POST /posts/:id/like
- GET/POST /teams, POST /teams/:id/members, GET/POST /teams/:id/tasks, PATCH /tasks/:id
- POST /uploads (image, field name `file`), GET /stories, POST /stories
- Images are served from /files/<name>
- WebSocket events: message:send, message:new, typing, conversation:new

## Before production
Replace `synchronize: true` with migrations, add rate limiting, restrict CORS,
use HTTPS/WSS, and add end-to-end encryption (Signal protocol) in a later phase.

## Next phases
2 Reels/video upload (move media to S3 first), 3 Task comments/due dates/notifications, 4 Premium payments, 5 Channels/bots/calls, 6 Security audit.

## Get an APK without installing anything
1. Deploy the backend (backend/Dockerfile works on Railway, Render, Fly.io) with a PostgreSQL
   database and env vars DB_HOST, DB_PORT, DB_USER, DB_PASS, DB_NAME, JWT_SECRET.
2. Push the *contents* of this `trio/` folder as the root of a GitHub repo (`.github/` must be at the
   repo root, or GitHub will not see the workflow). In Settings > Secrets and variables > Actions > Variables,
   add API_URL = your backend URL, e.g. `https://trio-api.onrender.com` (no path; a trailing slash is removed
   automatically). If API_URL is not set, the APK only works in the Android emulator and the run shows a warning.
3. Actions tab > "Build APK" > Run workflow. Download trio-apk from the finished run,
   copy app-release.apk to your phone and install it (allow "install unknown apps").

Note: uploads are saved on the server disk (backend/uploads). Many hosts wipe disk on redeploy, so move to S3/Cloudinary before launch.
