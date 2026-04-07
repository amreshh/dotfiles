// // Session & Layout
// user_pref("browser.sessionstore.interval", 30000);
// user_pref("content.notify.interval", 100000);
//
// Network connections
user_pref("network.http.max-connections", 900);
user_pref("network.http.max-persistent-connections-per-server", 10);
//
// Hardware acceleration & rendering
user_pref("gfx.webrender.all", true);
//
// // Memory / Cache
// user_pref("browser.cache.memory.capacity", 524288);
// // user_pref("browser.cache.disk.capacity", 1048576);
//
// // Scrolling speed
// user_pref("general.smoothScroll", true);
// user_pref("mousewheel.min_line_scroll_amount", 30);

// ── Wayland / Hyprland integration ──
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
user_pref("widget.wayland.opaque-region.enabled", false);

// UI
user_pref(
  "browser.uiCustomization.state",
  '{"placements":{"widget-overflow-fixed-list":[],"unified-extensions-area":[],"nav-bar":["back-button","forward-button","home-button","stop-reload-button","customizableui-special-spring1","vertical-spacer","urlbar-container","customizableui-special-spring2","sidebar-button","downloads-button","fxa-toolbar-menu-button","unified-extensions-button","ublock0_raymondhill_net-browser-action"],"toolbar-menubar":["menubar-items"],"TabsToolbar":["tabbrowser-tabs","new-tab-button","alltabs-button"],"vertical-tabs":[],"PersonalToolbar":["personal-bookmarks"]},"seen":["developer-button","screenshot-button","ublock0_raymondhill_net-browser-action"],"dirtyAreaCache":["nav-bar","vertical-tabs","toolbar-menubar","TabsToolbar","PersonalToolbar"],"currentVersion":23,"newElementCount":5}',
);
user_pref("browser.toolbars.bookmarks.visibility", "never");

// Fonts
user_pref("browser.display.use_document_fonts", 0);
user_pref("font.default.x-western", "sans-serif");
user_pref("font.name.serif.x-western", "Inter Nerd Font Propo");
user_pref("font.name.sans-serif.x-western", "Inter Nerd Font Propo");
user_pref("font.name.monospace.x-western", "JetBrainsMono Nerd Font Mono");
user_pref("font.size.variable.x-western", 16);
user_pref("font.size.fixed.x-western", 12);
