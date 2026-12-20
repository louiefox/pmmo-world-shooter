"use strict";
function inventory(content, header) {
  header.prepend(make("h2", "Loadout"));
  const { storage, profile } = state;
  if (!storage || !profile?.layout) return content.append("Loading gear…");
  const stash = make("section");
  stash.append(
    make("h3", "Personal stash"),
    storage.panel
      ? grid("stash", storage.panel.width, storage.panel.height)
      : make("p", "Return to camp to use the stash."),
  );
  const columns = make("div", null, "columns");
  columns.append(equipment(profile.layout), bags(profile.layout), stash);
  content.append(columns, actions());
}
let hitTimer;
ui.receive("hit", (h) => {
  const el = $("hit");
  el.className = (h.head ? "head " : "") + (h.lethal ? "lethal" : "");
  el.hidden = false;
  clearTimeout(hitTimer);
  hitTimer = setTimeout(() => (el.hidden = true), h.lethal ? 360 : 220);
});
ui.receive("replay", (r) => {
  text("versus", r.killer + "   /   " + r.victim);
  meter("time", r.progress, 1);
});
function score(h) {
  const d = h.data,
    gate = d.game === "gate",
    match = d.game && !gate;
  $("score").hidden = !d.game && d.deployed == null;
  $("teams").hidden = !match && !(gate && !d.round);
  $("extract").hidden = d.progress == null;
  meter("extract", d.progress, 1);
  const compass =
    !d.game && d.deployed && d.distance != null && d.remaining == null;
  $("score").classList.toggle("tracking", !!compass);
  $("compass").hidden = !compass;
  let title = "BASE CAMP",
    hint = "Tab   Gear & stash    /    Gunfight left    /    Raid ahead";
  if (gate) {
    title = "GUNFIGHT   /   BEST OF " + h.rounds;
    hint = d.round
      ? "Round " + d.round + " in progress. Teams reopen after the match."
      : "One life each. New shared gun every round. Your gear stays safe.\n" +
        (d.open
          ? "Close inventory to join"
          : (d.team || "Choose a team") +
            "   /   " +
            (d.seconds != null
              ? "Starting in " + d.seconds + " s"
              : "Waiting for an opponent") +
            "   ·   Step off to cancel");
  } else if (match) {
    title = "ROUND " + d.round + " / " + h.rounds + "   ·   TEAM " + d.team;
    hint =
      d.status +
      "   /   " +
      (d.game === "break"
        ? "Next   " + d.nextWeapon
        : d.game === "result"
          ? "To camp"
          : "Time limit counts lives, then HP");
  } else if (d.lost) {
    title = "RAID LOST";
    hint = "Returning to base camp";
  } else if (d.waiting) {
    title = "DEPLOYMENT";
    hint = "Close inventory to deploy";
  } else if (d.deployed) {
    title = "PINE RIDGE   /   PvPvE";
    hint = "Searching for extraction";
    if (compass) {
      const c = Math.cos(h.yaw),
        s = Math.sin(h.yaw),
        k = 17 / Math.max(1, d.distance);
      $("bearing").style.transform =
        "translate(" +
        k * (d.dx * c - d.dz * s) +
        "px," +
        k * (d.dx * s + d.dz * c) +
        "px)";
      hint =
        d.distance <= 20
          ? "Green X   " + d.distance + " m   /   Hold for " + h.hold + " s"
          : "Extract   " +
            d.distance +
            " m   /   " +
            Math.abs(d.dx) +
            (d.dx >= 0 ? " E   " : " W   ") +
            Math.abs(d.dz) +
            (d.dz >= 0 ? " S" : " N");
    }
    if (d.remaining != null) {
      title = "EXTRACTING   " + d.remaining + " s";
      hint = "Stay inside the green lines with inventory closed";
    }
  } else if (d.queued)
    hint = "Gunfight   " + d.queued + " queued   /   Join at the left gate";
  text("heading", title);
  text("hint", hint);
  text(
    "blue",
    gate ? "[B] BLUE   " + d.blue : d.blue + "    " + d.blueAlive + " alive",
  );
  text(
    "orange",
    gate ? "[O] ORANGE   " + d.orange : d.orangeAlive + " alive    " + d.orange,
  );
  text("clock", match ? d.seconds + "s" : "");
}
ui.receive("hud", (h) => {
  const d = h.data,
    g = h.gear;
  $("replay").hidden = !h.hidden;
  for (const id of [
    "guns",
    "score",
    "vitals",
    "aim",
    "hit",
    "message",
    "prompt",
    "scope",
  ]) {
    if (id !== "hit" || h.hidden) $(id).hidden = h.hidden;
  }
  if (h.hidden) return;
  score(h);
  text("hp", h.hp + " / " + h.maxHp);
  meter("health", h.hp, h.maxHp);
  $("health").style.accentColor = h.hp < h.maxHp * 0.3 ? "#ff5269" : "";
  $("aim").hidden = !h.aiming || h.hp <= 0;
  text("message", h.message);
  text("prompt", h.prompt ? "[F]   " + h.prompt : "");
  $("scope").hidden = !h.scope;
  const a = h.ammo;
  text(
    "ammo",
    !a
      ? ""
      : h.reloading
        ? "RELOADING"
        : a.rounds + " / " + a.capacity + "   [R]",
  );
  $("ammo").style.color = a && a.rounds <= a.capacity * 0.25 ? "#ff5269" : "";
  $("rounds").hidden = !a;
  if (a) meter("rounds", a.rounds, a.capacity);
  text("optic", h.rail ? "[H] " + (h.optic ? "Stow" : "Fit") + " scope" : "");
  for (const [slot, id, key] of [
    ["main", "primary", "1"],
    ["sidearm", "sidearm", "2"],
  ]) {
    text(
      id,
      d.weapon
        ? key === "1"
          ? d.weapon
          : "[X] Leave match"
        : key + "   " + (items.get(g[slot])?.name ?? "Empty"),
    );
    $(id).classList.toggle("active", slot === h.slot);
  }
  text(
    "armor",
    d.weapon
      ? ""
      : Object.entries({
          helmet: "HEAD",
          armor: "VEST",
          shoulders: "ARMS",
          thighs: "THIGHS",
        })
          .filter(([slot]) => g[slot])
          .map(([, label]) => label)
          .join("   "),
  );
});
ui.send("screen.ready", {});
