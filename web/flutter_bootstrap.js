// Start of the web app (2.2.0). Replaces Flutter's default bootstrap, whose
// service worker is deprecated: our own worker (sw.js) adds the headers for
// cross-origin isolation, which GitHub Pages cannot send. Only an isolated
// page lets Safari keep the database in OPFS instead of IndexedDB.
{{flutter_js}}
{{flutter_build_config}}

(async function () {
  const reloadKey = 'bodyfit-isolation-reload';
  if ('serviceWorker' in navigator) {
    try {
      await navigator.serviceWorker.register('sw.js');
      await navigator.serviceWorker.ready;
      // First visit: the worker is installed but does not control this page
      // yet. Reload once before Flutter starts, so the database opens in the
      // isolated page and is created in its final storage right away.
      if (!navigator.serviceWorker.controller &&
          !window.crossOriginIsolated &&
          !sessionStorage.getItem(reloadKey)) {
        sessionStorage.setItem(reloadKey, '1');
        window.location.reload();
        return;
      }
    } catch (e) {
      console.warn('Service worker failed:', e);
    }
  }
  sessionStorage.removeItem(reloadKey);
  _flutter.loader.load({
    config: {
      // No fonts from Google (CLAUDE.md rule 6): Barlow and Roboto are
      // bundled; a glyph they lack (e.g. an emoji typed by the user) stays
      // empty instead of being fetched from fonts.gstatic.com.
      fontFallbackBaseUrl: 'assets/no-font-fallback/',
    },
  });
})();
