ui.receive("sign.title", ({ title }) => {
  document
    .getElementById("board")
    .classList.toggle("duel", title === "GUNFIGHT");
  document.getElementById("name").textContent = title;
});
