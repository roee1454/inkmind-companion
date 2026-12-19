// Web Push for the Companion app. A separate service worker (its own scope), so it never touches the app's caching.
// The server sends {title, body, url, tag, icon, badge}; `url` is one of the server's routes (`/conversations/ID`).

const CHANNEL = 'inkmind-push';

// The server writes `/conversations/ID` and `/settings/ai`; the app's pages are `/chats/ID` and `/settings/bot`.
// (The same mapping as appRouteForLink in the app; the app checks the result again before navigating.)
function appPath(link) {
  if (typeof link !== 'string' || !link.startsWith('/')) return '/notifications';
  if (link.startsWith('/conversations/')) return '/chats/' + link.slice('/conversations/'.length);
  if (link === '/conversations') return '/chats';
  if (link === '/settings/ai') return '/settings/bot';
  return link;
}

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

self.addEventListener('push', (event) => {
  let data = {};
  try { data = event.data ? event.data.json() : {}; } catch (e) { data = { body: event.data ? event.data.text() : '' }; }
  const title = data.title || 'INKMIND';
  event.waitUntil(self.registration.showNotification(title, {
    body: data.body || '',
    icon: data.icon || '/icons/Icon-192.png',
    badge: data.badge || '/icons/Icon-192.png',
    tag: data.tag || undefined,
    renotify: !!data.tag,
    dir: 'rtl',
    lang: 'he',
    data: { url: data.url || '/notifications' },
  }));
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const link = (event.notification.data && event.notification.data.url) || '/notifications';
  event.waitUntil((async () => {
    const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    const open = windows.find((w) => 'focus' in w);
    if (open) {
      // The app is already running: bring it to the front and let it navigate itself (no reload).
      try { await open.focus(); } catch (e) {}
      const channel = new BroadcastChannel(CHANNEL);
      channel.postMessage({ type: 'open', link });
      channel.close();
      return;
    }
    // Not running: open it; the app reads `push_open` on start and goes there once signed in.
    await self.clients.openWindow('/?push_open=' + encodeURIComponent(link));
  })());
});

// The browser rotated the subscription: tell the app (it registers the new one on its next start).
self.addEventListener('pushsubscriptionchange', (event) => {
  event.waitUntil((async () => {
    const channel = new BroadcastChannel(CHANNEL);
    channel.postMessage({ type: 'resubscribe' });
    channel.close();
  })());
});
