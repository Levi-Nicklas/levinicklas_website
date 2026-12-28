// Opening a page starts at its top, and closes the menu on small screens.
(function () {
  function opened() {
    window.scrollTo(0, 0);
    var menu = document.querySelector(".navbar-collapse.show");
    if (menu) bootstrap.Collapse.getOrCreateInstance(menu).hide();
  }
  window.addEventListener("hashchange", opened);
  document.addEventListener("shown.bs.tab", opened);
})();
