# GreenGuardian AI — Screen-by-Screen UX Specifications

This document defines the user experience (UX) specifications, purpose, layout hierarchy, actions, states, validation, navigation flows, and data sources for all application screens.

---

## 🧭 Bottom Navigation Architecture
The primary app navigation consists of 5 main tabs housed within a bottom navigation bar:
1. **Home**: Overview dashboard, quick scan action, eco progress summary, and sustainability tips.
2. **Scan**: Direct access to camera capture or gallery picker for instant AI waste classification.
3. **Explore**: Discovery hub for reuse ideas, search assistant, safety guides, and shopping alternatives.
4. **Projects**: Personal upcycling project management (CRUD) and historical scan logs.
5. **Profile**: User account details, accumulated eco metrics, settings, and logout.

---

## 📱 Complete Screen Specifications

### 1. Splash Screen
- **Scope**: Core
- **Purpose**: App launch initialization, branding display, and auto-login check via secure storage.
- **Layout Hierarchy**: Centered app logo (Forest Green eco icon), app title, subtitle, and bottom loading spinner.
- **Primary Action**: Automatic routing to Home (if authenticated) or Onboarding/Login (if unauthenticated).
- **Secondary Actions**: None.
- **States**: Loading (verifying token).
- **Validation**: None.
- **Navigation Entry/Exit**: App cold start ➔ Home or Login.
- **Data Source**: Local SecureStorage (JWT token verification via `/api/v1/auth/me`).

### 2. Onboarding Screen
- **Scope**: Core (First-time launch)
- **Purpose**: Introduce key value propositions (AI Scanner, Upcycling Ideas, Eco Progress).
- **Layout Hierarchy**: PageView carousel with illustration graphics, title headline, descriptive subtitle, page indicator dots, and "Get Started" button.
- **Primary Action**: Advance to Signup/Login.
- **Secondary Actions**: Skip onboarding.
- **States**: Default, Swiped.
- **Validation**: None.
- **Navigation Entry/Exit**: Splash (first launch) ➔ Login / Signup.
- **Data Source**: Local static assets.

### 3. Signup Screen
- **Scope**: Core
- **Purpose**: Register a new user account with secure credentials.
- **Layout Hierarchy**: App bar, scrollable form container with Username, Email, Password fields, Submit button, and "Already have an account? Login" link.
- **PrimaryAction**: Submit registration request.
- **Secondary Actions**: Navigate to Login.
- **States**: Default, Loading, Error (duplicate email/username, weak password).
- **Validation**: Username ≥ 3 chars, valid email format regex, Password ≥ 6 chars.
- **Navigation Entry/Exit**: Onboarding/Login ➔ Home (upon success).
- **Data Source**: `POST /api/v1/auth/signup`.

### 4. Login Screen
- **Scope**: Core
- **Purpose**: Authenticate existing users and issue JWT token.
- **Layout Hierarchy**: App bar, email & password input fields, Login button, forgot password text, and "Create an account" link.
- **Primary Action**: Submit login credentials.
- **Secondary Actions**: Navigate to Signup.
- **States**: Default, Loading, Error (invalid credentials, rate-limited).
- **Validation**: Non-empty email & password.
- **Navigation Entry/Exit**: Onboarding/Signup ➔ Home (upon success).
- **Data Source**: `POST /api/v1/auth/login`.

### 5. Home Screen
- **Scope**: Core (Bottom Nav Tab 1)
- **Purpose**: Central dashboard displaying eco score summary, quick scan CTA, recent scans, and daily sustainability tips.
- **Layout Hierarchy**: Custom App Bar with notification bell, greeting banner & eco score card, Quick Scan banner CTA, Recent Scans horizontal list, and Daily Tip card.
- **Primary Action**: Tap Quick Scan to jump to Scanner tab.
- **Secondary Actions**: Tap recent scan item to view result details.
- **States**: Loading, Empty (no recent scans), Success.
- **Validation**: None.
- **Navigation Entry/Exit**: Bottom Nav ➔ Scan tab, Scan Result detail.
- **Data Source**: `GET /api/v1/auth/me`, `GET /api/v1/scans?limit=5`.

