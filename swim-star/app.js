"use strict";
const app = document.getElementById("app");
const KEY = "swimstar.course2"; // the first course used "swimstar.progress"
const BEST = "swimstar.best";
const read = k => { try { return localStorage.getItem(k); } catch { return null; } };
const write = (k, v) => { try { localStorage.setItem(k, v); return true; } catch { return false; } };

let progress = Progress.from(read(KEY));
function save() {
  if (!write(KEY, JSON.stringify({ sessions: progress.sessions })))
    alert("This result could not be saved. Turn off private browsing and open the app from its icon.");
}

/** Builds an element. Text is always inserted as text, never as HTML. */
function h(tag, props = {}, ...children) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props)) {
    if (v == null || v === false) continue;
    if (k.startsWith("on")) el.addEventListener(k.slice(2), v);
    else el.setAttribute(k, v === true ? "" : v);
  }
  el.append(...children.flat().filter(c => c != null && c !== false));
  return el;
}
const ICONS = {
  managed: "M4 13l5 6L20 5", nearly: "M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M12 3v18M12 8h7M12 12h9M12 16h7", again: "M5 5v5h5M5.5 9.5A8.5 8.5 0 1 1 4 14",
  back: "M15 4l-8 8 8 8", more: "M9 5l7 7-7 7", ring: "M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18M12 8a4 4 0 1 0 0 8a4 4 0 0 0 0-8M5.6 5.6l3.6 3.6M18.4 5.6l-3.6 3.6M5.6 18.4l3.6-3.6M18.4 18.4l-3.6-3.6",
};
function icon(name) {
  const ns = "http://www.w3.org/2000/svg", s = document.createElementNS(ns, "svg"), p = document.createElementNS(ns, "path");
  s.setAttribute("viewBox", "0 0 24 24"); s.setAttribute("aria-hidden", "true"); p.setAttribute("d", ICONS[name]); s.append(p);
  return s;
}
const drawing = (name, alt = "") => h("img", { src: `img/${name}.png`, alt, class: "drawing" });
const go = hash => { location.hash = hash; };
const lessonAt = id => DATA.lessons.find(l => l.id === Number(id));
const standalone = () => matchMedia("(display-mode: standalone)").matches || navigator.standalone === true;

function bar(title, back, right) {
  return h("header", { class: "bar" },
    back ? h("a", { class: "nav", href: back[1] }, icon("back"), back[0]) : h("span"),
    h("span", { class: "bar-title" }, title), right || h("span"));
}

// ---------- Home ----------
function home() {
  const next = progress.next;
  return [
    h("header", { class: "top" }, h("h1", {}, "Swim Star"),
      h("a", { class: "round", href: "#/safety", "aria-label": "Safety rules" }, icon("ring"))),
    !standalone() && h("p", { class: "tip" }, h("b", {}, "Put it on your Home Screen first. "),
      "Tap Share, then “Add to Home Screen”. Always start from the icon, because progress made here in the browser isn't copied to it."),
    next ? nextCard(next) : h("a", { class: "card done", href: "#/diploma" }, drawing("diploma"),
      h("h2", {}, "All 12 goals reached!"), h("span", { class: "big white" }, "Show the diploma")),
    h("div", { class: "pair" }, h("a", { href: "#/shy" }, "When she is shy"), h("a", { href: "#/best" }, "Her records")),
    h("h2", { class: "head" }, "Lessons"),
    h("ul", { class: "list" }, DATA.lessons.map(l => {
      const done = progress.isDone(l.id);
      return h("li", {}, h("a", { class: "row", href: `#/lesson/${l.id}` },
        h("span", { class: `num${done ? " ok" : ""}${l.deep ? " deep" : ""}` }, done ? icon("managed") : String(l.id)),
        h("span", { class: "grow" }, h("b", {}, l.title), h("small", {}, l.pool + (done ? ", goal reached" : ""))),
        icon("more")));
    })),
    h("p", { class: "note" }, `${progress.doneCount} of ${DATA.lessons.length} goals reached. Repeating a lesson is normal.`),
    h("p", { class: "note", id: "offline" }, offlineText()),
    h("button", { class: "danger", onclick() {
      if (confirm("Delete all progress and records in Swim Star?")) { progress = new Progress(); save(); write(BEST, "{}"); show(); }
    } }, "Delete all progress"),
  ];
}
function nextCard(l) {
  const again = progress.practiseAgain(l);
  return h("section", { class: `card${l.deep ? " deep" : ""}` }, drawing(l.img),
    h("p", { class: "over" }, `Next: lesson ${l.id}`), h("h2", {}, l.title), h("p", {}, l.goal),
    h("p", { class: "small" }, `${l.pool}, about ${l.minutes} minutes`),
    again.length > 0 && h("p", { class: "small" }, "Practise again: " + again.map(e => e.title).join(", ")),
    h("a", { class: "big white", href: `#/train/${l.id}` }, progress.unfinished(l.id, Date.now()) ? "Continue lesson" : "Start lesson"));
}

