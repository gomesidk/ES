# CHANGELOG

## [1.0.0] – 2025-05-21

### Value to Users
This increment improves user experience by introducing dynamic event logic with QR code scanning, a more accurate carbon score system, a functional rewards display, and background geolocation — making the app more interactive, useful, and responsive to real-world behavior.

---

### Core Changes
- API Geolocator now works in background mode. *(Closes PBI #4)*
- Implemented QR codes to trigger event logic. *(Closes PBI #21)
- Refactored event logic:
  - Now dynamically fetched from a Firebase collection.
  - Event list is displayed based on Firebase data.
- Added point system linked to events. *(Closes PBI #8)*
- Rewards display is now functional. *(Closes PBI #8)*
- Logout functionality now works properly. *(Closes PBI #22)*
- Carbon Score calculation updated: Now based on category averages 

---

### Carbon Emissions Data
- Optimized storage of carbon emission values in Firebase:
  - Switched from single variable to arrays.
  - Enables average calculation and faster Firebaser data access.

---

### User Profile
- Improved user profile with new features:
  - Display of additional user information.
  - Management of permissions.

---

### UI and Navigation
- Improved UI of activities.
- Updated progress bars on the dashboard 
- Fixed navigation issue in Daily Activities.
---

### Authentication
- Removed Google Sign-In, Google Sign-Up, and Apple Sign-In. *(Closes PBI #26)*
