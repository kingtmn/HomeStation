(function () {
  const BR = (typeof window.HS !== "undefined") ? window.HS : null;
  const DEMO = !BR;
  const STORE_KEY = "homestation.demo.config.v1";

  const ICO = {
    settings: `<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.7"><circle cx="12" cy="12" r="3.1"/><path d="M19.4 13.5a7.6 7.6 0 0 0 0-3l1.7-1.3-1.9-3.3-2 .8a7.6 7.6 0 0 0-2.6-1.5L14.3 3h-3.8l-.3 2.2a7.6 7.6 0 0 0-2.6 1.5l-2-.8L3.7 9.2l1.7 1.3a7.6 7.6 0 0 0 0 3l-1.7 1.3 1.9 3.3 2-.8a7.6 7.6 0 0 0 2.6 1.5l.3 2.2h3.8l.3-2.2a7.6 7.6 0 0 0 2.6-1.5l2 .8 1.9-3.3z"/></svg>`,
    grid: `<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.7"><rect x="3.5" y="3.5" width="7" height="7" rx="2.2"/><rect x="13.5" y="3.5" width="7" height="7" rx="2.2"/><rect x="3.5" y="13.5" width="7" height="7" rx="2.2"/><rect x="13.5" y="13.5" width="7" height="7" rx="2.2"/></svg>`,
    plus: `<svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.8"><path d="M12 5v14M5 12h14"/></svg>`,
    music: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><circle cx="7" cy="18" r="2.6"/><circle cx="18" cy="15.5" r="2.6"/><path d="M9.6 18V7.4l11-2.2v10.3"/></svg>`,
    home: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M3.5 10.8 12 3.6l8.5 7.2"/><path d="M6 10v10h12V10"/></svg>`,
    apps: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3.5" y="3.5" width="7" height="7" rx="2.2"/><rect x="13.5" y="3.5" width="7" height="7" rx="2.2"/><rect x="3.5" y="13.5" width="7" height="7" rx="2.2"/><rect x="13.5" y="13.5" width="7" height="7" rx="2.2"/></svg>`,
    standby: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="3" y="4.5" width="18" height="12" rx="2.6"/><path d="M8 20h8"/></svg>`,
    edit: `<svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M4 20h4l10-10-4-4L4 16v4z"/><path d="M13 7l4 4"/></svg>`
  };
  const WICON = {
    sun: `<svg viewBox="0 0 64 64" fill="none"><circle cx="32" cy="32" r="12" fill="#ffd66b"/><g stroke="#ffd66b" stroke-width="3.4" stroke-linecap="round"><path d="M32 8v5M32 51v5M8 32h5M51 32h5M15 15l3.6 3.6M45.4 45.4 49 49M49 15l-3.6 3.6M18.6 45.4 15 49"/></g></svg>`,
    cloud: `<svg viewBox="0 0 64 64" fill="none"><circle cx="24" cy="22" r="10" fill="#ffd66b" opacity=".95"/><path d="M20 44h24a9 9 0 0 0 1-17.9A13 13 0 0 0 20 30a7 7 0 0 0 0 14Z" fill="#e8eefc"/></svg>`,
    rain: `<svg viewBox="0 0 64 64" fill="none"><path d="M20 38h24a9 9 0 0 0 1-17.9A13 13 0 0 0 20 24a7 7 0 0 0 0 14Z" fill="#dbe4f7"/><g stroke="#7fb3ff" stroke-width="3.2" stroke-linecap="round"><path d="M24 45l-2 6M33 45l-2 6M42 45l-2 6"/></g></svg>`,
    snow: `<svg viewBox="0 0 64 64" fill="none"><path d="M20 38h24a9 9 0 0 0 1-17.9A13 13 0 0 0 20 24a7 7 0 0 0 0 14Z" fill="#e8eefc"/><g fill="#bfe3ff"><circle cx="24" cy="48" r="2.4"/><circle cx="34" cy="52" r="2.4"/><circle cx="44" cy="47" r="2.4"/></g></svg>`
  };

  const stage = document.getElementById("stage");
  function fit() {
    const narrow = innerWidth < 900;
    const s = narrow ? (innerWidth / 1920) : Math.min(innerWidth / 1920, innerHeight / 1080);
    stage.style.transform = `scale(${s})`;
    stage.style.transformOrigin = narrow ? "top center" : "center center";
    document.documentElement.style.overflow = narrow ? "auto" : "hidden";
    document.body.style.overflow = narrow ? "auto" : "hidden";
    document.body.style.alignItems = narrow ? "flex-start" : "center";
    document.body.style.height = narrow ? `${Math.ceil(1080 * s)}px` : "100%";
  }
  addEventListener("resize", fit); fit();

  function detectLang(pref) {
    try {
      const q = new URLSearchParams(location.search).get("lang");
      if (q === "en" || q === "zh-CN") return q;
    } catch (e) {}
    if (pref === "en" || pref === "zh-CN") return pref;
    const nav = (navigator.language || "en").toLowerCase();
    if (nav.startsWith("zh")) return "zh-CN";
    return "en";
  }

  const defaults = () => ({
    lang: "auto",
    hour: "auto",
    temp: "C",
    city: "",
    lat: null,
    lon: null,
    playerPkg: "",
    tiles: [
      { kind: "settings" },
      { kind: "empty" },
      { kind: "drawer" }
    ],
    apps: [{}, {}, {}],
    weatherCache: null
  });

  let cfg = defaults();
  let lang = "en";
  const t = (k) => (window.HS_I18N[lang] && window.HS_I18N[lang][k]) || window.HS_I18N.en[k] || k;

  function loadConfig() {
    let raw = "{}";
    try {
      if (BR && BR.getConfig) raw = BR.getConfig() || "{}";
      else raw = localStorage.getItem(STORE_KEY) || "{}";
    } catch (e) { raw = "{}"; }
    try {
      const parsed = JSON.parse(raw);
      cfg = Object.assign(defaults(), parsed || {});
      if (!Array.isArray(cfg.tiles) || cfg.tiles.length !== 3) cfg.tiles = defaults().tiles;
      if (!Array.isArray(cfg.apps) || cfg.apps.length !== 3) cfg.apps = defaults().apps;
    } catch (e) { cfg = defaults(); }
    lang = detectLang(cfg.lang);
    document.documentElement.lang = lang === "zh-CN" ? "zh-CN" : "en";
  }

  function saveConfig() {
    const payload = JSON.stringify(cfg);
    try {
      if (BR && BR.saveConfig) BR.saveConfig(payload);
      else localStorage.setItem(STORE_KEY, payload);
    } catch (e) {}
  }

  const toastEl = document.createElement("div");
  toastEl.className = "toast";
  stage.appendChild(toastEl);
  let toastTimer = null;
  function toast(msg) {
    toastEl.textContent = msg;
    toastEl.style.opacity = "1";
    toastEl.style.transform = "translateX(-50%) translateY(0)";
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => {
      toastEl.style.opacity = "0";
      toastEl.style.transform = "translateX(-50%) translateY(18px)";
    }, 1800);
  }

  function pad(n) { return String(n).padStart(2, "0"); }
  function hour12Preferred() {
    if (cfg.hour === "12") return true;
    if (cfg.hour === "24") return false;
    try {
      return new Intl.DateTimeFormat(lang === "zh-CN" ? "zh-CN" : "en", { hour: "numeric" })
        .resolvedOptions().hour12 === true;
    } catch (e) { return false; }
  }
  function formatTime(d) {
    if (!hour12Preferred()) return pad(d.getHours()) + ":" + pad(d.getMinutes());
    let h = d.getHours();
    const am = h < 12;
    h = h % 12; if (h === 0) h = 12;
    return h + ":" + pad(d.getMinutes()) + (am ? " AM" : " PM");
  }
  function lunarText(d) {
    if (lang !== "zh-CN") return "";
    try {
      const f = new Intl.DateTimeFormat("zh-CN-u-ca-chinese", { month: "long", day: "numeric" });
      return "农历" + f.format(d).replace(/\s/g, "");
    } catch (e) { return ""; }
  }

  function tick() {
    const d = new Date();
    const hm = formatTime(d);
    document.getElementById("bigTime").textContent = hm;
    document.getElementById("topTime").textContent = hm;
    document.getElementById("dateText").textContent = d.toLocaleDateString(lang === "zh-CN" ? "zh-CN" : "en", {
      weekday: "long", month: "long", day: "numeric"
    });
    const lunar = document.getElementById("lunarText");
    const l = lunarText(d);
    lunar.hidden = !l;
    lunar.textContent = l;
    const h = d.getHours() + d.getMinutes() / 60;
    let s1, s2, s3;
    if (h < 6 || h >= 20) { s1 = "#070b16"; s2 = "#0d1428"; s3 = "#1b1730"; }
    else if (h < 9) { s1 = "#101a34"; s2 = "#2a2440"; s3 = "#4a3048"; }
    else if (h < 17) { s1 = "#0f1a33"; s2 = "#1b2547"; s3 = "#2b2a4d"; }
    else { s1 = "#0d1226"; s2 = "#26203a"; s3 = "#4a2b39"; }
    document.documentElement.style.setProperty("--sky-1", s1);
    document.documentElement.style.setProperty("--sky-2", s2);
    document.documentElement.style.setProperty("--sky-3", s3);
  }

  function weatherKind(code) {
    if (code === 0) return ["clear", "sun"];
    if (code <= 2) return ["partly", "cloud"];
    if (code === 3) return ["cloudy", "cloud"];
    if (code === 45 || code === 48) return ["fog", "cloud"];
    if (code >= 71 && code <= 77) return ["snow", "snow"];
    if (code >= 85 && code <= 86) return ["snow", "snow"];
    if (code >= 95) return ["storm", "rain"];
    if (code >= 51) return ["rain", "rain"];
    return ["cloudy", "cloud"];
  }
  function toTemp(c) {
    if (c == null || Number.isNaN(c)) return "--";
    const v = cfg.temp === "F" ? (c * 9 / 5 + 32) : c;
    return Math.round(v) + "°" + (cfg.temp === "F" ? "F" : "C");
  }
  function aqiInfo(v) {
    if (v <= 50) return [t("aqiGood"), "#5ce3ae"];
    if (v <= 100) return [t("aqiFair"), "#ffd66b"];
    if (v <= 150) return [t("aqiModerate"), "#ffab6b"];
    if (v <= 200) return [t("aqiPoor"), "#ff7b7b"];
    return [t("aqiBad"), "#c86bff"];
  }
  function renderWeatherEmpty(status) {
    document.getElementById("wTemp").textContent = "--";
    document.getElementById("wHum").textContent = "--";
    document.getElementById("wDesc").textContent = "—";
    document.getElementById("wAqi").textContent = "--";
    document.getElementById("wAqiTag").textContent = "—";
    document.getElementById("wIcon").innerHTML = WICON.cloud;
    document.getElementById("forecast").innerHTML = "";
    document.getElementById("weatherStatus").textContent = status;
  }
  function applyWeather(data, status) {
    document.getElementById("wTemp").textContent = toTemp(data.temp);
    document.getElementById("wHum").textContent = Math.round(data.hum) + "%";
    const w = weatherKind(data.code);
    document.getElementById("wDesc").textContent = t(w[0]);
    document.getElementById("wIcon").innerHTML = WICON[w[1]] || WICON.cloud;
    if (data.aqi != null) {
      document.getElementById("wAqi").textContent = data.aqi;
      const [label, color] = aqiInfo(data.aqi);
      const tag = document.getElementById("wAqiTag");
      tag.textContent = label;
      tag.style.color = color;
      tag.style.background = color + "22";
    }
    const names = [t("today"), t("tomorrow"), t("later")];
    document.getElementById("forecast").innerHTML = (data.days || []).slice(0, 3).map((day, i) => {
      const ww = weatherKind(day.code);
      return `<div class="item"><div class="d">${names[i]}</div><div class="i">${WICON[ww[1]]}</div>
        <div class="t">${toTemp(day.min)} / ${toTemp(day.max)}</div></div>`;
    }).join("");
    document.getElementById("weatherStatus").textContent = status + " · " + t("weatherSource");
  }

  async function loadWeather() {
    if (DEMO && !cfg.city) {
      applyWeather({
        temp: 18, hum: 54, code: 2, aqi: 36,
        days: [{ code: 1, min: 12, max: 20 }, { code: 3, min: 11, max: 19 }, { code: 61, min: 10, max: 16 }]
      }, t("weatherDemo"));
      return;
    }
    if (cfg.lat == null || cfg.lon == null) {
      renderWeatherEmpty(t("weatherUnset"));
      return;
    }
    try {
      const u = `https://api.open-meteo.com/v1/forecast?latitude=${encodeURIComponent(cfg.lat)}&longitude=${encodeURIComponent(cfg.lon)}`
        + `&current=temperature_2m,relative_humidity_2m,weather_code`
        + `&daily=weather_code,temperature_2m_max,temperature_2m_min&timezone=auto&forecast_days=4`;
      const r = await fetch(u, { cache: "no-store" });
      if (!r.ok) throw new Error("forecast");
      const j = await r.json();
      const data = {
        temp: j.current.temperature_2m,
        hum: j.current.relative_humidity_2m,
        code: j.current.weather_code,
        aqi: null,
        days: [1, 2, 3].map((i) => ({
          code: j.daily.weather_code[i],
          min: j.daily.temperature_2m_min[i],
          max: j.daily.temperature_2m_max[i]
        })),
        at: Date.now()
      };
      try {
        const r2 = await fetch(`https://air-quality-api.open-meteo.com/v1/air-quality?latitude=${encodeURIComponent(cfg.lat)}&longitude=${encodeURIComponent(cfg.lon)}&current=us_aqi`, { cache: "no-store" });
        if (r2.ok) {
          const j2 = await r2.json();
          data.aqi = Math.round(j2.current.us_aqi);
        }
      } catch (e) {}
      cfg.weatherCache = data;
      saveConfig();
      applyWeather(data, cfg.city || "");
    } catch (e) {
      if (cfg.weatherCache) {
        const when = new Date(cfg.weatherCache.at || Date.now()).toLocaleString();
        applyWeather(cfg.weatherCache, t("usingCache") + " · " + t("weatherCache") + " " + when);
      } else {
        renderWeatherEmpty(t("weatherFail"));
      }
    }
  }

  const ICON_CACHE = {};
  const PLACEHOLDER = "data:image/svg+xml;utf8," + encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" width="76" height="76"><rect width="76" height="76" rx="20" fill="#20263c"/></svg>');

  const DEMO_APPS = [
    { pkg: "demo.browser", name: "Browser" },
    { pkg: "demo.music", name: "Music" },
    { pkg: "demo.video", name: "Video" },
    { pkg: "demo.files", name: "Files" },
    { pkg: "demo.settings", name: "Device Settings" },
    { pkg: "demo.home", name: "Home Control" }
  ];

  function appIcon(pkg) {
    if (!pkg) return "";
    if (ICON_CACHE[pkg]) return ICON_CACHE[pkg];
    if (BR && BR.icon) {
      try {
        const ic = BR.icon(pkg);
        if (ic) { ICON_CACHE[pkg] = ic; return ic; }
      } catch (e) {}
    }
    return "";
  }

  function slotInstalled(slot) {
    if (!slot || !slot.pkg) return false;
    if (DEMO) return DEMO_APPS.some((a) => a.pkg === slot.pkg);
    try {
      const list = JSON.parse(BR.listApps() || "[]");
      return list.some((a) => a.pkg === slot.pkg);
    } catch (e) { return false; }
  }

  function renderTiles() {
    document.getElementById("tiles").innerHTML = cfg.tiles.map((slot, i) => {
      if (slot.kind === "settings") {
        return `<div class="tile pressable" data-kind="settings" data-idx="${i}">
          <div class="ico" style="background:linear-gradient(150deg,#8b9bff,#4d5ad2)">${ICO.settings}</div>
          <div class="t">${t("settings")}</div><div class="s">${t("settingsSub")}</div></div>`;
      }
      if (slot.kind === "drawer") {
        return `<div class="tile pressable" data-kind="drawer" data-idx="${i}">
          <div class="ico" style="background:linear-gradient(150deg,#5ad2ff,#2b6fe0)">${ICO.grid}</div>
          <div class="t">${t("allApps")}</div><div class="s">${t("allAppsSub")}</div></div>`;
      }
      const installed = slot.pkg && slotInstalled(slot);
      const icon = installed ? appIcon(slot.pkg) : "";
      const name = slot.name || (installed ? slot.pkg : t("emptySlot"));
      return `<div class="tile pressable ${installed ? "" : "empty"}" data-kind="app" data-idx="${i}">
        <div class="ico">${icon ? `<img src="${icon}" alt="">` : ICO.plus}</div>
        <div class="t">${escapeHtml(name)}</div>
        <div class="s">${installed ? escapeHtml(slot.pkg) : t("emptySlotSub")}</div></div>`;
    }).join("");
  }

  function renderApps() {
    document.getElementById("apps").innerHTML = cfg.apps.map((slot, i) => {
      const installed = slot.pkg && slotInstalled(slot);
      const icon = installed ? appIcon(slot.pkg) : "";
      const name = slot.name || (installed ? slot.pkg : t("emptySlot"));
      return `<div class="app pressable ${installed ? "" : "empty"}" data-idx="${i}">
        <div class="aico">${icon ? `<img src="${icon}" alt="">` : ICO.plus}</div>
        <div class="an">${escapeHtml(name)}</div></div>`;
    }).join("");
  }

  function renderDock() {
    const items = [
      { n: t("home"), i: "home", act: "home", active: true },
      { n: t("music"), i: "music", act: "music" },
      { n: t("apps"), i: "apps", act: "drawer" },
      { n: t("standby"), i: "standby", act: "standby" },
      { n: t("edit"), i: "edit", act: "edit" }
    ];
    document.getElementById("dock").innerHTML = items.map((d) =>
      `<div class="ditem pressable ${d.active ? "active" : ""}" data-act="${d.act}">${ICO[d.i]}<span>${d.n}</span></div>`
    ).join("");
  }

  function escapeHtml(s) {
    return String(s || "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
  }

  function openApp(pkg, name) {
    if (!pkg) { toast(t("notConfigured")); return; }
    if (DEMO) { toast(t("previewOpen") + (name || pkg)); return; }
    let r = "";
    try { r = String(BR.launch(pkg) || ""); } catch (e) { r = "ERR:" + e.message; }
    if (r.indexOf("ERR") === 0 || r.indexOf("no-launch-intent") >= 0) toast(t("cannotOpen") + (name || pkg));
  }

  const drawer = document.createElement("div");
  drawer.id = "hsDrawer";
  drawer.innerHTML = `<div class="inner"><div class="hd"><h2 id="drawerTitle"></h2><div class="closebtn" id="hsClose"></div></div>
    <div id="hsGrid"></div><div class="tip" id="drawerTip"></div></div>`;
  stage.appendChild(drawer);

  const modal = document.createElement("div");
  modal.id = "hsModal";
  modal.innerHTML = `<div class="inner"><div class="hd"><h2 id="modalTitle"></h2><div class="closebtn" id="modalClose"></div></div>
    <div id="modalBody"></div></div>`;
  stage.appendChild(modal);

  function loadAllApps() {
    if (DEMO) return DEMO_APPS.slice();
    let list = [];
    try { list = JSON.parse(BR.listApps() || "[]"); } catch (e) { list = []; }
    return (list || []).filter((a) => a && a.pkg).sort((a, b) => String(a.name || a.pkg).localeCompare(String(b.name || b.pkg)));
  }

  let pickHandler = null;
  function renderGrid(forPick) {
    const grid = document.getElementById("hsGrid");
    grid.innerHTML = "";
    const list = loadAllApps();
    if (!list.length) {
      grid.innerHTML = `<div style="font-size:20px;color:rgba(255,255,255,.5)">${t("noApps")}</div>`;
      return;
    }
    list.forEach((a) => {
      const d = document.createElement("div");
      d.className = "g";
      const img = document.createElement("img");
      img.src = appIcon(a.pkg) || PLACEHOLDER;
      const s = document.createElement("span");
      s.textContent = a.name || a.pkg;
      d.appendChild(img); d.appendChild(s);
      d.onclick = () => {
        const handler = pickHandler;
        closeDrawer();
        if (forPick && handler) handler(a);
        else openApp(a.pkg, a.name);
      };
      grid.appendChild(d);
    });
  }
  function openDrawer(forPick) {
    document.getElementById("drawerTitle").textContent = forPick ? t("pickApp") : t("allApps");
    document.getElementById("hsClose").textContent = t("close");
    document.getElementById("drawerTip").textContent = t("drawerTip");
    drawer.classList.add("on");
    renderGrid(!!forPick);
  }
  function closeDrawer() { drawer.classList.remove("on"); pickHandler = null; }
  document.getElementById("hsClose").onclick = closeDrawer;

  function openModal(title, html) {
    document.getElementById("modalTitle").textContent = title;
    document.getElementById("modalClose").textContent = t("close");
    document.getElementById("modalBody").innerHTML = html;
    modal.classList.add("on");
  }
  function closeModal() { modal.classList.remove("on"); }
  document.getElementById("modalClose").onclick = closeModal;

  function editTarget(group, idx) {
    const slot = group === "apps" ? cfg.apps[idx] : cfg.tiles[idx];
    openModal(t("editSlot"), `
      <div class="formrow"><label>${t("renamed")}</label><input id="editName" value="${escapeHtml(slot.name || "")}"></div>
      <div class="formactions">
        <button class="hsbtn" id="btnPick">${t("pickApp")}</button>
        <button class="hsbtn" id="btnLeft">${t("moveLeft")}</button>
        <button class="hsbtn" id="btnRight">${t("moveRight")}</button>
        <button class="hsbtn" id="btnRemove">${t("remove")}</button>
        <button class="hsbtn" id="btnSaveName">${t("save")}</button>
      </div>`);
    document.getElementById("btnPick").onclick = () => {
      closeModal();
      pickHandler = (a) => {
        slot.pkg = a.pkg;
        slot.name = a.name;
        slot.kind = "app";
        saveConfig(); refresh();
      };
      openDrawer(true);
    };
    document.getElementById("btnSaveName").onclick = () => {
      slot.name = document.getElementById("editName").value.trim();
      saveConfig(); closeModal(); refresh();
    };
    document.getElementById("btnRemove").onclick = () => {
      if (group === "apps") cfg.apps[idx] = {};
      else cfg.tiles[idx] = { kind: "empty" };
      saveConfig(); closeModal(); refresh();
    };
    document.getElementById("btnLeft").onclick = () => moveSlot(group, idx, -1);
    document.getElementById("btnRight").onclick = () => moveSlot(group, idx, 1);
  }
  function moveSlot(group, idx, dir) {
    const arr = group === "apps" ? cfg.apps : cfg.tiles;
    const j = idx + dir;
    if (j < 0 || j >= arr.length) return;
    const tmp = arr[idx]; arr[idx] = arr[j]; arr[j] = tmp;
    saveConfig(); closeModal(); refresh();
  }

  function openSettings() {
    openModal(t("settings"), `
      <div class="formrow"><label>${t("setCity")}</label><input id="cityInput" placeholder="${t("cityPlaceholder")}" value="${escapeHtml(cfg.city || "")}"></div>
      <div class="formrow"><label>${t("language")}</label>
        <select id="langSel"><option value="auto">${t("langAuto")}</option><option value="en">English</option><option value="zh-CN">简体中文</option></select></div>
      <div class="formrow"><label>${t("hourFormat")}</label>
        <select id="hourSel"><option value="auto">${t("hourAuto")}</option><option value="12">${t("hour12")}</option><option value="24">${t("hour24")}</option></select></div>
      <div class="formrow"><label>${t("tempUnit")}</label>
        <select id="tempSel"><option value="C">°C</option><option value="F">°F</option></select></div>
      <div class="formrow"><label>${t("player")}</label><input id="playerInput" placeholder="${t("playerNone")}" value="${escapeHtml(cfg.playerPkg || "")}"></div>
      <div class="tip">${t("rootNote")}<br>${t("weatherSource")}</div>
      <div class="formactions">
        <button class="hsbtn" id="btnSaveSettings">${t("save")}</button>
        <button class="hsbtn" id="btnRestore">${t("restore")}</button>
        <button class="hsbtn" id="btnMediaPerm">${t("mediaPermission")}</button>
      </div>`);
    document.getElementById("langSel").value = cfg.lang || "auto";
    document.getElementById("hourSel").value = cfg.hour || "auto";
    document.getElementById("tempSel").value = cfg.temp || "C";
    document.getElementById("btnRestore").onclick = () => {
      cfg = defaults(); saveConfig(); closeModal(); refresh(); loadWeather();
    };
    document.getElementById("btnMediaPerm").onclick = () => {
      if (BR && BR.requestMediaAccess) BR.requestMediaAccess();
      else toast(t("demo"));
    };
    document.getElementById("btnSaveSettings").onclick = async () => {
      cfg.lang = document.getElementById("langSel").value;
      cfg.hour = document.getElementById("hourSel").value;
      cfg.temp = document.getElementById("tempSel").value;
      cfg.playerPkg = document.getElementById("playerInput").value.trim();
      const city = document.getElementById("cityInput").value.trim();
      cfg.city = city;
      if (!city) {
        cfg.lat = null; cfg.lon = null; cfg.weatherCache = null;
      } else if (!(DEMO && city.toLowerCase() === "demo")) {
        try {
          toast(t("searching"));
          const r = await fetch("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(city));
          const j = await r.json();
          if (!j.results || !j.results[0]) { toast(t("cityNotFound")); return; }
          cfg.lat = j.results[0].latitude;
          cfg.lon = j.results[0].longitude;
          cfg.city = j.results[0].name;
        } catch (e) {
          toast(t("weatherFail"));
          return;
        }
      }
      saveConfig(); closeModal(); refresh(); loadWeather();
    };
  }

  function bindLongPress(el, fn) {
    let timer = null, fired = false;
    el.addEventListener("pointerdown", () => {
      fired = false;
      timer = setTimeout(() => { fired = true; fn(); }, 560);
    });
    ["pointerup", "pointercancel", "pointerleave"].forEach((ev) => {
      el.addEventListener(ev, () => { if (timer) { clearTimeout(timer); timer = null; } });
    });
    el.addEventListener("click", (e) => { if (fired) { e.preventDefault(); e.stopPropagation(); fired = false; } }, true);
    el._longFired = () => fired;
  }

  document.getElementById("tiles").addEventListener("click", (e) => {
    const el = e.target.closest(".tile");
    if (!el) return;
    const slot = cfg.tiles[+el.dataset.idx];
    if (slot.kind === "settings") { openSettings(); return; }
    if (slot.kind === "drawer") { openDrawer(false); return; }
    if (!slot.pkg || !slotInstalled(slot)) { editTarget("tiles", +el.dataset.idx); return; }
    openApp(slot.pkg, slot.name);
  });
  document.getElementById("apps").addEventListener("click", (e) => {
    const el = e.target.closest(".app");
    if (!el) return;
    const slot = cfg.apps[+el.dataset.idx];
    if (!slot.pkg || !slotInstalled(slot)) { editTarget("apps", +el.dataset.idx); return; }
    openApp(slot.pkg, slot.name);
  });

  function attachEditors() {
    document.querySelectorAll("#tiles .tile").forEach((el) => {
      bindLongPress(el, () => {
        const slot = cfg.tiles[+el.dataset.idx];
        if (slot.kind === "settings" || slot.kind === "drawer") return;
        editTarget("tiles", +el.dataset.idx);
      });
    });
    document.querySelectorAll("#apps .app").forEach((el) => {
      bindLongPress(el, () => editTarget("apps", +el.dataset.idx));
    });
  }

  const sb = document.createElement("div");
  sb.className = "standby";
  sb.innerHTML = `<div id="sbTime" style="font-size:200px;font-weight:250;letter-spacing:.04em;font-variant-numeric:tabular-nums;line-height:1">--:--</div>
    <div id="sbDate" style="font-size:26px;color:rgba(255,255,255,.5)"></div>`;
  stage.appendChild(sb);
  let sbTimer = null;
  function updateSb() {
    const d = new Date();
    document.getElementById("sbTime").textContent = formatTime(d);
    document.getElementById("sbDate").textContent = d.toLocaleDateString(lang === "zh-CN" ? "zh-CN" : "en", {
      weekday: "long", month: "long", day: "numeric"
    }) + " · " + t("standbyHint");
  }
  function toggleStandby() {
    const on = sb.style.display !== "flex";
    sb.style.display = on ? "flex" : "none";
    if (on) {
      updateSb(); sbTimer = setInterval(updateSb, 15000);
      if (BR && BR.sleepDisplay) {
        try {
          const r = BR.sleepDisplay();
          if (String(r).indexOf("ERR") === 0) toast(t("noRootSleep"));
        } catch (e) {}
      }
    } else clearInterval(sbTimer);
  }
  sb.onclick = () => toggleStandby();

  document.getElementById("dock").addEventListener("click", (e) => {
    const el = e.target.closest(".ditem");
    if (!el) return;
    document.querySelectorAll("#dock .ditem").forEach((x) => x.classList.toggle("active", x === el));
    const act = el.dataset.act;
    if (act === "home") { if (BR && BR.home) { try { BR.home(); } catch (err) {} } }
    else if (act === "music") {
      if (cfg.playerPkg) openApp(cfg.playerPkg, t("music"));
      else {
        pickHandler = (a) => { cfg.playerPkg = a.pkg; saveConfig(); openApp(a.pkg, a.name); };
        openDrawer(true);
      }
    } else if (act === "drawer") openDrawer(false);
    else if (act === "standby") toggleStandby();
    else if (act === "edit") openSettings();
  });

  let demoPlaying = true, demoPos = 42, demoDur = 214;
  let mDurMs = 0, mPosMs = 0, mPosAt = 0, mIsPlaying = false, mReal = false;
  const fill = document.getElementById("mFill"), knob = document.getElementById("mKnob");
  function fmtMs(ms) {
    const s = Math.max(0, Math.floor(ms / 1000));
    return pad(Math.floor(s / 60)) + ":" + pad(s % 60);
  }
  function setPlayIcon(p) {
    document.getElementById("btnPlay").innerHTML = p
      ? `<svg width="40" height="40" viewBox="0 0 24 24" fill="currentColor"><rect x="6.5" y="4.5" width="4" height="15" rx="1.6"/><rect x="13.5" y="4.5" width="4" height="15" rx="1.6"/></svg>`
      : `<svg width="40" height="40" viewBox="0 0 24 24" fill="currentColor"><path d="M8 5.5v13l11-6.5z"/></svg>`;
  }
  function drawProgress(pos, total) {
    const p = Math.max(0, Math.min(1, pos / total)) * 100;
    fill.style.width = p + "%";
    knob.style.left = p + "%";
    document.getElementById("mCur").textContent = fmtMs(pos);
    document.getElementById("mDur").textContent = fmtMs(total);
  }
  function pollMedia() {
    if (DEMO) {
      document.getElementById("mTitle").textContent = t("demoMusicTitle");
      document.getElementById("mArtist").textContent = t("demoMusicArtist");
      if (demoPlaying) demoPos = (demoPos + 1) % demoDur;
      drawProgress(demoPos * 1000, demoDur * 1000);
      setPlayIcon(demoPlaying);
      return;
    }
    if (!BR.media) return;
    let j = null;
    try { j = JSON.parse(BR.media()); } catch (e) { return; }
    if (!j || !j.ok) {
      mReal = false;
      document.getElementById("mTitle").textContent = j && j.reason === "no-permission" ? t("mediaPermission") : t("noMedia");
      document.getElementById("mArtist").textContent = t("choosePlayer");
      return;
    }
    mReal = true;
    document.getElementById("mTitle").textContent = j.title || "—";
    document.getElementById("mArtist").textContent = [j.artist, j.album].filter(Boolean).join(" · ") || "—";
    if (j.art) {
      const coverEl = document.getElementById("cover");
      coverEl.style.backgroundImage = 'url("' + j.art + '")';
      coverEl.style.backgroundSize = "cover";
      coverEl.classList.add("art");
    }
    mDurMs = j.duration || 0;
    mPosMs = j.position || 0;
    mPosAt = Date.now();
    mIsPlaying = !!j.playing;
    setPlayIcon(mIsPlaying);
    drawProgress(mPosMs, mDurMs || 1);
  }
  document.getElementById("btnPlay").onclick = () => {
    if (DEMO) { demoPlaying = !demoPlaying; setPlayIcon(demoPlaying); return; }
    if (mReal && BR.mediaAction) { BR.mediaAction("toggle"); setTimeout(pollMedia, 450); }
    else if (BR.requestMediaAccess && BR.hasMediaAccess && !BR.hasMediaAccess()) BR.requestMediaAccess();
    else {
      pickHandler = (a) => { cfg.playerPkg = a.pkg; saveConfig(); openApp(a.pkg, a.name); };
      openDrawer(true);
    }
  };
  document.getElementById("btnPrev").onclick = () => {
    if (DEMO) { demoPos = 0; return; }
    if (mReal && BR.mediaAction) { BR.mediaAction("prev"); setTimeout(pollMedia, 500); }
  };
  document.getElementById("btnNext").onclick = () => {
    if (DEMO) { demoPos = 0; return; }
    if (mReal && BR.mediaAction) { BR.mediaAction("next"); setTimeout(pollMedia, 500); }
  };
  document.querySelector(".bar").onclick = (e) => {
    const r = e.currentTarget.getBoundingClientRect();
    const ratio = Math.min(1, Math.max(0, (e.clientX - r.left) / r.width));
    if (DEMO) { demoPos = Math.round(ratio * demoDur); return; }
    if (!mReal || !mDurMs || !BR.seek) return;
    try { BR.seek(Math.round(ratio * mDurMs)); } catch (err) {}
    mPosMs = ratio * mDurMs; mPosAt = Date.now();
  };

  function refresh() {
    lang = detectLang(cfg.lang);
    document.documentElement.lang = lang === "zh-CN" ? "zh-CN" : "en";
    document.getElementById("humLabel").textContent = t("humidity");
    document.getElementById("nowLabel").textContent = t("nowPlaying");
    document.getElementById("modeText").textContent = DEMO ? t("demo") : t("online");
    const banner = document.getElementById("demoBanner");
    banner.hidden = !DEMO;
    banner.textContent = t("demoBanner");
    renderTiles(); renderApps(); renderDock(); attachEditors(); tick();
  }

  loadConfig();
  refresh();
  loadWeather();
  setInterval(tick, 10000);
  setInterval(loadWeather, 10 * 60 * 1000);
  setInterval(() => {
    if (DEMO) pollMedia();
    else if (mReal) {
      const pos = mIsPlaying ? mPosMs + (Date.now() - mPosAt) : mPosMs;
      drawProgress(pos, mDurMs || 1);
    }
  }, 1000);
  setInterval(pollMedia, DEMO ? 1000 : 3000);
  pollMedia();
})();
