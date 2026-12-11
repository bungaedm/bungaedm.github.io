// 공부 기록 사이드바 너비: 저장된 값을 그리기 전에 적용 (깜빡임 방지). 조절은 core/sidebar-resize.js
try {
  var jwSidebarW = parseInt(localStorage.getItem("jw-sidebar-w"), 10);
  if (jwSidebarW >= 200 && jwSidebarW <= 520) {
    document.documentElement.style.setProperty("--jw-sidebar-w", jwSidebarW + "px");
  }
} catch (e) {}
