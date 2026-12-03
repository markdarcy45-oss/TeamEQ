# TeamEQ - Google Play Store Launch Checklist

**Target Launch Date:** _____________  
**Current Status:** Pre-Development  
**Last Updated:** March 5, 2026

---

## 📱 PHASE 1: CONVERT WEB APP TO ANDROID APK

### Option A: Progressive Web App (PWA) Wrapper - FASTEST ⚡
**Timeline: 1-2 days**

- [ ] **Step 1.1:** Install Android Studio
  - Download from https://developer.android.com/studio
  - Install Android SDK and tools
  - Set up Android Virtual Device (AVD) for testing

- [ ] **Step 1.2:** Choose PWA wrapper approach
  - [ ] **Option A1:** Trusted Web Activity (TWA) - Recommended
    - Uses Chrome Custom Tabs
    - No JavaScript bridge needed
    - Best performance
    - Tool: Bubblewrap CLI
  - [ ] **Option A2:** WebView wrapper
    - More control over UI
    - Can add native features later
    - Tool: Apache Cordova or Capacitor

- [ ] **Step 1.3:** Make web app PWA-ready
  - [ ] Create `manifest.json` file:
    ```json
    {
      "name": "TeamEQ",
      "short_name": "TeamEQ",
      "start_url": "/",
      "display": "standalone",
      "background_color": "#ffffff",
      "theme_color": "#2563eb",
      "icons": [
        {
          "src": "/static/icon-192.png",
          "sizes": "192x192",
          "type": "image/png"
        },
        {
          "src": "/static/icon-512.png",
          "sizes": "512x512",
          "type": "image/png"
        }
      ]
    }
    ```
  - [ ] Add manifest link to base.html: `<link rel="manifest" href="/manifest.json">`
  - [ ] Create service worker for offline capability (optional but recommended)
  - [ ] Add mobile viewport meta tag: `<meta name="viewport" content="width=device-width, initial-scale=1">`

- [ ] **Step 1.4:** Install Bubblewrap CLI (if using TWA)
  ```bash
  npm install -g @bubblewrap/cli
  ```

- [ ] **Step 1.5:** Initialize TWA project
  ```bash
  bubblewrap init --manifest=https://teams-7g57.onrender.com/manifest.json
  ```

- [ ] **Step 1.6:** Build APK
  ```bash
  bubblewrap build
  ```

- [ ] **Step 1.7:** Test APK on emulator
  - [ ] Install on Android Virtual Device
  - [ ] Test all core features:
    - [ ] Login/Registration
    - [ ] Create league
    - [ ] Add players
    - [ ] Generate teams
    - [ ] Submit results
    - [ ] View statistics
  - [ ] Test on physical Android device
  - [ ] Test offline behavior

---

### Option B: Native Android App - BETTER LONG-TERM 🏗️
**Timeline: 2-4 weeks**

- [ ] **Step 2.1:** Choose framework
  - [ ] Flutter (recommended - single codebase, iOS later)
  - [ ] React Native (if you know React)
  - [ ] Kotlin/Java (native Android only)

- [ ] **Step 2.2:** Set up development environment
  - [ ] Install chosen framework SDK
  - [ ] Configure IDE (Android Studio or VS Code)
  - [ ] Set up version control for mobile code

- [ ] **Step 2.3:** Build API endpoints (if not already REST)
  - [ ] Convert Flask routes to RESTful API
  - [ ] Add authentication tokens (JWT)
  - [ ] Test API with Postman

- [ ] **Step 2.4:** Develop mobile app
  - [ ] Authentication screens
  - [ ] League management
  - [ ] Player roster
  - [ ] Team generation
  - [ ] Results entry
  - [ ] Statistics dashboard

- [ ] **Step 2.5:** Test thoroughly
  - [ ] Unit tests
  - [ ] Integration tests
  - [ ] UI/UX testing on multiple devices