### 6. Scan Screen
- **Scope**: Core (Bottom Nav Tab 2)
- **Purpose**: Provide camera capture and gallery upload triggers for waste classification.
- **Layout Hierarchy**: Centered illustrative graphic, dual action buttons ("Capture Photo with Camera", "Upload from Gallery"), and tips notice.
- **Primary Action**: Open device camera or photo picker.
- **Secondary Actions**: None.
- **States**: Default, Permission Requested, Loading.
- **Validation**: Verify image file selected.
- **Navigation Entry/Exit**: Bottom Nav ➔ Image Preview Screen.
- **Data Source**: Device camera / ImagePicker plugin.

### 7. Image Preview Screen
- **Scope**: Core
- **Purpose**: Allow users to inspect captured/uploaded image before running AI classification.
- **Layout Hierarchy**: App bar, full-width rounded image preview, "Retake Photo" secondary button, and "Analyze Waste" primary button.
- **Primary Action**: Proceed to Analysis & TFLite inference.
- **Secondary Actions**: Retake / pick different image.
- **States**: Default, Loading analysis.
- **Validation**: Non-null image file.
- **Navigation Entry/Exit**: Scan Screen ➔ Analysis Screen.
- **Data Source**: Local image file path.

### 8. Analysis Screen
- **Scope**: Core
- **Purpose**: Display animated processing indicator while on-device TensorFlow Lite CNN model classifies the image.
- **Layout Hierarchy**: Centered pulsing eco-leaf loader, progress message ("Analyzing material composition...", "Running TFLite inference..."), and estimated time indicator.
- **Primary Action**: Automatic completion transition.
- **Secondary Actions**: Cancel.
- **States**: Processing, Error (model inference failure).
- **Validation**: None.
- **Navigation Entry/Exit**: Image Preview ➔ Results Screen.
- **Data Source**: On-device TensorFlow Lite Interpreter (`garbage_classifier.tflite`).

### 9. Results Screen
- **Scope**: Core
- **Purpose**: Display AI prediction category (e.g., Plastic, Paper, Glass), confidence score percentage, and handle uncertain/unsupported predictions.
- **Layout Hierarchy**: App bar, categorized result header with confidence progress ring, warning banner if confidence < threshold, primary "View Reuse Ideas" button, and "Report Prediction Error" correction button.
- **Primary Action**: View curated reuse ideas for the detected category.
- **Secondary Actions**: Submit feedback / manual category correction.
- **States**: High Confidence Result, Uncertain Result (manual category picker).
- **Validation**: None.
- **Navigation Entry/Exit**: Analysis Screen ➔ Reuse Ideas Screen / Feedback Modal.
- **Data Source**: On-device TFLite output + Backend sync (`POST /api/v1/scans`).

### 10. Reuse Ideas Screen
- **Scope**: Core (Explore sub-feature)
- **Purpose**: Display curated upcycling and reuse ideas compatible with the scanned waste category.
- **Layout Hierarchy**: App bar with category filter chips, search bar, list of reuse idea cards (showing title, difficulty badge, estimated time, and thumbnail).
- **Primary Action**: Tap a reuse card to view full Idea Details.
- **Secondary Actions**: Filter by difficulty (Easy, Medium, Hard).
- **States**: Loading, Empty (no ideas found), Success list.
- **Validation**: None.
- **Navigation Entry/Exit**: Results Screen / Explore Tab ➔ Idea Details Screen.
- **Data Source**: `GET /api/v1/reuse-ideas?category=<category>`.

### 11. Idea Details Screen
- **Scope**: Core
- **Purpose**: Show comprehensive breakdown of a specific reuse project, including required materials, time, and difficulty.
- **Layout Hierarchy**: App bar with bookmark action, project hero image, overview metadata row (difficulty, time, category), materials checklist, and "Start DIY Project" primary button.
- **Primary Action**: Create a personal project from this idea.
- **Secondary Actions**: Share idea.
- **States**: Loading, Success.
- **Validation**: None.
- **Navigation Entry/Exit**: Reuse Ideas Screen ➔ DIY Guide Screen / My Projects.
- **Data Source**: `GET /api/v1/reuse-ideas/<idea_id>`.

