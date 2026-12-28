"use strict";
// What the app remembers. Same rules as Little Swimmer; times are in milliseconds.
const RATINGS = [["managed", "Managed it"], ["nearly", "Nearly"], ["again", "Repeat"]];
const RESUME = 4 * 3600 * 1000;

class Progress {
  constructor(sessions = {}) { this.sessions = sessions; }

  static from(text) {
    try {
      const s = JSON.parse(text).sessions;
      return new Progress(s && typeof s === "object" ? s : {});
    } catch { return new Progress(); }
  }

  entry(id, lesson) { return this.sessions[id] ??= { lesson, marks: {}, goal: null }; }
  rate(rating, exercise, id, lesson, now) { this.entry(id, lesson).marks[exercise] = { rating, at: now }; }
  setGoal(reached, id, lesson, now) { this.entry(id, lesson).goal = { reached, at: now }; }
  clearGoal(lesson, now) {
    for (const s of Object.values(this.sessions))
      if (s.lesson === lesson && s.goal?.reached) s.goal = { reached: false, at: now };
  }

  static start(s) { return Math.min(...Object.values(s.marks).map(m => m.at), ...(s.goal ? [s.goal.at] : [])); }
  /** Visits as [id, session], newest first. */
  history(lesson) {
    return Object.entries(this.sessions).filter(([, s]) => s.lesson === lesson)
      .sort((a, b) => Progress.start(b[1]) - Progress.start(a[1]));
  }
  isDone(lesson) { return Object.values(this.sessions).some(s => s.lesson === lesson && s.goal?.reached); }
  get doneCount() { return DATA.lessons.filter(l => this.isDone(l.id)).length; }
  get next() { return DATA.lessons.find(l => !this.isDone(l.id)); }
  canTrain(lesson) { return this.isDone(lesson) || this.next?.id === lesson; }
  unfinished(lesson, now) {
    return this.history(lesson).find(([, s]) => !s.goal && now - Progress.start(s) < RESUME)?.[0];
  }
  /** Exercises that were not fully managed at the last visit. */
  practiseAgain(lesson) {
    const last = this.history(lesson.id).find(([, s]) => Object.keys(s.marks).length)?.[1];
    return last ? lesson.exercises.filter(e => last.marks[e.id] && last.marks[e.id].rating !== "managed") : [];
  }
}
