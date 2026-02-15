# NAVR Deployment - Step by Step Commands

## STEP 1: Initialize Git Repository

```bash
# Navigate to project folder
cd navr-project

# Initialize git (if not already done)
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: NAVR website with database schema"
```

## STEP 2: Create GitHub Repository

### Option A: Via GitHub Web Interface
1. Go to https://github.com/new
2. Repository name: `navr-registry`
3. Description: `National Anatomy Variation Registry`
4. Public or Private: Choose based on preference
5. Do NOT initialize with README (we already have one)
6. Click "Create repository"

### Option B: Via GitHub CLI (if installed)
```bash
gh repo create navr-registry --public --source=. --remote=origin
```

## STEP 3: Push to GitHub

```bash
# Add remote origin (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/navr-registry.git

# Push to main branch
git branch -M main
git push -u origin main
```

## STEP 4: Set Up Vercel Account

1. Go to https://vercel.com
2. Click "Sign Up"
3. Choose "Continue with GitHub"
4. Authorize Vercel to access your GitHub

## STEP 5: Create Database (Vercel Postgres)

### Via Vercel Dashboard:
1. In Vercel, click "Storage" in top menu
2. Click "Create Database"
3. Select "Postgres"
4. Database name: `navr-database`
5. Region: Select closest to your users (e.g., Mumbai/Singapore for India)
6. Click "Create"
7. Copy the connection string (POSTGRES_URL)

### Alternative: Use Supabase (Free alternative)
1. Go to https://supabase.com
2. Create new project
3. Get connection string from Settings → Database

## STEP 6: Deploy to Vercel

### Method 1: Import from GitHub (Recommended)

1. Go to https://vercel.com/dashboard
2. Click "Add New..." → "Project"
3. Click "Import Git Repository"
4. Find and select: `navr-registry`
5. Click "Import"

6. **Configure Project:**
   - Project Name: `navr-registry`
   - Framework Preset: Other
   - Root Directory: `./`
   - Build Command: (leave empty)
   - Output Directory: `public`
   - Install Command: `npm install`

7. Click "Deploy"

8. Wait for deployment (1-2 minutes)

9. Your site is live! URL: `https://navr-registry.vercel.app`

### Method 2: Using Vercel CLI

```bash
# Install Vercel CLI globally
npm install -g vercel

# Login to Vercel
vercel login
# Follow the browser login flow

# Deploy
vercel

# Follow prompts:
# Set up and deploy? Yes
# Which scope? (Select your account)
# Link to existing project? No
# What's your project's name? navr-registry
# In which directory is your code located? ./
# Want to modify settings? No

# Deploy to production
vercel --prod
```

## STEP 7: Add Environment Variables

1. Go to your project in Vercel Dashboard
2. Click "Settings" tab
3. Click "Environment Variables" in sidebar
4. Add variable:
   - Name: `POSTGRES_URL`
   - Value: (paste your database connection string)
   - Environment: Production, Preview, Development (check all)
5. Click "Save"

6. Redeploy:
   - Go to "Deployments" tab
   - Click "..." on latest deployment
   - Click "Redeploy"

## STEP 8: Initialize Database Schema

### Option A: Via Vercel Postgres SQL Editor

1. In Vercel Dashboard, go to "Storage" → Your database
2. Click "Query" tab
3. Copy contents from `database/schema.sql`
4. Paste in SQL editor
5. Click "Run"

### Option B: Via psql Command Line

```bash
# Install psql if not already installed
# On Mac: brew install postgresql
# On Ubuntu: sudo apt-get install postgresql-client

# Connect to database (use your POSTGRES_URL)
psql "postgresql://user:password@host:5432/database"

# Once connected, run:
\i database/schema.sql

# Exit
\q
```

### Option C: Via Database GUI Tool

