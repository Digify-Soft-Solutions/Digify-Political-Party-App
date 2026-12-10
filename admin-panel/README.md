# RPP Akhand Bharat — Admin Panel

Standalone web-based administrative console for **Rashtriya Parivartan Party (Akhand Bharat)** (`राष्ट्रीय परिवर्तन पार्टी (अखंड भारत)`), built with a clean institutional interface.

## Technology Stack

- **Framework:** Next.js `16.5.1` (App Router, Turbopack)
- **UI Library:** React `19.0.0` & TypeScript `5`
- **Styling:** Tailwind CSS `3.4` (`Plus Jakarta Sans` & `Noto Sans Devanagari`)
- **Animations:** GSAP `3.12` (respecting `prefers-reduced-motion`)
- **Icons:** Lucide React

## Local Development

```bash
# 1. Install dependencies
npm install

# 2. Copy environment template (optional for Phase 1 local demo)
cp .env.example .env.local

# 3. Start development server on http://localhost:3000
npm run dev
```

### Verification Commands

```bash
npx tsc --noEmit   # TypeScript type check
npm run lint       # ESLint check
npm run build      # Production static build
```

## Environment Configuration

See [`.env.example`](.env.example) for placeholder variables:

- `NEXT_PUBLIC_APP_ENV`: Set to `development` only in local or protected preview demonstration environments.
- `NEXT_PUBLIC_SUPABASE_URL` / `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`: Reserved for future Supabase integration (disconnected in Phase 1).
- `SUPABASE_SECRET_KEY`: Server-side only; never expose to browser bundles or commit to Git.

## Demonstration Limitations (Phase 1)

- **Frontend-Only Demonstration:** Uses local synthetic data (`src/data/syntheticStore.ts`); no live Supabase database, storage, or server-side APIs are connected.
- **Simulated Authentication:** Demo sign-in is gated by `isDemoAuthAllowed()` in `src/contexts/AdminDataContext.tsx` and is disabled in standard production builds unless `NEXT_PUBLIC_APP_ENV=development` is explicitly configured on an access-protected demonstration environment.
