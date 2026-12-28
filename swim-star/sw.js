"use strict";
// Keeps the whole app on the iPhone so it works without internet.
const PREFIX = "swim-star-", CACHE = PREFIX + "1ba334d652";
const FILES = ["app.js", "content.js", "icon-180.png", "icon-192.png", "icon-512.png", "img/alltogether.png", "img/armshold.png", "img/armsstand.png", "img/arrowstand.png", "img/backboard.png", "img/backfloat.png", "img/backfloat_deep.png", "img/backfloat_help.png", "img/backkick.png", "img/board.png", "img/boardbreath.png", "img/boat.png", "img/breathwall.png", "img/bubbles.png", "img/carry.png", "img/climb.png", "img/diploma.png", "img/edgesit.png", "img/ferry.png", "img/fingers.png", "img/frontfloat.png", "img/frontfloat_help.png", "img/glide.png", "img/jump.png", "img/jumpcome.png", "img/jumpshapes.png", "img/jumpup.png", "img/lift.png", "img/monkey.png", "img/mushroom.png", "img/otter.png", "img/partyjump.png", "img/rhythm.png", "img/rings.png", "img/rocket.png", "img/roll.png", "img/rollback.png", "img/rollhelp.png", "img/shapes.png", "img/squat.png", "img/standback.png", "img/standfront.png", "img/star.png", "img/swim.png", "img/swimroll.png", "img/swimwall.png", "img/tunnel.png", "img/turnwall.png", "img/walk.png", "img/wallkick.png", "img/wallpush.png", "index.html", "manifest.webmanifest", "progress.js", "style.css"];
self.addEventListener("install", e => e.waitUntil(
  caches.open(CACHE).then(c => c.addAll(["./", ...FILES].map(f => new Request(f, { cache: "reload" })))).then(() => self.skipWaiting())));
self.addEventListener("activate", e => e.waitUntil(
  caches.keys().then(ks => Promise.all(ks.filter(k => k.startsWith(PREFIX) && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener("fetch", e => {
  if (e.request.method !== "GET" || !e.request.url.startsWith(self.registration.scope)) return;
  e.respondWith(caches.open(CACHE).then(c => c.match(e.request, { ignoreSearch: true })).then(r => r || fetch(e.request)));
});
