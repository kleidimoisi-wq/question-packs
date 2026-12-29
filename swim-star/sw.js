"use strict";
// Keeps the whole app on the iPhone so it works without internet.
const PREFIX = "swim-star-", CACHE = PREFIX + "317ab0e81e";
const FILES = ["app.js", "content.js", "icon-180.png", "icon-192.png", "icon-512.png", "img/alltogether.png", "img/armshold.png", "img/armsstand.png", "img/backarms.png", "img/backarmsland.png", "img/backboard.png", "img/backfloat.png", "img/backfloat_deep.png", "img/backfloat_help.png", "img/backglide.png", "img/backkick.png", "img/backswim.png", "img/board.png", "img/boardbreath.png", "img/boat.png", "img/breathwall.png", "img/carry.png", "img/climb.png", "img/diploma.png", "img/ferry.png", "img/frontfloat.png", "img/glide.png", "img/jump.png", "img/jumpcome.png", "img/jumpshapes.png", "img/lift.png", "img/monkey.png", "img/otter.png", "img/partyjump.png", "img/rhythm.png", "img/rings.png", "img/rocket.png", "img/roll.png", "img/rollback.png", "img/rollhelp.png", "img/shapes.png", "img/star.png", "img/swim.png", "img/swimroll.png", "img/swimwall.png", "img/tunnel.png", "img/turnwall.png", "img/walk.png", "img/wallpush.png", "index.html", "manifest.webmanifest", "progress.js", "style.css"];
self.addEventListener("install", e => e.waitUntil(
  caches.open(CACHE).then(c => c.addAll(["./", ...FILES].map(f => new Request(f, { cache: "reload" })))).then(() => self.skipWaiting())));
self.addEventListener("activate", e => e.waitUntil(
  caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith(PREFIX) && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener("fetch", e => {
  if (e.request.method !== "GET" || !e.request.url.startsWith(self.registration.scope)) return;
  e.respondWith(caches.open(CACHE).then(c => c.match(e.request, { ignoreSearch: true })).then(r => r || fetch(e.request)));
});