// ---------- Lesson ----------
function details(e) {
  const block = (t, x) => h("div", { class: "block" }, h("h3", {}, t), h("p", {}, x));
  return h("div", { class: "details" }, drawing(e.img, "Drawing: " + e.cue),
    h("p", { class: "say", lang: "de-CH" }, `«${e.say}»`),
    block("What she does", e.how), block("How you hold her", e.hold), block("Watch out for", e.mistake));
}
function lessonPage(l) {
  const done = progress.isDone(l.id), next = progress.next, visits = progress.history(l.id);
  return [
    bar(`Lesson ${l.id}`, ["Lessons", "#/"]),
    drawing(l.img), h("h1", {}, l.title),
    h("section", { class: "box" }, h("h3", {}, "Goal"), h("p", { class: "strong" }, l.goal),
      h("p", {}, `${l.pool}, about ${l.minutes} minutes`), h("p", {}, `Bring: ${l.bring}`)),
    h("section", { class: "box" }, h("h3", {}, "Safety"), h("p", {}, l.safety)),
    h("section", { class: "box brave" }, h("h3", {}, "If she is shy"), h("p", {}, l.shy)),
    progress.canTrain(l.id)
      ? h("a", { class: "big", href: `#/train/${l.id}` }, done ? "Practise this lesson again" : progress.unfinished(l.id, Date.now()) ? "Continue lesson" : "Start lesson")
      : h("p", { class: "note" }, `First reach the goal of lesson ${next.id}, ${next.title}. You can already read everything here.`),
    h("h2", { class: "head" }, "Exercises"),
    h("div", { class: "list" }, l.exercises.map(e => h("details", {},
      h("summary", { class: "row" }, h("img", { class: "thumb", src: `img/${e.img}.png`, alt: "" }),
        h("span", { class: "grow" }, h("b", {}, e.title), h("small", {}, `${e.part}, ${e.minutes} min`)), icon("more")),
      details(e)))),
    visits.length > 0 && h("h2", { class: "head" }, "Your visits"),
    visits.length > 0 && h("ul", { class: "list" }, visits.map(([, s]) => {
      const marks = Object.values(s.marks);
      const counts = RATINGS.map(([k, t]) => [marks.filter(m => m.rating === k).length, t]).filter(c => c[0]).map(c => `${c[1]}: ${c[0]}`).join(", ");
      return h("li", { class: "row" }, h("span", { class: "grow" },
        h("b", {}, new Date(Progress.start(s)).toLocaleString("en-GB", { weekday: "short", day: "numeric", month: "long", hour: "2-digit", minute: "2-digit" })),
        counts && h("small", {}, counts), s.goal && h("small", {}, s.goal.reached ? "Goal reached" : "Goal not reached yet")));
    })),
    done ? h("button", { class: "plain", onclick() { progress.clearGoal(l.id, Date.now()); save(); show(); } }, "Goal not reached after all")
      : l.id === next?.id && h("button", { class: "plain", onclick() {
        progress.setGoal(true, progress.unfinished(l.id, Date.now()) || newId(), l.id, Date.now()); save(); show();
      } }, "She can already do this"),
  ];
}

// ---------- Training ----------
const newId = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
let shownAt = 0;
let run = null; // the open lesson: { lesson, id, page }

