# Changelog

## v1.4.0 — public first release

Public rebuild of the author's daily-driver v1.3 dashboard.

### Added
- Neutral application id `dev.homestation.dashboard`
- English and Simplified Chinese UI, following the system language by default
- User-editable shortcuts for any launchable installed app
- Browser demo with clearly labeled simulated data
- Reproducible `build.sh` / `build.ps1` without machine-specific paths
- Optional charge-limit enable flag, off by default
- Configurable external-panel match string

### Changed
- Weather starts unconfigured; no personal coordinates are shipped
- Background photo replaced with an original CSS gradient
- Display id is detected at runtime instead of assuming id 3
- Root fallbacks run only when `su` is actually available
- Third-party app icons and names are no longer hard-coded as required shortcuts

### RC2.1
- Boot helper 90 no longer launches the dashboard; 91 is the only automatic launcher
- Uninstall removes only the HomeStation accessibility component

### RC2
- Public Full Dock scripts install into a separate namespace and refuse to overwrite a private deployment
- Boot helper retry loop no longer reuses the panel-count variable
- Build scripts no longer look for a private author toolchain directory
- Test signing keys default to the user config directory

### Not claimed as newly verified on hardware
v1.4.0 source changes have been built and checked locally. The daily phone was not reflashed or reinstalled for this public cut. Features that still need a fresh device pass are listed in the project docs.

## v1.3 — private daily driver
Manual launch, external-display attach once, no boot receiver. Not published as the public APK.