**Note:** For your MVP, **Option A (PWA) is recommended** to get to market fast!

---

## 🔐 PHASE 2: CODE SIGNING & SECURITY

- [ ] **Step 3.1:** Generate signing key
  ```bash
  keytool -genkey -v -keystore teamequp-release-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias teamequp
  ```
  - [ ] Store keystore file securely (NEVER commit to Git!)
  - [ ] Document keystore password in secure location
  - [ ] Document key alias and password

- [ ] **Step 3.2:** Configure app signing
  - [ ] Update build.gradle with signing config
  - [ ] Create release build variant

- [ ] **Step 3.3:** Build signed APK/AAB
  ```bash
  # For APK
  ./gradlew assembleRelease
  
  # For AAB (App Bundle - recommended by Google)
  ./gradlew bundleRelease
  ```

- [ ] **Step 3.4:** Test signed build
  - [ ] Install on test device
  - [ ] Verify all features work
  - [ ] Check app size (should be <50MB)

---

## 🌐 PHASE 3: BACKEND & INFRASTRUCTURE

- [ ] **Step 4.1:** Ensure production server is stable
  - [ ] Render deployment working reliably
  - [ ] Database backups configured
  - [ ] SSL certificate valid (HTTPS)
  - [ ] Monitor uptime (UptimeRobot or similar)

- [ ] **Step 4.2:** Add API rate limiting
  - [ ] Install Flask-Limiter
  - [ ] Set limits: 100 requests/minute per IP
  - [ ] Return proper 429 errors

- [ ] **Step 4.3:** Set up error tracking
  - [ ] Sentry.io or similar service
  - [ ] Log crashes to backend
  - [ ] Set up email alerts

- [ ] **Step 4.4:** Performance optimization
  - [ ] Database query optimization
  - [ ] Add caching (Redis or Flask-Caching)
  - [ ] Compress responses (gzip)
  - [ ] Optimize images

- [ ] **Step 4.5:** Security hardening
  - [ ] Remove .env from GitHub (if still there)
  - [ ] Add .env to .gitignore
  - [ ] Rotate SECRET_KEY and DATABASE_URL
  - [ ] Add CORS headers for mobile app
  - [ ] Enable CSRF protection (Flask-WTF)
  - [ ] Sanitize all user inputs
  - [ ] Add rate limiting on auth endpoints

---

## 📄 PHASE 4: LEGAL & COMPLIANCE

- [ ] **Step 5.1:** Create Privacy Policy
  - [ ] What data you collect (username, password, game data)
  - [ ] How you use it (app functionality)
  - [ ] How you store it (encrypted, secure server)
  - [ ] User rights (delete account, export data)
  - [ ] Cookie policy (if applicable)
  - [ ] Host at: https://teams-7g57.onrender.com/privacy
  - [ ] Template: https://www.privacypolicygenerator.info/

- [ ] **Step 5.2:** Create Terms of Service
  - [ ] User responsibilities
  - [ ] Acceptable use policy
  - [ ] Liability limitations
  - [ ] Account termination conditions
  - [ ] Host at: https://teams-7g57.onrender.com/terms

- [ ] **Step 5.3:** Add GDPR compliance (if targeting EU)
  - [ ] Cookie consent banner
  - [ ] Data export functionality
  - [ ] Account deletion feature
  - [ ] Data retention policy

- [ ] **Step 5.4:** Add age gate (if needed)
  - [ ] Verify users are 13+ (COPPA compliance)
  - [ ] Add age confirmation on registration

---

## 🎨 PHASE 5: STORE LISTING ASSETS

- [ ] **Step 6.1:** App Icon
  - [ ] 512x512 PNG (32-bit with alpha)
  - [ ] High quality, recognizable at small sizes
  - [ ] ✅ Already created: teameq_icon_512.png