function openRun(l) {
  if (run?.lesson === l) return;
  const id = progress.unfinished(l.id, Date.now()) || newId();
  const marks = progress.sessions[id]?.marks || {};
  const first = l.exercises.findIndex(e => !marks[e.id]);
  run = { lesson: l, id, page: first < 0 ? l.exercises.length : first };
}
function trainPage(l) {
  openRun(l);
  shownAt = Date.now();
  const { id, page } = run, total = l.exercises.length, visit = progress.sessions[id];
  const turn = p => { run.page = p; show(); };
  const head = [
    h("header", { class: "bar" }, h("a", { class: "nav", href: "#/" }, "Close"),
      h("span", { class: "bar-title" }, page < total ? `${page + 1} of ${total}` : "Goal"),
      h("button", { class: "nav", disabled: page === 0, onclick: () => turn(page - 1) }, "Back")),
    h("progress", { value: page, max: total, "aria-label": "Lesson progress" }),
  ];
  if (page < total) {
    const e = l.exercises[page];
    return [...head, h("p", { class: "over" }, `${e.part}, ${e.minutes} min`), h("h1", {}, e.title), details(e),
      h("div", { class: "rate" }, RATINGS.map(([k, t]) => h("button", {
        class: k, "aria-pressed": visit?.marks[e.id]?.rating === k ? "true" : "false",
        onclick() {
          if (Date.now() - shownAt < 350) return; // a double tap must not rate two exercises
          progress.rate(k, e.id, id, l.id, Date.now()); save(); turn(page + 1);
        },
      }, icon(k), t)))];
  }
  const set = reached => () => { progress.setGoal(reached, id, l.id, Date.now()); save(); show(); };
  const goal = visit?.goal;
  return [...head, drawing(l.img), h("h1", {}, "Did she reach the goal today?"), h("p", { class: "strong" }, l.goal),
    goal ? h("p", { class: "strong" }, goal.reached ? "Well done! She is ready for the next step." : "No problem. Repeat this lesson next time.") : null,
    goal ? h("a", { class: "big", href: "#/" }, "Finish") : h("button", { class: "big managed", onclick: set(true) }, "Yes, goal reached"),
    goal ? null : h("button", { class: "big nearly", onclick: set(false) }, "Not yet")];
}

// Keeps the screen on during a lesson, where the iPhone allows it.
let lock = null;
async function keepAwake(on) {
  try {
    if (on && !lock && document.visibilityState === "visible") {
      lock = "pending"; const l = await navigator.wakeLock.request("screen");
      l.addEventListener("release", () => { if (lock === l) lock = null; });
      lock = l; if (!run) keepAwake(false);
    } else if (!on && lock && lock !== "pending") { const l = lock; lock = null; await l.release(); }
  } catch { lock = null; }
}
document.addEventListener("visibilitychange", () => { if (run) keepAwake(true); });

// ---------- Safety and diploma ----------
const safetyPage = () => [
  bar("Safety first", ["Lessons", "#/"]), h("h1", {}, "Safety first"),
  h("ul", { class: "rules" }, DATA.safety.map(r => h("li", {}, r))),
  h("a", { class: "big", href: "#/", onclick: () => write("swimstar.safety", "1") }, "OK"),
];
const shyPage = () => [
  bar("When she is shy", ["Lessons", "#/"]), h("h1", {}, "When she is shy"),
  h("ul", { class: "rules" }, DATA.shy.map(r => h("li", {}, r))),
];

// ---------- Records, kept only on this iPhone ----------
const RECORDS = [
  ["front", "Swimming on her tummy", "m"], ["back", "Swimming on her back", "m"],
  ["lily", "Water lily (back float)", "seconds"], ["plane", "Aeroplane (tummy float)", "seconds"],
  ["rings", "Rings picked up", "rings"],
];
function readBest() {
  try { const b = JSON.parse(read(BEST)); return b && typeof b === "object" ? b : {}; } catch { return {}; }
}
function bestPage() {
  const best = readBest();
  return [bar("Her records", ["Lessons", "#/"]), h("h1", {}, "Her records"),
    h("p", {}, "For the two of you, not for comparing with others. Only write down what happened by itself. Don't test her for it, and never have contests in holding her breath."),
    h("div", { class: "list" }, RECORDS.map(([k, name, unit]) => {
      const set = n => {
        best[k] = Math.min(999, Math.max(0, Math.round(n) || 0));
        if (!write(BEST, JSON.stringify(best))) alert("This record could not be saved.");
      };
      const out = h("input", { class: "count", inputmode: "numeric", maxlength: 3, "aria-label": `${name}, ${unit}`, value: String(Number(best[k]) || 0),
        onfocus: () => out.select(), oninput: () => set(Number(out.value)), onblur: () => { out.value = String(best[k] || 0); } });
      const step = d => () => { set((best[k] || 0) + d); out.value = String(best[k]); };
      return h("div", { class: "row" }, h("span", { class: "grow" }, h("b", {}, name), h("small", {}, unit)),
        h("button", { class: "step", "aria-label": `${name}: less`, onclick: step(-1) }, "−"), out,
        h("button", { class: "step", "aria-label": `${name}: more`, onclick: step(1) }, "+"));
    })),
    h("p", { class: "note" }, "Saved only on this iPhone.")];
}

