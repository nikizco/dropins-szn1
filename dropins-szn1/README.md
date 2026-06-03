# Drop-Ins SZN1 — Deployment Guide

## Files
```
dropins-szn1/
├── index.html    ← public tracker (/)
├── admin.html    ← admin panel (/admin)
├── ref.html      ← referee scoresheet (/ref)
├── config.js     ← ⚠ ADD YOUR KEYS HERE
├── vercel.json   ← routing
└── schema.sql    ← run in Supabase SQL Editor
```

---

## Step 1 — Supabase Setup

1. Go to https://supabase.com → New project
2. Open **SQL Editor** → paste contents of `schema.sql` → Run
3. Go to **Realtime** → enable on `matches` and `events` tables
4. Copy your **Project URL** and **anon public key** from Settings → API

---

## Step 2 — Add Your Keys

Open `config.js` and replace:

```js
window.SUPABASE_URL      = 'https://YOUR_PROJECT_ID.supabase.co';
window.SUPABASE_ANON_KEY = 'YOUR_ANON_KEY_HERE';
window.ADMIN_PWD         = 'hala2025';  // change this!
```

---

## Step 3 — Deploy to Vercel

**Option A — Drag and drop (fastest):**
1. Go to https://vercel.com/new
2. Drag the entire `dropins-szn1` folder onto the page
3. Deploy — done in ~30 seconds

**Option B — CLI:**
```bash
npm i -g vercel
cd dropins-szn1
vercel --prod
```

---

## URLs after deployment

| URL | Purpose |
|---|---|
| `yoursite.vercel.app` | Public tracker (share this) |
| `yoursite.vercel.app/admin` | Admin panel (password: hala2025) |
| `yoursite.vercel.app/ref` | Referee scoresheet |

---

## Referee Codes

| Match | Code |
|---|---|
| Black vs Red | `BLK-RED` |
| Black vs White | `BLK-WHT` |
| Red vs White | `RED-WHT` |

Referees open `/ref` on their phone → enter the code → scoresheet opens.

---

## Admin Workflow (Match Day)

1. Open `/admin` → password → Overview tab
2. **Schedule** tab → set kickoff times
3. When match starts → **Scores** tab → set status to Live
4. **Events** tab → log goals, cards, fouls as they happen
5. When match ends → set status to Full Time
6. **Bonus Pts** tab → award non-match points after the day

---

## Realtime

The public tracker (`/`) subscribes to Supabase Realtime. Scores and events update live on all screens without refresh — typically within 1–2 seconds of admin/referee input.