- [ ] **Step 6.2:** Feature Graphic
  - [ ] 1024x500 PNG or JPG
  - [ ] ✅ Already created: teameq_feature_graphic.png

- [ ] **Step 6.3:** Screenshots (CRITICAL - Use Real App!)
  - [ ] Minimum 2, maximum 8 screenshots
  - [ ] Dimensions: 1080x1920 (portrait) or 1920x1080 (landscape)
  - [ ] **ACTION REQUIRED:** Take real screenshots with placeholder data
  - [ ] Update database:
    ```sql
    -- Run this BEFORE taking screenshots
    UPDATE players SET name='Player A' WHERE id='1';
    UPDATE players SET name='Player B' WHERE id='2';
    -- ... rest of updates from your script
    UPDATE game_names SET name='Monday Night League' WHERE id=1;
    ```
  - [ ] Screenshot 1: Hero shot (team generation)
  - [ ] Screenshot 2: Statistics dashboard
  - [ ] Screenshot 3: Player roster
  - [ ] Screenshot 4: Results entry
  - [ ] Screenshot 5: League setup
  - [ ] Add captions to each screenshot
  - [ ] **Revert database immediately after:**
    ```sql
    -- Restore original data
    UPDATE players SET name='Alan' WHERE id='1';
    -- ... rest of revert script
    ```

- [ ] **Step 6.4:** Promotional Video (Optional but Recommended)
  - [ ] 30 seconds max
  - [ ] MP4, WebM, or 3GP
  - [ ] Max 100MB
  - [ ] Show: Login → Create League → Generate Teams → View Stats
  - [ ] Tool: OBS Studio (free screen recorder)

- [ ] **Step 6.5:** Content Rating Questionnaire
  - [ ] Complete Google Play's rating form
  - [ ] Expected rating: Everyone (E)
  - [ ] No violence, drugs, gambling, or adult content

---

## ✍️ PHASE 6: STORE LISTING TEXT

- [ ] **Step 7.1:** App Title
  - [ ] ✅ Already done: "TeamEQ - Balanced Teams Generator"
  - [ ] 50 character limit (currently 36) ✅

- [ ] **Step 7.2:** Short Description
  - [ ] ✅ Already done: "Create perfectly balanced teams in seconds using player rankings"
  - [ ] 80 character limit (currently 79) ✅

- [ ] **Step 7.3:** Full Description
  - [ ] ✅ Already done: See TeamEQ_PlayStore_Listing.md
  - [ ] 4000 character limit (currently 3,847) ✅
  - [ ] Copy from: TeamEQ_PlayStore_Listing.md

- [ ] **Step 7.4:** Keywords / Tags
  - [ ] team generator
  - [ ] balanced teams
  - [ ] sports league
  - [ ] fair teams
  - [ ] team maker
  - [ ] league management

- [ ] **Step 7.5:** Category Selection
  - [ ] Primary: Sports
  - [ ] Secondary: Tools

- [ ] **Step 7.6:** Contact Information
  - [ ] Developer name: Your name or "TeamEQ Labs"
  - [ ] Email: Create support@teameq.app or use personal email
  - [ ] Website: https://teams-7g57.onrender.com
  - [ ] Phone (optional): Your number

---

## 🏪 PHASE 7: GOOGLE PLAY CONSOLE SETUP

- [ ] **Step 8.1:** Create Google Play Developer Account
  - [ ] Go to: https://play.google.com/console
  - [ ] Pay $25 one-time registration fee
  - [ ] Verify identity (government ID, phone)
  - [ ] Set up two-factor authentication
  - [ ] Processing time: 1-2 days

- [ ] **Step 8.2:** Create App in Console
  - [ ] Click "Create App"
  - [ ] App name: TeamEQ
  - [ ] Default language: English (US)
  - [ ] App or game: App
  - [ ] Free or paid: Free
  - [ ] Accept developer agreements