### 12. DIY Guide Screen
- **Scope**: Core
- **Purpose**: Step-by-step instructions with safety warnings for completing an upcycling project.
- **Layout Hierarchy**: App bar, progress indicator, expandable step-by-step instruction cards, prominent safety warning banner at top, and "Mark as Completed" button.
- **Primary Action**: Complete steps and mark project finished.
- **Secondary Actions**: Previous/Next step navigation.
- **States**: Step view, Completed view.
- **Validation**: None.
- **Navigation Entry/Exit**: Idea Details ➔ Projects Tab.
- **Data Source**: Local/API step data.

### 13. My Projects Screen
- **Scope**: Core (Bottom Nav Tab 4 - Projects)
- **Purpose**: Manage personal upcycling projects (In Progress and Completed).
- **Layout Hierarchy**: App bar, tab bar ("In Progress", "Completed"), list of project cards with progress bars and status chips, and Floating Action Button ("+ Custom Project").
- **Primary Action**: Tap project card to view Project Details.
- **Secondary Action**: Create new custom project.
- **States**: Loading, Empty state ("No active projects yet. Scan waste to start!"), Success list.
- **Validation**: None.
- **Navigation Entry/Exit**: Bottom Nav ➔ Project Details Screen.
- **Data Source**: `GET /api/v1/projects`.

### 14. Project Details Screen
- **Scope**: Core
- **Purpose**: View and update project status, add progress notes, and upload "After" completion photos.
- **Layout Hierarchy**: App bar with edit/delete options, Before/After image comparison view, status selector, notes text field, and "Upload After Photo & Complete" button.
- **Primary Action**: Update project completion status.
- **Secondary Actions**: Delete project.
- **States**: In Progress, Completed Success.
- **Validation**: Required after image when marking completed.
- **Navigation Entry/Exit**: My Projects Screen ➔ Projects Tab.
- **Data Source**: `PUT /api/v1/projects/<project_id>`.

### 15. Scan History Screen
- **Scope**: Core (Projects tab sub-section)
- **Purpose**: Review historical waste scan logs and past AI predictions.
- **Layout Hierarchy**: App bar, chronological list of scan history items (thumbnail, category chip, confidence %, timestamp).
- **Primary Action**: Tap history item to re-view results or reuse ideas.
- **Secondary Actions**: Delete history item.
- **States**: Loading, Empty, Success list.
- **Validation**: None.
- **Navigation Entry/Exit**: Projects Tab / Profile ➔ Results / Reuse Ideas.
- **Data Source**: `GET /api/v1/scans`.

### 16. Eco Challenges & Progress Screen
- **Scope**: Core
- **Purpose**: Track real user environmental impact (waste diverted in kg, total scans, completed projects) and claim unlocked badges.
- **Layout Hierarchy**: App bar, Impact Summary card (kg diverted, points), Unlocked Badges grid, and Active Eco Challenges list.
- **Primary Action**: Claim completed challenge rewards.
- **Secondary Actions**: View badge details.
- **States**: Loading, Success.
- **Validation**: None.
- **Navigation Entry/Exit**: Home / Profile ➔ Progress Screen.
- **Data Source**: `GET /api/v1/eco-progress`.

### 17. Profile Screen
- **Scope**: Core (Bottom Nav Tab 5)
- **Purpose**: Manage user account details, view eco achievements, access settings, and log out.
- **Layout Hierarchy**: App bar, user avatar & username/email header, Eco stats summary row, menu list tiles (Settings, Safety Guidelines, Eco Shopping, Help & FAQ), and Logout button.
- **Primary Action**: Tap menu tile to navigate.
- **Secondary Actions**: Logout.
- **States**: Loading, Authenticated view.
- **Validation**: None.
- **Navigation Entry/Exit**: Bottom Nav ➔ Settings / Login (on logout).
- **Data Source**: `GET /api/v1/auth/me`.

