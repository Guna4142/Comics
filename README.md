# Comic Stories

Paste or upload a script, read it as a comic, share pages as pictures. Works offline.

## Get the Android APK
1. Create a new repository on github.com.
2. Upload everything in this folder, **including the hidden `.github` folder**.
3. Open the **Actions** tab and wait for "Build APK" to turn green.
4. Open that run and download **comic-stories-apk**.
5. Unzip it and install the APK on your phone.

If the web upload skips `.github`, create the file `.github/workflows/build-apk.yml` by hand and paste its contents.

## Script format
    TITLE: My story
    CAST: Priya = wife        (your own name for a built-in character)
    SCENE: Page name          (starts a new page)
    PANEL                     (starts a new box)
    PLACE: home
    PROP: table, food
    NOTE: Door opens
    PRIYA (happy): Hello!
    SHOW: DAD (calm)          (character without words)
    SCREEN: Question?         (phone screen; SCREEN (wrong): shows the red message)
    END: Last message

The **?** button in the app lists all people, faces, places and objects.
A full example is in `sample/no_blanks_no_dinner.txt`.

## Check after installing
- The example story opens and swipes through all pages.
- A pasted script shows Preview, and wrong lines are listed with their line number.
- Uploading a .txt file fills the script box.
- Share this page and Share all pages open the phone's share menu.
- Stories are still there after closing the app.