- [ ] **Step 8.3:** Set Up App Details
  - [ ] App category: Sports
  - [ ] Tags: Add relevant tags
  - [ ] Contact details: Email, website
  - [ ] Privacy policy URL: https://teams-7g57.onrender.com/privacy

- [ ] **Step 8.4:** Store Listing
  - [ ] Upload all graphics (icon, feature graphic, screenshots)
  - [ ] Add app title, descriptions
  - [ ] Select content rating

- [ ] **Step 8.5:** Content Rating
  - [ ] Complete IARC questionnaire
  - [ ] Get rating certificate
  - [ ] Expected: Everyone

- [ ] **Step 8.6:** Pricing & Distribution
  - [ ] Countries: Select all or specific countries
  - [ ] Pricing: Free
  - [ ] Contains ads: No
  - [ ] In-app purchases: No (initially)
  - [ ] Content guidelines compliance

---

## 🚀 PHASE 8: FIRST RELEASE (INTERNAL TESTING)

- [ ] **Step 9.1:** Upload APK/AAB to Internal Testing Track
  - [ ] Go to "Testing" > "Internal testing"
  - [ ] Create new release
  - [ ] Upload your signed AAB/APK
  - [ ] Release name: "v1.0 - Initial Release"
  - [ ] Release notes:
    ```
    Initial release of TeamEQ
    - Create balanced teams automatically
    - Track player statistics
    - Manage multiple leagues
    - Submit match results
    ```

- [ ] **Step 9.2:** Add Internal Testers
  - [ ] Create email list of 5-10 testers
  - [ ] Add tester emails to console
  - [ ] Send them opt-in link
  - [ ] Wait for testers to join

- [ ] **Step 9.3:** Internal Testing (1 week minimum)
  - [ ] Testers install and use app
  - [ ] Collect feedback
  - [ ] Fix critical bugs
  - [ ] Upload new version if needed
  - [ ] Get at least 20+ hours of testing

---

## 🧪 PHASE 9: CLOSED BETA TESTING (OPTIONAL)

- [ ] **Step 10.1:** Promote to Closed Testing
  - [ ] Expand tester group to 50-100 people
  - [ ] Post in Reddit: "Looking for beta testers for sports team app"
  - [ ] Run for 2-4 weeks

- [ ] **Step 10.2:** Gather Feedback
  - [ ] Create Google Form for feedback
  - [ ] Monitor crash reports in Play Console
  - [ ] Track feature requests
  - [ ] Iterate on app

- [ ] **Step 10.3:** Polish App
  - [ ] Fix all reported bugs
  - [ ] Improve UI based on feedback
  - [ ] Optimize performance
  - [ ] Update screenshots if needed

---

## 🌍 PHASE 10: PRODUCTION RELEASE

- [ ] **Step 11.1:** Pre-Launch Checklist
  - [ ] All critical bugs fixed
  - [ ] App tested on 5+ different devices
  - [ ] No crashes in last 48 hours of testing
  - [ ] Privacy policy live and linked
  - [ ] Terms of service live and linked
  - [ ] Backend server stable (99%+ uptime last 7 days)
  - [ ] Monitoring/alerts configured
  - [ ] Customer support email set up

- [ ] **Step 11.2:** Submit for Review
  - [ ] Go to "Production" track
  - [ ] Create new release
  - [ ] Upload final APK/AAB
  - [ ] Add release notes
  - [ ] Review all store listing details
  - [ ] Click "Review Release"
  - [ ] Submit for review

- [ ] **Step 11.3:** Wait for Google Review
  - [ ] Review time: 1-7 days (usually 2-3 days)
  - [ ] Monitor email for feedback
  - [ ] Respond quickly to any rejection reasons
  - [ ] Common issues: Privacy policy, permissions, screenshots

- [ ] **Step 11.4:** App Goes Live! 🎉
  - [ ] Receive approval email
  - [ ] App visible in Play Store within hours
  - [ ] Share link: https://play.google.com/store/apps/details?id=your.package.name