### 18. Settings Screen
- **Scope**: Core
- **Purpose**: Configure app preferences (notifications, dark mode toggle, backend environment/LAN IP settings).
- **Layout Hierarchy**: App bar, toggle list tiles (Push notifications, Dark theme), API Base URL config card, and App version info.
- **Primary Action**: Toggle settings.
- **Secondary Actions**: Save LAN IP configuration.
- **States**: Default.
- **Validation**: Valid IP format if custom LAN IP entered.
- **Navigation Entry/Exit**: Profile Screen ➔ Profile Screen.
- **Data Source**: Local SharedPreferences / EnvConfig.

### 19. Help & FAQ Screen
- **Scope**: Core
- **Purpose**: Provide user guide, troubleshooting steps, and app documentation.
- **Layout Hierarchy**: App bar, searchable FAQ accordion list, and support contact card.
- **Primary Action**: Expand FAQ item.
- **Secondary Actions**: Search FAQs.
- **States**: Default.
- **Validation**: None.
- **Navigation Entry/Exit**: Profile Screen ➔ Profile Screen.
- **Data Source**: Local static content.

### 20. AI Search Assistant Screen `[OPTIONAL]`
- **Scope**: Optional
- **Purpose**: Natural language text search for recycling advice and environmental guidance.
- **Layout Hierarchy**: App bar, search query text field, quick suggestion chips ("How to recycle batteries?", "Can pizza boxes be recycled?"), and results container.
- **Primary Action**: Submit search query.
- **Secondary Actions**: Tap suggestion chip.
- **States**: Default, Loading, Success results.
- **Validation**: Non-empty query.
- **Navigation Entry/Exit**: Explore Tab ➔ Search Results.
- **Data Source**: `GET /api/v1/external/search?q=<query>`.

### 21. Safety Checker Screen
- **Scope**: Core
- **Purpose**: Essential safety guidelines for handling hazardous waste items (Batteries, Broken Glass, Sharp Metals, Chemicals, E-Waste).
- **Layout Hierarchy**: App bar, warning notice banner, category cards with hazard warning icons, protective gear checklist, and safe disposal instructions.
- **Primary Action**: Expand hazard category for safety instructions.
- **Secondary Actions**: Share safety tip.
- **States**: Default.
- **Validation**: None.
- **Navigation Entry/Exit**: Explore / Profile ➔ Safety Checker.
- **Data Source**: `GET /api/v1/safety/guidelines`.

### 22. Recycling Locator Screen `[OPTIONAL]`
- **Scope**: Optional
- **Purpose**: Discover nearby recycling centers and drop-off points.
- **Layout Hierarchy**: App bar, area search bar or map view placeholder, list of nearby recycling facilities with address, accepted materials, and opening hours.
- **Primary Action**: Search facilities by area name.
- **Secondary Actions**: Call facility / get directions.
- **States**: Loading, Success list, Empty.
- **Validation**: None.
- **Navigation Entry/Exit**: Explore Tab ➔ Locator.
- **Data Source**: `GET /api/v1/external/recycling-locator`.

### 23. Community Showcase & Create Screen
- **Scope**: Core (Explore / Community sub-feature)
- **Purpose**: Share before/after upcycling success stories with the community and view others' projects.
- **Layout Hierarchy**: App bar, feed of community post cards (user name, before/after images, project title, like button, report button), and Floating Action Button ("+ Share Project").
- **Primary Action**: Like post or share new project.
- **Secondary Actions**: Report post for moderation.
- **States**: Loading, Empty feed, Success feed.
- **Validation**: Required title and images for new post.
- **Navigation Entry/Exit**: Explore Tab ➔ Community Feed / Create Post.
- **Data Source**: `GET /api/v1/community/posts`, `POST /api/v1/community/posts`.

### 24. Eco Shopping Assistant Screen
- **Scope**: Core
- **Purpose**: Educational catalog of sustainable, zero-waste product alternatives (not checkout/payment).
- **Layout Hierarchy**: App bar, category filter chips, product recommendation cards (eco-friendly alternative description, sustainability rating, benefits).
- **Primary Action**: Tap item to read eco-friendly benefits.
- **Secondary Actions**: Filter by category.
- **States**: Loading, Success.
- **Validation**: None.
- **Navigation Entry/Exit**: Explore Tab ➔ Eco Shopping.
- **Data Source**: `GET /api/v1/eco-shopping/items`.
