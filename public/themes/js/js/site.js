(function () {
  var root = document.documentElement;
  var themeButtons = document.querySelectorAll(".js-theme");

  function themeLabel() {
    var dark = root.classList.contains("dark");
    themeButtons.forEach(function (themeBtn) {
      var text = themeBtn.getAttribute(dark ? "data-light" : "data-dark");
      themeBtn.setAttribute("aria-label", text);
      themeBtn.setAttribute("title", text);
    });
  }

  themeButtons.forEach(function (themeBtn) {
    themeBtn.addEventListener("click", function () {
      var next = root.classList.contains("dark") ? "light" : "dark";
      root.classList.toggle("dark", next === "dark");
      root.style.colorScheme = next;
      localStorage.setItem("theme", next);
      themeLabel();
    });
  });
  themeLabel();

  function closeLangMenus() {
    document.querySelectorAll(".lang-list").forEach(function (list) {
      list.setAttribute("hidden", "");
      var trigger = list.parentElement && list.parentElement.querySelector(".lang-trigger");
      if (trigger) trigger.setAttribute("aria-expanded", "false");
    });
  }

  document.querySelectorAll(".lang-menu").forEach(function (menu) {
    var trigger = menu.querySelector(".lang-trigger");
    var list = menu.querySelector(".lang-list");
    if (!trigger || !list) return;
    trigger.addEventListener("click", function (event) {
      event.stopPropagation();
      var willOpen = list.hasAttribute("hidden");
      closeLangMenus();
      if (willOpen) {
        setDrawer(false);
        list.removeAttribute("hidden");
        trigger.setAttribute("aria-expanded", "true");
      }
    });
  });
  function setDrawer(open) {
    var menuBtn = document.querySelector(".js-menu");
    var drawer = document.querySelector(".site-drawer");
    if (!menuBtn || !drawer) return;
    if (open) drawer.removeAttribute("hidden");
    else drawer.setAttribute("hidden", "");
    menuBtn.setAttribute("aria-expanded", open ? "true" : "false");
  }

  document.addEventListener("click", closeLangMenus);
  document.addEventListener("keydown", function (event) {
    if (event.key === "Escape") closeLangMenus();
  });

  var menuBtn = document.querySelector(".js-menu");
  var drawer = document.querySelector(".site-drawer");
  if (menuBtn && drawer) {
    menuBtn.addEventListener("click", function () {
      var willOpen = drawer.hasAttribute("hidden");
      if (willOpen) closeLangMenus();
      setDrawer(willOpen);
    });
    document.addEventListener("click", function (event) {
      if (drawer.hasAttribute("hidden")) return;
      if (menuBtn.contains(event.target) || drawer.contains(event.target)) return;
      setDrawer(false);
    });
    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape") setDrawer(false);
    });
    window.addEventListener("resize", function () {
      if (window.matchMedia("(min-width: 900px)").matches) setDrawer(false);
    });
  }

  document.querySelectorAll("[data-live-listing]").forEach(function (root) {
    var form = root.querySelector("form");
    var input = form && form.querySelector("input[name='q']");
    var list = root.querySelector("[data-listing]");
    var sentinel = root.querySelector("[data-listing-sentinel]");
    if (!form || !input || !list || !sentinel) return;

    var activeQuery = list.getAttribute("data-query") || "";
    var loading = false;
    var generation = 0;
    var timer;

    function pageCount() {
      var pages = parseInt(list.getAttribute("data-pages"), 10);
      return isNaN(pages) ? 1 : pages;
    }

    function commit() {
      var next = Array.from(input.value.trim()).length >= 3 ? input.value.trim() : "";
      if (next === activeQuery) return;
      activeQuery = next;
      var url = new URL(window.location.pathname, window.location.origin);
      if (next) url.searchParams.set("q", next);
      window.history.replaceState(null, "", url.pathname + url.search);
      load(1, true);
    }

    function load(page, replace) {
      var token = ++generation;
      loading = true;
      var url = new URL(form.getAttribute("action") || window.location.pathname, window.location.origin);
      url.searchParams.set("fragment", "1");
      url.searchParams.set("page", String(page));
      if (activeQuery) url.searchParams.set("q", activeQuery);
      fetch(url.toString(), { headers: { Accept: "text/html" } })
        .then(function (response) {
          if (!response.ok) throw new Error("listing");
          return response.text();
        })
        .then(function (html) {
          if (token !== generation) return;
          if (replace) list.innerHTML = html;
          else list.insertAdjacentHTML("beforeend", html);
          var meta = list.querySelector("[data-listing-meta]");
          if (meta) {
            list.setAttribute("data-page", meta.getAttribute("data-page") || String(page));
            list.setAttribute("data-pages", meta.getAttribute("data-pages") || "1");
            meta.remove();
          }
          list.setAttribute("data-query", activeQuery);
          loading = false;
          maybeMore();
        })
        .catch(function () {
          if (token === generation) loading = false;
        });
    }

    function maybeMore() {
      if (loading) return;
      var page = parseInt(list.getAttribute("data-page"), 10) || 1;
      if (page >= pageCount()) return;
      if (sentinel.getBoundingClientRect().top > window.innerHeight + 240) return;
      load(page + 1, false);
    }

    input.addEventListener("input", function () {
      clearTimeout(timer);
      timer = setTimeout(commit, 280);
    });
    form.addEventListener("submit", function (event) {
      event.preventDefault();
      clearTimeout(timer);
      commit();
    });

    if ("IntersectionObserver" in window) {
      new IntersectionObserver(function (entries) {
        if (entries.some(function (entry) { return entry.isIntersecting; })) maybeMore();
      }, { rootMargin: "240px 0px" }).observe(sentinel);
    }
  });

  var path = window.location.pathname.replace(/\/$/, "");
  document.querySelectorAll("[data-nav]").forEach(function (link) {
    var href = (link.getAttribute("href") || "").replace(/\/$/, "");
    var exact = link.hasAttribute("data-exact");
    var active = exact ? path === href : href !== "" && (path === href || path.indexOf(href + "/") === 0);
    if (active) link.classList.add("is-active");
  });
})();
