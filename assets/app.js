(function () {
  "use strict";

  // 1. /resorts/ & /en/resorts/ Filter with Explicit Apply + Reset + URL Query Sync
  var browser = document.querySelector("[data-directory-browser]");
  if (browser) {
    var form = document.getElementById("filter-form");
    var searchInp = document.getElementById("filter-search");
    var levelSel = document.getElementById("filter-level");
    var regionSel = document.getElementById("filter-region");
    var prefSel = document.getElementById("filter-pref");
    var resetBtn = document.getElementById("filter-reset");
    var emptyResetBtn = document.getElementById("empty-reset-btn");
    var emptyBox = document.getElementById("filter-empty");
    var countEl = document.getElementById("filter-count");
    var allRegionVal = browser.getAttribute("data-all-region") || "全部地域";
    var allPrefVal = browser.getAttribute("data-all-pref") || "全部都道府縣";
    var countTpl = browser.getAttribute("data-count-tpl") || "顯示 {shown} / {total} 個日本雪場";
    var cards = Array.prototype.slice.call(browser.querySelectorAll("article.resort-card"));
    var quickPills = Array.prototype.slice.call(browser.querySelectorAll(".quick-pill"));
    var total = cards.length;

    function rebuildPrefs(selectedRegion) {
      var prefSet = {};
      cards.forEach(function (card) {
        if (selectedRegion === allRegionVal || card.dataset.region === selectedRegion) {
          prefSet[card.dataset.pref] = true;
        }
      });
      var prefs = Object.keys(prefSet).sort();
      prefSel.innerHTML = "";
      var allOpt = document.createElement("option");
      allOpt.value = allPrefVal;
      allOpt.textContent = allPrefVal;
      prefSel.appendChild(allOpt);
      prefs.forEach(function (p) {
        var opt = document.createElement("option");
        opt.value = p;
        opt.textContent = p;
        prefSel.appendChild(opt);
      });
      prefSel.value = allPrefVal;
    }

    function applyFilter(scrollToResults) {
      var q = (searchInp ? searchInp.value : "").trim().toLowerCase();
      var lvl = levelSel ? levelSel.value : "all";
      var r = regionSel.value;
      var p = prefSel.value;
      var shown = 0;
      cards.forEach(function (card) {
        var okRegion = (r === allRegionVal || card.dataset.region === r);
        var okPref = (p === allPrefVal || card.dataset.pref === p);
        var okQuery = (!q || (card.dataset.search || "").indexOf(q) !== -1);
        var okLvl = true;
        if (lvl === "beginner") okLvl = card.dataset.beg === "1";
        else if (lvl === "intermediate") okLvl = card.dataset.int === "1";
        else if (lvl === "advanced") okLvl = card.dataset.adv === "1";
        else if (lvl === "status") okLvl = card.dataset.status === "1";
        else if (lvl === "cam") okLvl = card.dataset.cam === "1";
        var ok = okRegion && okPref && okQuery && okLvl;
        card.hidden = !ok;
        if (ok) shown++;
      });
      if (countEl) countEl.textContent = countTpl.replace("{shown}", String(shown)).replace("{total}", String(total));
      if (emptyBox) emptyBox.hidden = (shown > 0);
      if (scrollToResults && countEl) {
        countEl.scrollIntoView({ behavior: "smooth", block: "start" });
      }
    }

    function resetAll() {
      if (searchInp) searchInp.value = "";
      if (levelSel) levelSel.value = "all";
      if (regionSel) { regionSel.value = allRegionVal; rebuildPrefs(allRegionVal); }
      quickPills.forEach(function (x, i) { x.classList.toggle("is-active", i === 0); });
      if (window.history && window.history.replaceState) {
        window.history.replaceState(null, "", window.location.pathname);
      }
      applyFilter(false);
    }

    if (form) {
      form.addEventListener("submit", function (ev) {
        ev.preventDefault();
        applyFilter(true);
      });
    }
    if (resetBtn) resetBtn.addEventListener("click", resetAll);
    if (emptyResetBtn) emptyResetBtn.addEventListener("click", resetAll);

    quickPills.forEach(function (pill) {
      pill.addEventListener("click", function () {
        quickPills.forEach(function (x) { x.classList.remove("is-active"); });
        pill.classList.add("is-active");
        if (searchInp) searchInp.value = "";
        var ql = pill.getAttribute("data-quick-level") || "all";
        var qr = pill.getAttribute("data-quick-region") || allRegionVal;
        if (levelSel) levelSel.value = ql;
        if (regionSel) { regionSel.value = qr; rebuildPrefs(qr); }
        applyFilter(false);
      });
    });

    // Read URL params from Homepage 3-field Hero Finder (?region=...&level=...&q=...)
    var params = new URLSearchParams(window.location.search);
    var initQ = params.get("q");
    var initLvl = params.get("level");
    var initReg = params.get("region");
    if (initQ && searchInp) searchInp.value = initQ;
    if (initLvl && levelSel) {
      var hasOpt = Array.prototype.some.call(levelSel.options, function (o) { return o.value === initLvl; });
      if (hasOpt) levelSel.value = initLvl;
    }
    if (initReg && regionSel) {
      var hasReg = Array.prototype.some.call(regionSel.options, function (o) { return o.value === initReg; });
      if (hasReg) { regionSel.value = initReg; rebuildPrefs(initReg); }
    }

    if (searchInp) searchInp.addEventListener("input", function () { applyFilter(false); });
    if (levelSel) levelSel.addEventListener("change", function () { applyFilter(false); });
    regionSel.addEventListener("change", function () { rebuildPrefs(regionSel.value); applyFilter(false); });
    prefSel.addEventListener("change", function () { applyFilter(false); });
    applyFilter(false);
  }

  // 2. /levels/* region switcher
  var levelRoot = document.querySelector("[data-level-index]");
  if (levelRoot) {
    var pills = Array.prototype.slice.call(levelRoot.querySelectorAll(".region-pill"));
    var panels = Array.prototype.slice.call(levelRoot.querySelectorAll(".region-panel"));
    function activateRegion(regionName) {
      var matched = panels.some(function (p) { return p.dataset.region === regionName; });
      var target = matched ? regionName : (panels[0] ? panels[0].dataset.region : "");
      pills.forEach(function (pill) {
        var active = pill.dataset.region === target;
        pill.classList.toggle("region-pill--selected", active);
        pill.classList.toggle("region-pill--idle", !active);
        if (active) pill.setAttribute("aria-current", "page");
        else pill.removeAttribute("aria-current");
      });
      panels.forEach(function (panel) { panel.hidden = panel.dataset.region !== target; });
    }
    pills.forEach(function (pill) { pill.addEventListener("click", function () { activateRegion(pill.dataset.region); }); });
    var rawHash = decodeURIComponent((window.location.hash || "").replace(/^#region-/, ""));
    if (rawHash) activateRegion(rawHash);
  }

  // 3. Open-Meteo Batched Live Snow Telemetry
  var snowWidgets = Array.prototype.slice.call(document.querySelectorAll("[data-snow-lat][data-snow-lon]"));
  var snowNaText = /^en/i.test(document.documentElement.lang || "") ? "N/A" : "暫無數據";
  function applySnowData(el, data) {
    var cur = (data && data.current) || {};
    var daily = (data && data.daily) || {};
    var temp = typeof cur.temperature_2m === "number" ? cur.temperature_2m : null;
    var depthCm = typeof cur.snow_depth === "number" ? Math.round(cur.snow_depth * 100) : null;
    var todayCm = (daily.snowfall_sum && typeof daily.snowfall_sum[0] === "number") ? daily.snowfall_sum[0] : null;
    var hasWeek = daily.snowfall_sum && daily.snowfall_sum.some(function (v) { return typeof v === "number"; });
    var weekCm = hasWeek
      ? daily.snowfall_sum.reduce(function (a, b) { return a + (typeof b === "number" ? b : 0); }, 0) : null;
    var tEl = el.querySelector("[data-snow-temp]");
    var dEl = el.querySelector("[data-snow-depth]");
    var fEl = el.querySelector("[data-snow-fall]");
    var wEl = el.querySelector("[data-snow-week]");
    if (tEl) tEl.textContent = temp !== null ? temp.toFixed(1) + "°C" : snowNaText;
    if (dEl) dEl.textContent = depthCm !== null ? depthCm + " cm" : snowNaText;
    if (fEl) fEl.textContent = todayCm !== null ? todayCm.toFixed(1) + " cm" : snowNaText;
    if (wEl) wEl.textContent = weekCm !== null ? weekCm.toFixed(1) + " cm" : snowNaText;
    var card = el.closest("[data-snow-card]");
    if (card) {
      card.dataset.depthVal = String(depthCm !== null ? depthCm : -1);
      card.dataset.weekVal = String(weekCm !== null ? weekCm : -1);
    }
  }
  if (snowWidgets.length > 0) {
    var batchSize = 30;
    for (var i = 0; i < snowWidgets.length; i += batchSize) {
      (function (chunk) {
        var lats = chunk.map(function (el) { return el.dataset.snowLat; }).join(",");
        var lons = chunk.map(function (el) { return el.dataset.snowLon; }).join(",");
        var url = "https://api.open-meteo.com/v1/forecast?latitude=" + lats +
          "&longitude=" + lons +
          "&current=temperature_2m,snowfall,snow_depth&daily=snowfall_sum&timezone=Asia%2FTokyo&forecast_days=7";
        fetch(url).then(function (r) {
          if (!r.ok) throw new Error("HTTP " + r.status);
          return r.json();
        }).then(function (json) {
          var arr = Array.isArray(json) ? json : [json];
          chunk.forEach(function (el, idx) { applySnowData(el, arr[idx] || {}); });
        }).catch(function () {
          chunk.forEach(function (el) { applySnowData(el, {}); });
        });
      })(snowWidgets.slice(i, i + batchSize));
    }
  }

  // 4. /snow/ Hub Filter + Sort
  var snowHub = document.querySelector("[data-snow-hub]");
  if (snowHub) {
    var sSearch = document.getElementById("snow-search");
    var sLevel = document.getElementById("snow-level");
    var sRegion = document.getElementById("snow-region");
    var sSort = document.getElementById("snow-sort");
    var sGrid = document.getElementById("snow-grid");
    var sCount = document.getElementById("snow-count");
    var allReg = snowHub.getAttribute("data-all-region") || "全部地域";
    var snowCountTpl = snowHub.getAttribute("data-count-tpl") || "";
    function updateSnowHub() {
      var cards = Array.prototype.slice.call(sGrid.querySelectorAll("[data-snow-card]"));
      var q = (sSearch ? sSearch.value : "").trim().toLowerCase();
      var lvl = sLevel ? sLevel.value : "all";
      var r = sRegion ? sRegion.value : allReg;
      var sortMode = sSort ? sSort.value : "default";
      if (sortMode === "depth") cards.sort(function (a, b) { return parseFloat(b.dataset.depthVal || "-1") - parseFloat(a.dataset.depthVal || "-1"); });
      else if (sortMode === "week") cards.sort(function (a, b) { return parseFloat(b.dataset.weekVal || "-1") - parseFloat(a.dataset.weekVal || "-1"); });
      else cards.sort(function (a, b) { return parseInt(a.dataset.origIdx || "0", 10) - parseInt(b.dataset.origIdx || "0", 10); });
      var shown = 0;
      cards.forEach(function (c) {
        var okLvl = true;
        if (lvl === "beginner") okLvl = c.dataset.beg === "1";
        else if (lvl === "intermediate") okLvl = c.dataset.int === "1";
        else if (lvl === "cam") okLvl = c.dataset.cam === "1";
        var ok = okLvl && (r === allReg || c.dataset.region === r) && (!q || (c.dataset.search || "").indexOf(q) !== -1);
        c.hidden = !ok;
        if (ok) shown++;
        sGrid.appendChild(c);
      });
      if (sCount && snowCountTpl) {
        sCount.textContent = snowCountTpl.replace("{shown}", String(shown)).replace("{total}", String(cards.length));
      }
    }
    if (sSearch) sSearch.addEventListener("input", updateSnowHub);
    if (sLevel) sLevel.addEventListener("change", updateSnowHub);
    if (sRegion) sRegion.addEventListener("change", updateSnowHub);
    if (sSort) sSort.addEventListener("change", updateSnowHub);
    updateSnowHub();
  }

  // 5. Skier Snow Report Board (localStorage-backed; modular store ready for Supabase/Firebase later)
  var STORAGE_KEY = "yukimichi_snow_reports_v1";
  var SnowReportStore = {
    load: function () {
      try { var raw = localStorage.getItem(STORAGE_KEY); return raw ? JSON.parse(raw) : []; } catch (e) { return []; }
    },
    save: function (list) {
      try { localStorage.setItem(STORAGE_KEY, JSON.stringify(list)); } catch (e) {}
    }
  };

  var reportBoards = Array.prototype.slice.call(document.querySelectorAll("[data-report-board]"));
  if (reportBoards.length > 0) {
    var isEn = document.documentElement.lang === "en";
    var condLabels = isEn
      ? { powder: "Powder Snow", groomed: "Good Groomed", icy: "Firm / Icy", low: "Low Snow", none: "No Snow Yet" }
      : { powder: "粉雪充沛", groomed: "壓雪良好", icy: "偏硬結冰", low: "積雪偏薄", none: "尚未積雪" };

    reportBoards.forEach(function (board) {
      var filterSlug = board.getAttribute("data-resort-slug") || "";
      var fixedName = board.getAttribute("data-resort-name") || "";
      var form = board.querySelector(".report-form");
      var listEl = board.querySelector(".report-list");

      function renderList() {
        var all = SnowReportStore.load();
        var shown = filterSlug ? all.filter(function (x) { return x.slug === filterSlug; }) : all;
        listEl.innerHTML = "";
        if (shown.length === 0) {
          var empty = document.createElement("p");
          empty.className = "text-sm muted";
          empty.textContent = isEn
            ? "No skier snow reports posted yet. Be the first to share what snow conditions look like!"
            : "暫時未有雪友回報。歡迎成為第一位分享現場雪況的雪友！";
          listEl.appendChild(empty);
          return;
        }
        shown.forEach(function (item) {
          var art = document.createElement("article");
          art.className = "report-item";
          var top = document.createElement("div");
          top.className = "flex-between";
          var title = document.createElement("b");
          title.textContent = item.resort + (item.depth ? " · " + item.depth + " cm" : "");
          var badge = document.createElement("span");
          badge.className = "report-cond report-cond--" + (item.cond || "groomed");
          badge.textContent = condLabels[item.cond] || item.cond;
          top.appendChild(title);
          top.appendChild(badge);
          var body = document.createElement("p");
          body.className = "mt-2 text-sm";
          body.style.margin = "8px 0 4px";
          body.textContent = item.note;
          var meta = document.createElement("p");
          meta.className = "text-xs muted";
          meta.style.margin = "0";
          meta.textContent = (item.author || (isEn ? "Anonymous Skier" : "雪友")) + " · " + item.date;
          art.appendChild(top);
          art.appendChild(body);
          art.appendChild(meta);
          listEl.appendChild(art);
        });
      }

      if (form) {
        form.addEventListener("submit", function (ev) {
          ev.preventDefault();
          var resortInp = form.querySelector("[name='resort']");
          var condSel = form.querySelector("[name='cond']");
          var depthInp = form.querySelector("[name='depth']");
          var authorInp = form.querySelector("[name='author']");
          var noteInp = form.querySelector("[name='note']");
          var noteVal = (noteInp ? noteInp.value : "").trim();
          if (!noteVal) return;
          var entry = {
            id: Date.now(),
            slug: filterSlug || (resortInp ? resortInp.value.toLowerCase() : "general"),
            resort: fixedName || (resortInp ? resortInp.value.trim() : ""),
            cond: condSel ? condSel.value : "groomed",
            depth: depthInp && depthInp.value ? depthInp.value.trim() : "",
            author: authorInp && authorInp.value ? authorInp.value.trim() : "",
            note: noteVal,
            date: new Date().toISOString().slice(0, 10)
          };
          var all = SnowReportStore.load();
          all.unshift(entry);
          SnowReportStore.save(all.slice(0, 100));
          if (noteInp) noteInp.value = "";
          if (depthInp) depthInp.value = "";
          renderList();
        });
      }
      renderList();
    });
  }

  // 6. Floating Back-to-Top Button
  var topBtn = document.createElement("button");
  topBtn.type = "button";
  topBtn.className = "back-to-top";
  topBtn.setAttribute("aria-label", document.documentElement.lang === "en" ? "Back to top" : "回到頂部");
  topBtn.textContent = "↑";
  topBtn.addEventListener("click", function () { window.scrollTo({ top: 0, behavior: "smooth" }); });
  document.body.appendChild(topBtn);
  window.addEventListener("scroll", function () { topBtn.classList.toggle("is-visible", window.scrollY > 360); }, { passive: true });

  // 7. GTM / GA4 Custom Event Tracking (safe no-op if gtag/dataLayer is not loaded)
  function trackEvent(name, params) {
    var payload = params || {};
    if (typeof window.gtag === "function") {
      window.gtag("event", name, payload);
    } else if (Array.isArray(window.dataLayer)) {
      var obj = { event: name };
      for (var k in payload) { if (Object.prototype.hasOwnProperty.call(payload, k)) obj[k] = payload[k]; }
      window.dataLayer.push(obj);
    }
  }
  document.addEventListener("click", function (ev) {
    var link = ev.target && ev.target.closest ? ev.target.closest("a[href]") : null;
    if (!link) return;
    var href = link.getAttribute("href") || "";
    var txt = (link.textContent || "").trim().slice(0, 60);
    if (txt.indexOf("Live Cam") !== -1) {
      trackEvent("click_live_cam", { page_path: window.location.pathname, link_url: href, link_text: txt });
    } else if (link.target === "_blank" && /^https?:\/\//i.test(href)) {
      trackEvent("click_official_link", { page_path: window.location.pathname, link_url: href, link_text: txt });
    }
  });
  var levelFilterEl = document.getElementById("filter-level") || document.getElementById("snow-level");
  if (levelFilterEl) {
    levelFilterEl.addEventListener("change", function () {
      trackEvent("filter_resorts", { page_path: window.location.pathname, filter_type: "level", filter_value: levelFilterEl.value });
    });
  }
  var regionFilterEl = document.getElementById("filter-region") || document.getElementById("snow-region");
  if (regionFilterEl) {
    regionFilterEl.addEventListener("change", function () {
      trackEvent("filter_resorts", { page_path: window.location.pathname, filter_type: "region", filter_value: regionFilterEl.value });
    });
  }
})();