function drawDiploma(c, name, at) {
  const x = c.getContext("2d"), W = c.width, H = c.height, f = "ui-rounded, -apple-system, system-ui, sans-serif";
  const round = (a, b, w, hh, r) => { x.beginPath(); x.moveTo(a + r, b); x.arcTo(a + w, b, a + w, b + hh, r); x.arcTo(a + w, b + hh, a, b + hh, r); x.arcTo(a, b + hh, a, b, r); x.arcTo(a, b, a + w, b, r); x.closePath(); };
  x.clearRect(0, 0, W, H); x.fillStyle = "#0078A8"; round(0, 0, W, H, 60); x.fill();
  x.strokeStyle = "#fff"; x.lineWidth = 6; round(26, 26, W - 52, H - 52, 44); x.stroke();
  x.fillStyle = "#FFC72C"; x.beginPath();
  for (let i = 0; i < 10; i++) { const r = i % 2 ? 46 : 104, a = Math.PI * (i / 5 - 0.5); x.lineTo(W / 2 + r * Math.cos(a), 200 + r * Math.sin(a)); }
  x.closePath(); x.fill();
  x.fillStyle = "#fff"; x.textAlign = "center";
  const line = (t, y, size, weight) => { do { x.font = `${weight} ${size}px ${f}`; } while (x.measureText(t).width > W - 130 && --size > 12); x.fillText(t, W / 2, y); };
  line("Schwimm-Diplom", 420, 100, 700); line(name || " ", 540, 76, 600);
  line("kann gleiten, sich drehen und die ersten Meter", 655, 42, 400); line("auf dem Bauch und auf dem Rücken schwimmen.", 712, 42, 400);
  line(new Date(at).toLocaleDateString("de-CH", { day: "numeric", month: "long", year: "numeric" }), 815, 40, 400);
}
function diplomaPage() {
  if (progress.next) return [bar("Diploma", ["Lessons", "#/"]), h("p", { class: "note" }, "The diploma opens when all 12 goals are reached.")];
  const at = Math.max(...Object.values(progress.sessions).filter(s => s.goal?.reached).map(s => s.goal.at));
  const c = h("canvas", { width: 1080, height: 900, class: "diploma", role: "img", "aria-label": "Swim diploma" });
  const input = h("input", { id: "name", autocomplete: "off", maxlength: 40, value: read("swimstar.name") || "",
    oninput() { write("swimstar.name", input.value); drawDiploma(c, input.value.trim(), at); } });
  drawDiploma(c, input.value.trim(), at);
  return [bar("Diploma", ["Lessons", "#/"]), c, h("label", { for: "name" }, "Name on the diploma"), input,
    h("button", { class: "big", onclick() {
      c.toBlob(async b => {
        const file = new File([b], "Schwimm-Diplom.png", { type: "image/png" });
        if (navigator.canShare?.({ files: [file] })) { try { await navigator.share({ files: [file] }); } catch {} }
        else { const a = h("a", { href: URL.createObjectURL(file), download: file.name }); a.click(); setTimeout(() => URL.revokeObjectURL(a.href), 5000); }
      });
    } }, "Share or print")];
}

// ---------- Pages ----------
function show(moved) {
  const [, page, id] = location.hash.split("/");
  const l = lessonAt(id);
  if (page === "train" && l && !progress.canTrain(l.id) && run?.lesson !== l) return go(`#/lesson/${l.id}`);
  const training = page === "train" && !!l;
  if (!training) run = null;
  const y = scrollY;
  const nodes = training ? trainPage(l) : page === "lesson" && l ? lessonPage(l) : page === "safety" ? safetyPage() : page === "diploma" ? diplomaPage() : page === "shy" ? shyPage() : page === "best" ? bestPage() : home();
  app.className = training ? "training" : page || "home";
  app.replaceChildren(...nodes.filter(Boolean));
  scrollTo(0, moved || training ? 0 : y);
  keepAwake(training);
}
addEventListener("hashchange", () => show(true));
addEventListener("storage", e => { if (e.key === KEY) { progress = Progress.from(e.newValue); show(); } });

// ---------- Without internet ----------
let offline = false;
function offlineText() { return offline ? "Ready to use without internet." : "Getting ready for use without internet…"; }
if ("serviceWorker" in navigator) {
  // Show a new version straight away, but never in the middle of a lesson.
  if (navigator.serviceWorker.controller)
    navigator.serviceWorker.addEventListener("controllerchange", () => { if (!run) location.reload(); }, { once: true });
  navigator.serviceWorker.register("sw.js").catch(() => {});
  navigator.serviceWorker.ready.then(() => { offline = true; const n = document.getElementById("offline"); if (n) n.textContent = offlineText(); });
}
navigator.storage?.persist?.().catch(() => {});

if (!read("swimstar.safety") && !location.hash) location.replace("#/safety");
show(true);
