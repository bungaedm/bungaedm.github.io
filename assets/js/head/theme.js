// Hextra head/theme.js 덮어쓰기: 시스템 설정 따라가기 없이 밝은/어두운 두 가지만.
// 저장값이 없거나 예전 "system" 이면 밝은 테마. (깜빡임 방지를 위해 head 에서 실행)
function setTheme(theme) {
  if (theme !== "dark") theme = "light";
  var root = document.documentElement;
  root.classList.remove("light", "dark");
  root.classList.add(theme);
  root.style.colorScheme = theme;
}

setTheme(localStorage.getItem("color-theme"));
