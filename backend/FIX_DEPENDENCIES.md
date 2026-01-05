# Fix Dependencies Installation

## Issue
The test setup shows that `express-rate-limit` and `winston` are not installed.

## Solution

Run this command in your terminal:

```bash
cd backend
npm install
```

This will install all dependencies including:
- `express-rate-limit` (rate limiting)
- `winston` (logging)

## Alternative: Install Individual Packages

If `npm install` doesn't work, try installing individually:

```bash
cd backend
npm install express-rate-limit
npm install winston
```

## If You Get Permission Errors

If you see `EPERM` or permission errors:

### Option 1: Fix npm permissions
```bash
sudo chown -R $(whoami) ~/.npm
npm install
```

### Option 2: Use npx (no global install needed)
```bash
cd backend
npx npm install
```

### Option 3: Clear npm cache
```bash
npm cache clean --force
cd backend
npm install
```

## Verify Installation

After installing, verify:

```bash
cd backend
npm run test-setup
```

You should see:
```
✅ express-rate-limit
✅ winston
```

## Then Start Server

```bash
npm start
```

---

**Run `npm install` in the backend directory to fix the missing dependencies.**