1. Download TablePlus (https://tableplus.com) or DBeaver
2. Create new connection with your POSTGRES_URL
3. Open `database/schema.sql` file
4. Execute the SQL

## STEP 9: Verify Deployment

### Check Website:
1. Visit your Vercel URL: `https://navr-registry.vercel.app`
2. Test navigation between pages
3. Check if all sections load

### Check Database:
1. Try to view statistics page
2. Verify empty state shows correctly

### Check Logs:
1. In Vercel Dashboard → Project → Logs
2. Look for any errors

## STEP 10: Set Up Custom Domain (Optional)

1. Purchase domain: `navr.org.in`
   - Recommended: GoDaddy, Namecheap, BigRock (for .in domains)
   - Cost: ~₹800-1200/year

2. In Vercel Dashboard:
   - Go to Project → Settings → Domains
   - Click "Add"
   - Enter: `navr.org.in`
   - Click "Add"

3. Configure DNS (at your domain registrar):
   ```
   Type: A
   Name: @
   Value: 76.76.21.21
   TTL: 3600

   Type: CNAME
   Name: www
   Value: cname.vercel-dns.com
   TTL: 3600
   ```

4. Wait for DNS propagation (5 minutes - 48 hours)

5. Vercel will automatically provision SSL certificate

## STEP 11: Post-Deployment Setup

### Enable Analytics:
1. In Vercel Dashboard → Project → Analytics
2. Enable Vercel Analytics (free for hobby plan)

### Set Up Monitoring:
1. Sign up for UptimeRobot: https://uptimerobot.com
2. Add monitor:
   - Type: HTTPS
   - URL: Your Vercel URL
   - Interval: 5 minutes
3. Set up email alerts

### Add Team Members (if needed):
1. Vercel Dashboard → Project → Settings → Team
2. Invite team members by email

## STEP 12: Testing Checklist

- [ ] Home page loads correctly
- [ ] All navigation links work
- [ ] Submit form displays properly
- [ ] Search page is functional
- [ ] Statistics page shows data (or empty state)
- [ ] About page displays correctly
- [ ] Conference banner is visible
- [ ] Mobile responsive design works
- [ ] HTTPS is enabled (lock icon in browser)
- [ ] No console errors (F12 → Console)

## Troubleshooting

### Issue: "Build Failed"
**Solution**: Check Vercel build logs for specific error

### Issue: "Database connection failed"
**Solution**: 
1. Verify POSTGRES_URL is set correctly
2. Check database is running
3. Verify IP whitelist (if applicable)

### Issue: "404 on pages"
**Solution**: Check vercel.json routing configuration

### Issue: "Images not loading"
**Solution**: Check file paths start with /public/

## Useful Commands

```bash
# View Vercel project info
vercel info

# View environment variables
vercel env ls

# Pull environment variables to local
vercel env pull

# View deployment logs
vercel logs

# Remove deployment
vercel remove [deployment-url]

# Link local project to Vercel project
vercel link
```

## Cost Summary

### Free Tier (Hobby Plan):
- Vercel hosting: FREE
- Vercel Postgres: FREE (256 MB, 60 hrs compute/month)
- SSL certificate: FREE
- Analytics: FREE (basic)
- **Total: ₹0/month**

### When You Need to Upgrade:
- More than 100,000 monthly visitors: $20/month
- More than 256 MB database: $20/month for 512 MB
- Custom domains: Included free
- **Total: $0-40/month (₹0-3,300/month)**

## Next Steps After Deployment

1. Share URL with team for testing
2. Collect feedback
3. Add first 10-20 variations manually
4. Prepare for SOCACON 2026 launch
5. Create training materials for contributors
6. Set up support email: support@navr.org.in

## Support

If you encounter issues:
- Vercel Docs: https://vercel.com/docs
- Vercel Support: https://vercel.com/support
- Vercel Community: https://github.com/vercel/vercel/discussions

---

**Congratulations! Your NAVR website is now live! 🎉**

Time to deployment: 30-60 minutes
Ready for SOCACON 2026: April 3-4, 2026