---

## 📣 PHASE 11: LAUNCH DAY MARKETING

- [ ] **Step 12.1:** Social Media Announcement
  - [ ] Reddit posts:
    - [ ] r/football
    - [ ] r/soccercoaching
    - [ ] r/pickupbasketball
    - [ ] r/ultimate
    - [ ] r/recreationalleagues
  - [ ] Facebook groups (local sports leagues)
  - [ ] LinkedIn post
  - [ ] Twitter/X announcement

- [ ] **Step 12.2:** Friends & Family
  - [ ] Email everyone you know who plays sports
  - [ ] Ask for Play Store reviews (minimum 4 stars)
  - [ ] Get 10-20 reviews in first week

- [ ] **Step 12.3:** Create Landing Page (Optional)
  - [ ] Simple one-pager at teameq.app
  - [ ] Explain features
  - [ ] Link to Play Store
  - [ ] Collect email waitlist for iOS

- [ ] **Step 12.4:** Monitor Launch
  - [ ] Check Play Console daily
  - [ ] Respond to all reviews within 24 hours
  - [ ] Monitor crash reports
  - [ ] Track download numbers

---

## 📊 PHASE 12: POST-LAUNCH (FIRST 30 DAYS)

- [ ] **Step 13.1:** Daily Monitoring
  - [ ] Check crash reports
  - [ ] Read all reviews
  - [ ] Respond to user feedback
  - [ ] Monitor server load/uptime

- [ ] **Step 13.2:** Gather Metrics
  - [ ] Total downloads
  - [ ] Active users (DAU/MAU)
  - [ ] Retention rate
  - [ ] Crash-free rate (target >99%)
  - [ ] Average session length

- [ ] **Step 13.3:** Plan First Update
  - [ ] Fix top 3 reported bugs
  - [ ] Add most requested feature
  - [ ] Release v1.1 within 30 days

- [ ] **Step 13.4:** Marketing Iteration
  - [ ] Analyze which channels drove downloads
  - [ ] Double down on what works
  - [ ] A/B test screenshots
  - [ ] Optimize app store keywords

---

## 💰 PHASE 13: MONETIZATION (MONTH 2+)

- [ ] **Step 14.1:** Implement In-App Billing
  - [ ] Set up Google Play Billing
  - [ ] Add subscription products:
    - [ ] TeamEQ Basic: $1.99/year
    - [ ] TeamEQ Pro: $4.99/year (future)
  - [ ] Test purchase flow thoroughly

- [ ] **Step 14.2:** Add Subscription UI
  - [ ] Paywall screen
  - [ ] Free trial (7 days recommended)
  - [ ] Restore purchases button
  - [ ] Manage subscription link

- [ ] **Step 14.3:** Update Store Listing
  - [ ] Add "In-app purchases" declaration
  - [ ] Show pricing in screenshots
  - [ ] Update description with pricing

- [ ] **Step 14.4:** Monitor Conversion
  - [ ] Track conversion rate (target 10-20%)
  - [ ] A/B test pricing
  - [ ] Optimize paywall messaging

---

## 🔄 ONGOING MAINTENANCE

- [ ] **Weekly Tasks:**
  - [ ] Check crash reports
  - [ ] Respond to reviews
  - [ ] Monitor server uptime
  - [ ] Review analytics

- [ ] **Monthly Tasks:**
  - [ ] Release app update
  - [ ] Review and improve ASO (App Store Optimization)
  - [ ] Analyze user feedback trends
  - [ ] Plan next features

- [ ] **Quarterly Tasks:**
  - [ ] Major feature release
  - [ ] Marketing campaign
  - [ ] Review pricing strategy
  - [ ] Security audit

---

## 🚨 CRITICAL REMINDERS

### ⚠️ NEVER COMMIT THESE TO GIT:
- [ ] Keystore file (.jks)
- [ ] Keystore passwords
- [ ] API keys
- [ ] .env file
- [ ] Database credentials

