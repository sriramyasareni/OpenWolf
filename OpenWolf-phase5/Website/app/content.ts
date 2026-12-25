export const REPO = ""; // e.g. "https://github.com/you/openwolf"

export const pages: Record<string, { title: string; items: string[] }> = {
  applications: { title: "Applications", items: [
    "Control Center: see and open the other apps.", "Clipboard: searchable text history with pins.",
    "Tiles: halves, quarters and thirds.", "Widgets: clock and system figures on the desktop.",
    "MenuBar: CPU, memory, disk and battery.", "Wallpaper: per-display pictures and rotation.",
    "Dock: a second Dock for favorites and running apps.", "Island: Music controls and a timer at the top of the screen.",
    "Trackpad: modifier and two-finger swipe shortcuts.", "Files: two-panel file manager.",
    "Unlock: a private note behind Touch ID or your password." ] },
  features: { title: "Features", items: ["Native Swift apps.", "No accounts, ads or paid plans.", "Each app runs on its own."] },
  documentation: { title: "Documentation", items: [
    "Tiles: allow Accessibility, then press Control+Option with an arrow key or Return.",
    "Trackpad: hold Control+Option and swipe with two fingers.",
    "Clipboard: click the menu bar icon to search and pin." ] },
  installation: { title: "Installation Guide", items: [
    "Requires macOS 14 or later.", "Unzip the download and drag the apps to Applications.",
    "If a build is not notarized, macOS blocks it at first. Allow it in System Settings, Privacy & Security, only if you trust the source." ] },
  faq: { title: "FAQ", items: [
    "Is it free? Yes.", "Does Unlock unlock my Mac? No.", "Can it restyle Apple’s Dock? No, OpenWolf Dock is a separate panel." ] },
  privacy: { title: "Privacy Policy", items: [
    "The apps collect no data and send nothing over the network.",
    "Clipboard history is stored unencrypted on your Mac. Clear all removes its entries.",
    "The Unlock note is stored in your Keychain.",
    "This website adds no analytics. Its hosting provider may keep server logs." ] },
  "open-source": { title: "Open Source", items: ["The source code and license are published in the project repository."] },
  contribute: { title: "Contribute", items: ["Report bugs with your macOS version and steps to reproduce.", "Run swift test before sending a change."] },
};
