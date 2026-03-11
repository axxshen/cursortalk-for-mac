# CursorTalk Webpage

Next.js App Router starter for a macOS-style product release page.

## Run locally

```bash
npm install
npm run dev
```

Open `http://localhost:3000`.

## Deploy to Vercel

1. Push the repo to GitHub, GitLab, or Bitbucket.
2. Import the `webpage` directory as a Next.js project in Vercel.
3. Keep the default build settings:
   - Install Command: `npm install`
   - Build Command: `npm run build`
   - Output Directory: leave empty

## Notes

- The layout uses the App Router in `app/`.
- Content is centralized in `lib/site-content.ts`.
- Main styling lives in `app/globals.css`.