### ✅ ALWAYS KEEP BACKUPS:
- [ ] Keystore file (3+ locations)
- [ ] Keystore passwords (password manager)
- [ ] Database backups (daily)
- [ ] Source code (GitHub + local)

### 📝 DOCUMENT EVERYTHING:
- [ ] Build process
- [ ] Signing keys location
- [ ] API endpoints
- [ ] Release procedures

---

## 🎯 REALISTIC TIMELINE

**PWA Approach (Recommended for MVP):**
- Week 1: PWA setup + testing (PHASE 1-2)
- Week 2: Backend hardening + legal docs (PHASE 3-4)
- Week 3: Store assets + listing (PHASE 5-6)
- Week 4: Google account + internal testing (PHASE 7-8)
- Week 5: Beta testing (PHASE 9)
- Week 6: Production release + marketing (PHASE 10-11)

**Total: 6 weeks to launch** 🚀

**Native App Approach:**
- Add 2-4 weeks for app development
- Total: 8-10 weeks to launch

---

## 📈 SUCCESS METRICS

### Week 1:
- [ ] 50+ downloads
- [ ] 10+ reviews (4.0+ stars)
- [ ] <1% crash rate

### Month 1:
- [ ] 200+ downloads
- [ ] 50+ active users
- [ ] 4.2+ star rating
- [ ] 30+ reviews

### Month 3:
- [ ] 1,000+ downloads
- [ ] 300+ active users
- [ ] First revenue milestone ($100)

---

## 🆘 TROUBLESHOOTING

**App Rejected?**
- [ ] Check email for specific reasons
- [ ] Common fixes:
  - [ ] Add/update privacy policy
  - [ ] Remove unnecessary permissions
  - [ ] Update screenshots
  - [ ] Fix content rating
- [ ] Resubmit within 24 hours

**Low Downloads?**
- [ ] Improve screenshots
- [ ] Add video preview
- [ ] Optimize description with keywords
- [ ] Get more reviews
- [ ] Cross-promote on social media

**High Crash Rate?**
- [ ] Check Play Console crash reports
- [ ] Fix top 3 crashes immediately
- [ ] Release hotfix update
- [ ] Test on more devices

---

## ✅ FINAL PRE-LAUNCH CHECKLIST

**Before clicking "Submit for Review":**

- [ ] App works on 5+ different Android devices
- [ ] No critical bugs in last 48 hours of testing
- [ ] Privacy policy live and accessible
- [ ] Terms of service live and accessible
- [ ] All screenshots are high quality and accurate
- [ ] App description is compelling and keyword-optimized
- [ ] Contact email is set up and monitored
- [ ] Backend server is stable (99%+ uptime)
- [ ] Monitoring/error tracking configured
- [ ] Backup of signing key stored securely
- [ ] You've tested the ENTIRE user flow 3+ times
- [ ] You're ready to respond to user support requests

**If all boxes checked: YOU'RE READY TO LAUNCH!** 🎉

---

## 📞 SUPPORT RESOURCES

**Documentation:**
- Google Play Console Help: https://support.google.com/googleplay/android-developer
- Android Developers: https://developer.android.com/distribute

**Communities:**
- r/androiddev (Reddit)
- Stack Overflow
- Android Developers Discord

**Tools:**
- Firebase (Analytics, Crashlytics): https://firebase.google.com
- Sentry (Error tracking): https://sentry.io
- App Annie (Analytics): https://www.appannie.com

---

**Good luck with your launch!** 🚀

Remember: **Done is better than perfect.** Ship your MVP, get user feedback, iterate quickly.

---

**Progress Tracking:**
- Total items: 180+
- Completed: ___
- In Progress: ___
- Blocked: ___
- % Complete: ____%

**Next Action:** _________________________

**Target Launch Date:** _________________________
