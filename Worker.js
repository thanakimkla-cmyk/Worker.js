// Darkness Hub — Key Server (Cloudflare Worker + KV)
// KV binding ชื่อ: KEYS   |   Secret ชื่อ: ADMIN
const ALPHA = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const SCOPES = ["ALL", "BSP", "BLX", "LTF", "SAE", "BLR", "DEV"];

const rnd = (n) => {
  const a = new Uint8Array(n);
  crypto.getRandomValues(a);
  return [...a].map((x) => ALPHA[x % 32]).join("");
};
const json = (o, s = 200) =>
  new Response(JSON.stringify(o), {
    status: s,
    headers: { "content-type": "application/json" },
  });

export default {
  async fetch(req, env) {
    const u = new URL(req.url);

    // ===== ผู้เล่นตรวจ Key =====
    if (u.pathname === "/check" && req.method === "POST") {
      let b;
      try { b = await req.json(); } catch { return json({ ok: false, err: "BAD" }, 400); }
      const key = String(b.key || "").trim().toUpperCase();
      const hwid = String(b.hwid || "").slice(0, 100);
      const map = String(b.map || "").toUpperCase();

      if (!/^DKH-[A-Z]{3}\d{2}-[A-Z2-9]{8}-[A-Z2-9]{8}$/.test(key) || !hwid)
        return json({ ok: false, err: "INVALID" });

      const raw = await env.KEYS.get("key:" + key);
      if (!raw) return json({ ok: false, err: "INVALID" });
      const r = JSON.parse(raw);

      if (r.revoked) return json({ ok: false, err: "REVOKED" });
      if (r.scope !== "ALL" && r.scope !== "DEV" && r.scope !== map)
        return json({ ok: false, err: "WRONG_MAP" });

      const now = Date.now();
      if (!r.hwid) {                       // ครั้งแรก: ผูกเครื่อง + เริ่มนับเวลา
        r.hwid = hwid;
        r.start = now;
        await env.KEYS.put("key:" + key, JSON.stringify(r));
      } else if (r.hwid !== hwid) {
        return json({ ok: false, err: "HWID" });
      }

      const exp = r.days > 0 ? r.start + r.days * 86400000 : null;
      if (exp && now >= exp) return json({ ok: false, err: "EXPIRED" });

      const script = map ? await env.KEYS.get("script:" + map) : null;
      return json({ ok: true, scope: r.scope, expires: exp, script });
    }

    // ===== แอดมิน (ต้องมี secret) =====
    if (u.pathname.startsWith("/admin/")) {
      if (!env.ADMIN || u.searchParams.get("secret") !== env.ADMIN)
        return json({ ok: false, err: "NO" }, 403);

      // /admin/create?secret=..&scope=BSP&days=7&count=5
      if (u.pathname === "/admin/create") {
        const scope = (u.searchParams.get("scope") || "").toUpperCase();
        const days = parseInt(u.searchParams.get("days") || "7");
        const count = Math.min(parseInt(u.searchParams.get("count") || "1"), 20);
        if (!SCOPES.includes(scope) || !(days >= 0 && days <= 99))
          return json({ ok: false, err: "PARAM" }, 400);
        const out = [];
        for (let i = 0; i < count; i++) {
          const key = `DKH-${scope}${String(days).padStart(2, "0")}-${rnd(8)}-${rnd(8)}`;
          await env.KEYS.put("key:" + key, JSON.stringify({ scope, days, hwid: null, start: null }));
          out.push(key);
        }
        return new Response(out.join("\n"), { headers: { "content-type": "text/plain" } });
      }

      // /admin/revoke?secret=..&key=DKH-...
      if (u.pathname === "/admin/revoke") {
        const key = (u.searchParams.get("key") || "").toUpperCase();
        const raw = await env.KEYS.get("key:" + key);
        if (!raw) return json({ ok: false, err: "NOTFOUND" }, 404);
        const r = JSON.parse(raw); r.revoked = true;
        await env.KEYS.put("key:" + key, JSON.stringify(r));
        return json({ ok: true });
      }

      // /admin/resethwid?secret=..&key=DKH-...  (ย้ายเครื่อง)
      if (u.pathname === "/admin/resethwid") {
        const key = (u.searchParams.get("key") || "").toUpperCase();
        const raw = await env.KEYS.get("key:" + key);
        if (!raw) return json({ ok: false, err: "NOTFOUND" }, 404);
        const r = JSON.parse(raw); r.hwid = null;   // เวลาเริ่มนับเดิมยังอยู่
        await env.KEYS.put("key:" + key, JSON.stringify(r));
        return json({ ok: true });
      }
    }

    return new Response("Darkness Hub Key Server", { status: 200 });
  },
};
