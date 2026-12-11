// 공부 기록 사이드바 너비 조절: 오른쪽 경계를 끌거나(마우스·터치), 포커스 후 ←/→ 키. 두 번 누르면 기본 너비.
(function () {
  const aside = document.querySelector(".hextra-sidebar-container");
  if (!aside || !aside.querySelector(".hextra-sidebar-item, a")) return;

  const MIN = 200, MAX = 520, DEFAULT = 256, STEP = 16;
  const root = document.documentElement;
  const desktop = window.matchMedia("(min-width: 768px)");

  const handle = document.createElement("div");
  handle.className = "jw-sidebar-resizer";
  handle.tabIndex = 0;
  handle.setAttribute("role", "separator");
  handle.setAttribute("aria-orientation", "vertical");
  handle.setAttribute("aria-label", "사이드바 너비 조절");
  handle.setAttribute("aria-valuemin", MIN);
  handle.setAttribute("aria-valuemax", MAX);
  handle.title = "끌어서 너비 조절 · 두 번 누르면 원래대로";
  aside.appendChild(handle);

  const current = () => Math.round(aside.getBoundingClientRect().width);
  function set(w, save) {
    w = Math.min(MAX, Math.max(MIN, Math.round(w)));
    root.style.setProperty("--jw-sidebar-w", w + "px");
    handle.setAttribute("aria-valuenow", w);
    if (save) { try { localStorage.setItem("jw-sidebar-w", w); } catch (e) {} }
  }
  function reset() {
    root.style.removeProperty("--jw-sidebar-w");
    handle.setAttribute("aria-valuenow", DEFAULT);
    try { localStorage.removeItem("jw-sidebar-w"); } catch (e) {}
  }
  handle.setAttribute("aria-valuenow", current() || DEFAULT);

  handle.addEventListener("pointerdown", (e) => {
    if (!desktop.matches) return;
    e.preventDefault();
    handle.setPointerCapture(e.pointerId);
    const left = aside.getBoundingClientRect().left;
    root.classList.add("jw-resizing");
    const move = (ev) => set(ev.clientX - left, false);
    const up = () => {
      handle.removeEventListener("pointermove", move);
      root.classList.remove("jw-resizing");
      set(current(), true);
    };
    handle.addEventListener("pointermove", move);
    handle.addEventListener("pointerup", up, { once: true });
    handle.addEventListener("pointercancel", up, { once: true });
  });
  handle.addEventListener("dblclick", reset);
  handle.addEventListener("keydown", (e) => {
    if (e.key === "ArrowLeft") set(current() - STEP, true);
    else if (e.key === "ArrowRight") set(current() + STEP, true);
    else if (e.key === "Home") set(MIN, true);
    else if (e.key === "End") set(MAX, true);
    else if (e.key === "Enter") reset();
    else return;
    e.preventDefault();
  });
})();
