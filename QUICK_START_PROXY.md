# QUICK START — Deploy Deepseek proxy (Firebase Functions)

This project includes a Cloud Function proxy (`functions/proxyDeepseek`) that forwards requests to Deepseek and adds the `Authorization` header server-side. Use the proxy to avoid CORS and to keep your Deepseek key secret.

Steps (automated):

1. Ensure you are logged in to Firebase:

```powershell
firebase login
```

2. Run the helper script (interactive):

```powershell
# from project root
.
\scripts\deploy_proxy.ps1
```

The script will:
- Ask for your Firebase `project id`.
- Ask for your Deepseek `sk-*` key (secure input).
- Optionally ask for a local allowed origin (defaults to `http://localhost:8080`).
- Set the Functions config values.
- Run `npm install` in the `functions/` folder.
- Deploy the `proxyDeepseek` function.
- Optionally write the `CORS_PROXY_URL` to your local `.env`.

After deployment:
- Restart your Flutter web app: `flutter run -d chrome`.
- Watch DevTools Console for `AIService` logs — it will print `➡ Using CORS proxy: ...` if configured.

Security notes:
- Do NOT commit your `sk-*` secret to source control; use the Functions config instead.
- `.env` is ignored by `.gitignore`.
