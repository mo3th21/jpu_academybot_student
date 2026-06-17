# Firebase Function: proxyDeepseek

This HTTP function forwards POST requests to the Deepseek API using a server-side API key.
It allows your web client to call this function (same-origin / CORS-enabled) instead of calling
Deepseek directly, avoiding CORS errors and keeping the API key secret.

Setup & deploy:

1. Install Firebase CLI and login:

```bash
npm install -g firebase-tools
firebase login
```

2. From this `functions/` folder, install dependencies:

```bash
cd functions
npm install
```

3. Set your Deepseek API key in Firebase Functions config (do NOT commit your key):

```bash
firebase functions:config:set deepseek.key="sk-REPLACE_WITH_YOUR_KEY"
```

4. Deploy the function:

```bash
# from project root
firebase deploy --only functions:proxyDeepseek
```

5. After deploy, note the function URL (printed by the CLI) and set it in your web app's
`.env` as `CORS_PROXY_URL` so `AIService` will use it when running on web.

Example `.env` (DO NOT COMMIT):

```
DEEPSEEK_API_KEY=sk-...          # optional for local/native testing (not for web)
CORS_PROXY_URL=https://us-central1-YOUR_PROJECT.cloudfunctions.net/proxyDeepseek
```

Security note:
- Restrict who can call the function if necessary (IAM, App Check, or implement auth checks inside the function).
- Keep the secret key in Functions config and don't put it into client-side `.env` for web production.
