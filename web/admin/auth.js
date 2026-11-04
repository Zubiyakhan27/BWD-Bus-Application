/* BWD Bus Admin - login gate shared by the TMT, KDMT and ST panels.

   The panel (data.js + app.js) is NOT loaded until the admin has signed in with
   the email and password stored (as a salted hash only) in auth-config.js.
   Change the login with:  python tools/set_admin_password.py

   Note: this is a front-end gate (the panels are static files). It keeps casual
   visitors out; for protection against a determined attacker, serve the panels
   behind a real server-side login. */
(function (root) {
  "use strict";

  /* ---------- SHA-256 / PBKDF2 (pure JS, works on plain http too) ---------- */
  var K = new Uint32Array([
    0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
    0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
    0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
    0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
    0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
    0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
    0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
    0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
  ]);
  var IV = [0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19];
  var W = new Uint32Array(64);

  function compress(state, w16) {
    var i, a, b, s0, s1;
    for (i = 0; i < 16; i++) W[i] = w16[i];
    for (i = 16; i < 64; i++) {
      a = W[i - 15]; b = W[i - 2];
      s0 = ((a >>> 7) | (a << 25)) ^ ((a >>> 18) | (a << 14)) ^ (a >>> 3);
      s1 = ((b >>> 17) | (b << 15)) ^ ((b >>> 19) | (b << 13)) ^ (b >>> 10);
      W[i] = (W[i - 16] + s0 + W[i - 7] + s1) | 0;
    }
    var A = state[0], B = state[1], C = state[2], D = state[3],
        E = state[4], F = state[5], G = state[6], H = state[7];
    for (i = 0; i < 64; i++) {
      var S1 = ((E >>> 6) | (E << 26)) ^ ((E >>> 11) | (E << 21)) ^ ((E >>> 25) | (E << 7));
      var ch = (E & F) ^ (~E & G);
      var t1 = (H + S1 + ch + K[i] + W[i]) | 0;
      var S0 = ((A >>> 2) | (A << 30)) ^ ((A >>> 13) | (A << 19)) ^ ((A >>> 22) | (A << 10));
      var maj = (A & B) ^ (A & C) ^ (B & C);
      var t2 = (S0 + maj) | 0;
      H = G; G = F; F = E; E = (D + t1) | 0; D = C; C = B; B = A; A = (t1 + t2) | 0;
    }
    return new Uint32Array([
      (state[0] + A) | 0, (state[1] + B) | 0, (state[2] + C) | 0, (state[3] + D) | 0,
      (state[4] + E) | 0, (state[5] + F) | 0, (state[6] + G) | 0, (state[7] + H) | 0
    ]);
  }

  function utf8(str) {
    return new TextEncoder().encode(String(str));
  }
  function wordsToHex(words) {
    var out = "";
    for (var i = 0; i < words.length; i++) out += ("00000000" + (words[i] >>> 0).toString(16)).slice(-8);
    return out;
  }
  function hexToBytes(hex) {
    var out = new Uint8Array(hex.length / 2);
    for (var i = 0; i < out.length; i++) out[i] = parseInt(hex.substr(i * 2, 2), 16);
    return out;
  }
  function bytesToHex(bytes) {
    var out = "";
    for (var i = 0; i < bytes.length; i++) out += ("0" + bytes[i].toString(16)).slice(-2);
    return out;
  }

  function sha256Bytes(bytes) {
    var len = bytes.length;
    var total = ((len + 9 + 63) >> 6) << 6;
    var buf = new Uint8Array(total);
    buf.set(bytes);
    buf[len] = 0x80;
    var bits = len * 8;
    buf[total - 4] = (bits >>> 24) & 255; buf[total - 3] = (bits >>> 16) & 255;
    buf[total - 2] = (bits >>> 8) & 255;  buf[total - 1] = bits & 255;
    var state = new Uint32Array(IV), w = new Uint32Array(16);
    for (var off = 0; off < total; off += 64) {
      for (var i = 0; i < 16; i++) {
        w[i] = (buf[off + i * 4] << 24) | (buf[off + i * 4 + 1] << 16) | (buf[off + i * 4 + 2] << 8) | buf[off + i * 4 + 3];
      }
      state = compress(state, w);
    }
    return state;
  }
  function sha256Hex(str) { return wordsToHex(sha256Bytes(utf8(str))); }

  /* block of 16 words from <=55 message bytes, as if it followed `prefixLen` bytes */
  function blockFromBytes(msg, prefixLen) {
    var b = new Uint8Array(64);
    b.set(msg);
    b[msg.length] = 0x80;
    var bits = (prefixLen + msg.length) * 8;
    b[60] = (bits >>> 24) & 255; b[61] = (bits >>> 16) & 255; b[62] = (bits >>> 8) & 255; b[63] = bits & 255;
    var w = new Uint32Array(16);
    for (var i = 0; i < 16; i++) w[i] = (b[i * 4] << 24) | (b[i * 4 + 1] << 16) | (b[i * 4 + 2] << 8) | b[i * 4 + 3];
    return w;
  }

  /* PBKDF2-HMAC-SHA256, 32-byte output, salt of up to 51 bytes. Returns hex. */
  function pbkdf2Js(password, saltHex, iterations) {
    var key = utf8(password);
    if (key.length > 64) {
      var kw = sha256Bytes(key), kb = new Uint8Array(32);
      for (var q = 0; q < 8; q++) { kb[q*4] = kw[q] >>> 24; kb[q*4+1] = (kw[q] >>> 16) & 255; kb[q*4+2] = (kw[q] >>> 8) & 255; kb[q*4+3] = kw[q] & 255; }
      key = kb;
    }
    var ipad = new Uint8Array(64), opad = new Uint8Array(64), i;
    for (i = 0; i < 64; i++) { var kbyte = i < key.length ? key[i] : 0; ipad[i] = kbyte ^ 0x36; opad[i] = kbyte ^ 0x5c; }
    function toWords(b) {
      var w = new Uint32Array(16);
      for (var j = 0; j < 16; j++) w[j] = (b[j*4] << 24) | (b[j*4+1] << 16) | (b[j*4+2] << 8) | b[j*4+3];
      return w;
    }
    var ist = compress(new Uint32Array(IV), toWords(ipad));
    var ost = compress(new Uint32Array(IV), toWords(opad));

    var salt = hexToBytes(saltHex);
    var first = new Uint8Array(salt.length + 4);
    first.set(salt); first[first.length - 1] = 1;           /* salt || INT(1) */
    var u = compress(ost, padDigest(compress(ist, blockFromBytes(first, 64))));
    var t = new Uint32Array(u);
    for (i = 1; i < iterations; i++) {
      u = compress(ost, padDigest(compress(ist, padDigest(u))));
      for (var k = 0; k < 8; k++) t[k] ^= u[k];
    }
    return wordsToHex(t);
  }
  /* 8-word digest -> 16-word block (as the 32-byte message after a 64-byte key block) */
  function padDigest(d) {
    var w = new Uint32Array(16);
    w.set(d); w[8] = 0x80000000; w[15] = (64 + 32) * 8;
    return w;
  }

  function pbkdf2(password, saltHex, iterations) {
    var subtle = root.crypto && root.crypto.subtle;
    if (subtle && root.isSecureContext !== false) {
      return subtle.importKey("raw", utf8(password), "PBKDF2", false, ["deriveBits"])
        .then(function (k) {
          return subtle.deriveBits({ name: "PBKDF2", hash: "SHA-256", salt: hexToBytes(saltHex), iterations: iterations }, k, 256);
        })
        .then(function (bits) { return bytesToHex(new Uint8Array(bits)); })
        .catch(function () { return pbkdf2Js(password, saltHex, iterations); });
    }
    /* plain http (e.g. phone on Wi-Fi): browsers hide WebCrypto, use the JS version */
    return new Promise(function (resolve) { setTimeout(function () { resolve(pbkdf2Js(password, saltHex, iterations)); }, 30); });
  }

  function safeEqual(a, b) {
    if (a.length !== b.length) return false;
    var r = 0;
    for (var i = 0; i < a.length; i++) r |= a.charCodeAt(i) ^ b.charCodeAt(i);
    return r === 0;
  }

  var api = { _pbkdf2Js: pbkdf2Js, _sha256Hex: sha256Hex, _pbkdf2: pbkdf2 };

  /* ---------- everything below needs a browser ---------- */
  if (typeof document === "undefined") {
    if (typeof module !== "undefined") module.exports = api;
    return;
  }

  var CFG = root.BWD_AUTH;
  var SESSION_KEY = "bwdAdminSession";
  var LOCK_KEY = "bwdAdminLock";
  var SESSION_MS = 8 * 60 * 60 * 1000;   /* stay signed in for 8 hours */
  var MAX_TRIES = 5, LOCK_MS = 5 * 60 * 1000;
  var LOGO_SOURCES = [
    "../../assets/assets/images/logo.jpg",          /* same file the app tries first */
    "https://i.postimg.cc/7YGZXm10/Logo.jpg"        /* same address the app falls back to */
  ];

  function token(exp) { return sha256Hex(CFG.hash + "|" + exp); }
  function readJSON(store, key) { try { return JSON.parse(store.getItem(key)); } catch (e) { return null; } }
  function validSession() {
    var s = readJSON(root.sessionStorage, SESSION_KEY);
    return !!(s && s.exp > Date.now() && s.t === token(s.exp));
  }
  function startSession() {
    var exp = Date.now() + SESSION_MS;
    try { root.sessionStorage.setItem(SESSION_KEY, JSON.stringify({ exp: exp, t: token(exp) })); } catch (e) {}
  }
  function lockState() {
    var l = readJSON(root.localStorage, LOCK_KEY) || { n: 0, until: 0 };
    if (l.until && l.until < Date.now()) l = { n: 0, until: 0 };
    return l;
  }
  function setLock(l) { try { root.localStorage.setItem(LOCK_KEY, JSON.stringify(l)); } catch (e) {} }

  /* logo: same image as the app's first page, with the same fallbacks */
  function setupLogo(img) {
    var i = 0;
    function next() {
      if (i >= LOGO_SOURCES.length) {
        var fb = document.createElement("span");
        fb.className = "logo-fallback"; fb.textContent = "🚌";
        if (img.parentNode) img.parentNode.replaceChild(fb, img);
        return;
      }
      img.src = LOGO_SOURCES[i++];
    }
    img.onerror = next;
    next();
  }
  function setupLogos(scope) {
    var list = (scope || document).querySelectorAll("img[data-bwd-logo]");
    for (var i = 0; i < list.length; i++) setupLogo(list[i]);
  }

  function loadScripts(files, done) {
    var i = 0;
    (function next() {
      if (i >= files.length) { if (done) done(); return; }
      var s = document.createElement("script");
      s.src = files[i++];
      s.onload = next;
      document.body.appendChild(s);
    })();
  }

  function unlock(files) {
    var gate = document.getElementById("loginGate");
    if (gate) gate.remove();
    document.body.classList.remove("locked");
    loadScripts(files);
  }

  function showLogin(files) {
    var sub = document.querySelector(".brand-sub");
    var service = sub ? sub.textContent : "Admin Panel";
    var gate = document.createElement("div");
    gate.id = "loginGate";
    gate.innerHTML =
      '<form class="login-card" id="loginForm" autocomplete="on" novalidate>' +
        '<div class="login-logo"><img data-bwd-logo alt="BWD Bus logo" referrerpolicy="no-referrer"></div>' +
        '<h1>BWD Bus</h1>' +
        '<p class="login-sub"></p>' +
        '<label for="loginEmail">Email</label>' +
        '<input id="loginEmail" name="email" type="email" autocomplete="username" required>' +
        '<label for="loginPassword">Password</label>' +
        '<input id="loginPassword" name="password" type="password" autocomplete="current-password" required>' +
        '<label class="show-pw"><input type="checkbox" id="showPw"> Show password</label>' +
        '<div class="login-error" id="loginError" role="alert"></div>' +
        '<button type="submit" id="loginBtn">Sign in</button>' +
        '<p class="login-note">Authorised administrators only.</p>' +
      '</form>';
    gate.querySelector(".login-sub").textContent = service + " – Sign in";
    document.body.appendChild(gate);
    setupLogos(gate);

    var form = gate.querySelector("#loginForm"),
        email = gate.querySelector("#loginEmail"),
        pass = gate.querySelector("#loginPassword"),
        err = gate.querySelector("#loginError"),
        btn = gate.querySelector("#loginBtn");
    gate.querySelector("#showPw").onchange = function () { pass.type = this.checked ? "text" : "password"; };
    email.focus();

    function fail(msg) { err.textContent = msg; btn.disabled = false; btn.textContent = "Sign in"; pass.value = ""; pass.focus(); }

    form.addEventListener("submit", function (ev) {
      ev.preventDefault();
      err.textContent = "";
      var lock = lockState();
      if (lock.until > Date.now()) {
        err.textContent = "Too many attempts. Try again in " + Math.ceil((lock.until - Date.now()) / 60000) + " minute(s).";
        return;
      }
      if (!email.value.trim() || !pass.value) { err.textContent = "Enter your email and password."; return; }
      btn.disabled = true; btn.textContent = "Checking…";
      var emailOk = email.value.trim().toLowerCase() === String(CFG.email).trim().toLowerCase();
      pbkdf2(pass.value, CFG.salt, CFG.iterations).then(function (h) {
        var ok = safeEqual(h, CFG.hash) && emailOk;   /* both are always checked */
        if (ok) {
          setLock({ n: 0, until: 0 });
          startSession();
          unlock(files);
        } else {
          var l = lockState(); l.n += 1;
          if (l.n >= MAX_TRIES) { l.until = Date.now() + LOCK_MS; l.n = 0; setLock(l); fail("Too many attempts. Locked for 5 minutes."); }
          else { setLock(l); fail("Incorrect email or password."); }
        }
      });
    });
  }

  api.guard = function (files) {
    document.body.classList.add("locked");
    setupLogos(document.querySelector(".app"));
    if (!CFG || !CFG.hash) {
      document.body.innerHTML = '<p style="font:16px sans-serif;padding:30px">Admin login is not configured (auth-config.js is missing).</p>';
      return;
    }
    if (validSession()) unlock(files); else showLogin(files);
  };
  api.logout = function () {
    try { root.sessionStorage.removeItem(SESSION_KEY); } catch (e) {}
    root.location.reload();
  };
  api.setupLogos = setupLogos;

  root.BWDAuth = api;
})(typeof window !== "undefined" ? window : globalThis);
