// Hextra core/theme.js 덮어쓰기: 상단 버튼 하나로 밝은 <-> 어두운 전환.
(function () {
  const buttons = document.querySelectorAll(".jw-theme-toggle");
  const meta = document.querySelector('meta[name="theme-color"]');

  function apply(theme) {
    setTheme(theme);
    const dark = theme === "dark";
    buttons.forEach((b) => b.setAttribute("aria-pressed", dark ? "true" : "false"));
    if (meta) meta.content = dark ? "#1a1c1f" : "#fbfbfa";
  }

  apply(localStorage.getItem("color-theme") === "dark" ? "dark" : "light");

  buttons.forEach((b) =>
    b.addEventListener("click", () => {
      const next = document.documentElement.classList.contains("dark") ? "light" : "dark";
      try { localStorage.setItem("color-theme", next); } catch (e) {}
      apply(next);
    })
  );
})();
