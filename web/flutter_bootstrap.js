// Start of the web app (2.2.0). Replaces Flutter's default bootstrap, whose
// service worker is deprecated. Our own worker (sw.js) keeps every file for
// offline use and adds the headers for cross-origin isolation, which GitHub
// Pages cannot send. Only an isolated page lets Safari keep the database in
// OPFS instead of IndexedDB.
//
// New versions: the browser checks sw.js on every start and when the app
// comes back to the front. A new worker downloads all files and then waits;
// the app shows „Neue Version bereit“ (not during a training) and only a tap
// on „Neu laden“ starts it. Never a reload by itself.
{{flutter_js}}
{{flutter_build_config}}

(async function () {
  const reloadKey = 'bodyfit-isolation-reload';
  const root = document.documentElement;
  let applying = false;

  function announceUpdate() {
    root.setAttribute('data-bodyfit-update', '1');
    window.dispatchEvent(new Event('bodyfit-update'));
  }

  function watchUpdates(registration) {
    function track(worker) {
      if (!worker) return;
      worker.addEventListener('statechange', () => {
        // Only an update: on the first visit there is no controller yet.
        if (worker.state === 'installed' && navigator.serviceWorker.controller) {
          announceUpdate();
        }
      });
    }
    // The browser may have found the new version while loading this page,
    // before this script ran: then it is installing or waiting already.
    registration.addEventListener('updatefound', () => track(registration.installing));
    track(registration.installing);
    if (registration.waiting && navigator.serviceWorker.controller) announceUpdate();
    window.addEventListener('bodyfit-apply-update', () => {
      if (!registration.waiting) return;
      applying = true;
      registration.waiting.postMessage('bodyfit-activate');
    });
    navigator.serviceWorker.addEventListener('controllerchange', () => {
      if (applying) window.location.reload();
    });
    // A web app on the home screen is rarely loaded anew: look for a new
    // version whenever it comes back to the front.
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'visible') registration.update().catch(() => {});
    });
  }

  // Sound (2.2.0): Safari plays Web Audio only after a tap, so every tap
  // wakes the audio up (after the app was in the background it sleeps
  // again). The rest timer then beeps without a tap of its own.
  let audio = null;
  function wakeAudio() {
    try {
      audio = audio || new (window.AudioContext || window.webkitAudioContext)();
      if (audio.state !== 'running') audio.resume();
    } catch (e) {
      audio = null;
    }
  }
  for (const type of ['pointerdown', 'touchend', 'keydown']) {
    document.addEventListener(type, wakeAudio, { capture: true, passive: true });
  }
  // tones: ms of tone, pause, tone …; volume in %.
  window.bodyfitTones = (tones, hz, volume) => {
    if (!audio || volume <= 0) return;
    if (audio.state !== 'running') audio.resume();
    const gain = 0.6 * Math.min(volume, 100) / 100;
    let at = audio.currentTime + 0.02;
    tones.forEach((ms, i) => {
      const seconds = ms / 1000;
      if (i % 2 === 0) {
        const osc = audio.createOscillator();
        const env = audio.createGain();
        osc.type = 'sine';
        osc.frequency.value = hz;
        // Short fades: no clicks.
        env.gain.setValueAtTime(0, at);
        env.gain.linearRampToValueAtTime(gain, at + 0.01);
        env.gain.setValueAtTime(gain, at + seconds - 0.02);
        env.gain.linearRampToValueAtTime(0, at + seconds);
        osc.connect(env).connect(audio.destination);
        osc.start(at);
        osc.stop(at + seconds);
      }
      at += seconds;
    });
  };

  if ('serviceWorker' in navigator) {
    try {
      const registration = await navigator.serviceWorker.register('sw.js', {
        updateViaCache: 'none',
      });
      watchUpdates(registration);
      await navigator.serviceWorker.ready;
      // First visit: this page was loaded before the worker existed, so it
      // lacks the headers, even if the worker already claimed it. Reload
      // once before Flutter starts, so the database opens in the isolated
      // page and is created in its final storage right away.
      if (!window.crossOriginIsolated && !sessionStorage.getItem(reloadKey)) {
        sessionStorage.setItem(reloadKey, '1');
        window.location.reload();
        return;
      }
    } catch (e) {
      console.warn('Service worker failed:', e);
    }
  }
  sessionStorage.removeItem(reloadKey);
  const config = {
    // No fonts from Google (CLAUDE.md rule 6): Barlow and Roboto are
    // bundled; a glyph they lack (e.g. an emoji typed by the user) stays
    // empty instead of being fetched from fonts.gstatic.com.
    fontFallbackBaseUrl: 'assets/no-font-fallback/',
  };
  _flutter.loader.load({
    config,
    onEntrypointLoaded: async (engineInitializer) => {
      const appRunner = await engineInitializer.initializeEngine(config);
      await appRunner.runApp();
      document.getElementById('splash')?.remove();
    },
  });
})();
