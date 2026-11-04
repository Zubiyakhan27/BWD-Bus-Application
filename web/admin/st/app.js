/* BWD Bus Admin Panel - one panel per transport service (TMT, KDMT, ST).
   Data comes from data.js (window.BWD_ADMIN), the same timetable the app uses. */
const DATA = window.BWD_ADMIN;
const KEY_NOTICES = "bwdAdminNotices_" + DATA.id;
const KEY_ACTIVITY = "bwdAdminActivity_" + DATA.id;

function load(key){ try { return JSON.parse(localStorage.getItem(key)) || []; } catch(e){ return []; } }
function save(key, v){ try { localStorage.setItem(key, JSON.stringify(v)); } catch(e){} }
function esc(t){ const d=document.createElement("div"); d.textContent=String(t); return d.innerHTML; }

function timeMinutes(txt){
  const m = /^(\d{1,2}):(\d{2})\s*(am|pm)/i.exec(txt || "");
  if(!m) return null;
  let h = Number(m[1]); const min = Number(m[2]); const p = m[3].toLowerCase();
  if(h === 12) h = 0;
  if(p === "pm") h += 12;
  return h * 60 + min;
}
function nowMinutes(){ const n = new Date(); return n.getHours() * 60 + n.getMinutes(); }

/* --- build records from the timetable --- */
const entries = DATA.entries.map((e, i) => ({
  routeId: "R-" + String(i + 1).padStart(3, "0"),
  busId: e.busNo,
  name: e.from + " → " + e.to,
  stops: e.stops,
  times: e.times,
  frequency: e.frequency || null
}));

function nextDeparture(entry){
  if(entry.frequency) return "Every " + entry.frequency[0].minutes + " min";
  const cur = nowMinutes();
  const all = entry.times.map(t => ({t, m: timeMinutes(t)})).filter(x => x.m !== null).sort((a,b)=>a.m-b.m);
  if(!all.length) return "-";
  const next = all.find(x => x.m >= cur) || all[0];
  return next.t;
}
function sortedTimes(entry){
  return entry.times.map(t => ({t, m: timeMinutes(t)})).filter(x => x.m !== null).sort((a,b)=>a.m-b.m);
}

const busIds = [...new Set(entries.map(e => e.busId))];

const pageInfo = {
  dashboard:["Dashboard","Welcome back, Admin!"],
  buses:["Bus Management","Manage buses and status"],
  schedules:["Schedules","Manage today's and upcoming bus schedules"],
  routes:["Routes","Manage active routes and route information"],
  notices:["Notices & Alerts","Publish and manage service notices"],
  activity:["Activity Log","Review recent administrator activity"],
  profile:["Admin Profile","Manage administrator information"]
};

const content = document.getElementById("content");
const title = document.getElementById("pageTitle");
const subtitle = document.getElementById("pageSubtitle");
const nav = document.getElementById("nav");
const toast = document.getElementById("toast");

function icon(name){ return `<i data-lucide="${name}"></i>`; }
function refreshIcons(){ if(window.lucide) lucide.createIcons(); }
function showToast(msg){ toast.textContent=msg; toast.classList.add("show"); setTimeout(()=>toast.classList.remove("show"),2200); }

function logActivity(text, kind){
  const log = load(KEY_ACTIVITY);
  log.unshift({text, kind: kind || "", at: new Date().toLocaleString("en-IN")});
  save(KEY_ACTIVITY, log.slice(0, 50));
}

function metric(ic,label,num,sub,gold=false){return `<div class="card"><div class="metric"><div class="icon-circle ${gold?'gold':''}">${icon(ic)}</div><div><h3>${label}</h3><div class="num">${num}</div></div><span class="arrow">${icon("arrow-right")}</span></div><div class="sub">${sub}</div></div>`}
function quick(ic,label,page){return `<button class="quick" onclick="go('${page}')">${icon(ic)}<b>${label}</b></button>`}

function activityItems(limit){
  const log = load(KEY_ACTIVITY);
  if(!log.length) return `<li><span class="dot"></span>No activity recorded yet<time></time></li>`;
  return log.slice(0, limit || log.length).map(a => `<li><span class="dot ${a.kind}"></span>${esc(a.text)}<time>${esc(a.at)}</time></li>`).join("");
}

function noticeCards(){
  const notices = load(KEY_NOTICES);
  if(!notices.length) return `<div class="notice"><div class="notice-icon">${icon("info")}</div><div><h3>No notices</h3><p>No active notices for ${esc(DATA.short)}.</p></div></div>`;
  return notices.map(n => `<div class="notice"><div class="notice-icon ${n.type==='Cancellation'?'red':''}">${icon(n.type==='Cancellation'?'alert-circle':'info')}</div><div><h3>${esc(n.title)}</h3><p>${esc(n.details)}<br>${esc(n.at)}</p></div><span class="tag ${n.type==='Notice'?'gold':''}">${esc(n.type)}</span></div>`).join("");
}

function dashboard(){
  const totalDepartures = entries.reduce((sum, e) => sum + (e.frequency ? 0 : e.times.length), 0);
  const freqCount = entries.filter(e => e.frequency).length;
  const notices = load(KEY_NOTICES);
  const rows = busIds.map(id => {
    const list = entries.filter(e => e.busId === id);
    const all = list.flatMap(sortedTimes).sort((a,b)=>a.m-b.m);
    const first = all.length ? all[0].t : "-";
    const last = all.length ? all[all.length-1].t : "-";
    const count = list.reduce((s, e) => s + (e.frequency ? 0 : e.times.length), 0);
    const nextList = list.map(e => ({e, n: nextDeparture(e)}));
    return `<tr><td><span class="badge">${esc(id)}</span></td><td>${list.length}</td><td>${count}${list.some(e=>e.frequency)?" + frequent":""}</td><td>${esc(first)} – ${esc(last)}</td><td>${esc(nextList[0].e.name)} (${esc(nextList[0].n)})</td></tr>`;
  }).join("");
  return `
<div class="cards">
 ${metric("bus-front","Total Buses",busIds.length,esc(DATA.short)+" – "+esc(DATA.full))}
 ${metric("route","Active Routes",entries.length,"Both directions counted",true)}
 ${metric("clock-3","Today's Schedules",totalDepartures,"Fixed departures"+(freqCount?" + "+freqCount+" frequent service(s)":""))}
 ${metric("bell","Active Notices",notices.length,"Published from this panel",true)}
</div>
<div class="grid2">
 <div class="panel">
  <div class="panel-head"><h2>${icon("zap")}Quick Actions</h2></div>
  <div class="quick-grid">
   ${quick("bus-front","Add Bus","buses")}
   ${quick("clock-3","Add Schedule","schedules")}
   ${quick("route","Add Route","routes")}
   ${quick("bell","Create Notice","notices")}
   ${quick("file-text","View Logs","activity")}
  </div>
 </div>
 <div class="panel">
  <div class="panel-head"><h2>${icon("file-text")}Recent Activity</h2><button class="link-btn" onclick="go('activity')">View All</button></div>
  <ul class="activity">${activityItems(5)}</ul>
 </div>
</div>
<div class="grid2">
 <div class="panel table-panel">
  <div class="panel-head"><h2>${icon("bus-front")}Bus Overview</h2><button class="link-btn" onclick="go('buses')">View All Buses</button></div>
  <table class="table"><thead><tr><th>Bus</th><th>Routes</th><th>Departures</th><th>First – Last</th><th>Next Departure</th></tr></thead>
  <tbody>${rows}</tbody></table>
 </div>
 <div class="panel table-panel">
  <div class="panel-head"><h2>${icon("megaphone")}Notice Board</h2><button class="link-btn" onclick="go('notices')">View All</button></div>
  <div class="notice-list">${noticeCards()}</div>
 </div>
</div>`;
}

function recordsPage(label, headers, rows){
 return `<div class="page-toolbar"><input class="search" placeholder="Search ${label.toLowerCase()}..." oninput="filterTable(this)"><button class="primary" onclick="showToast('Add ${label} form is ready for integration')">${icon("plus")}Add ${label}</button></div>
 <div class="panel"><table class="table data-table"><thead><tr>${headers.map(h=>`<th>${h}</th>`).join("")}<th>Action</th></tr></thead><tbody>${rows.map((r,i)=>`<tr>${r.map(x=>`<td>${esc(x)}</td>`).join("")}<td><div class="actions"><button class="small-btn" onclick="showToast('Opening ${label} ${i+1}')">View</button><button class="small-btn" onclick="showToast('Edit mode opened')">Edit</button></div></td></tr>`).join("")}</tbody></table></div>`;
}

function busesPage(){
  return recordsPage("Bus", ["Bus ID","Operator","Route","Status","Next Departure"],
    entries.map(e => [e.busId, DATA.short, e.name, "Active", nextDeparture(e)]));
}
function schedulesPage(){
  const rows = []; let n = 1;
  entries.forEach(e => {
    if(e.frequency){
      rows.push(["S-"+String(n++).padStart(3,"0"), e.busId, e.name,
        e.frequency.map(f => f.start+" – "+f.end+" (every "+f.minutes+" min)").join("; "), "Active"]);
    } else {
      sortedTimes(e).forEach(x => rows.push(["S-"+String(n++).padStart(3,"0"), e.busId, e.name, x.t, "Active"]));
    }
  });
  return recordsPage("Schedule", ["Schedule ID","Bus","Route","Time","Status"], rows);
}
function routesPage(){
  return recordsPage("Route", ["Route ID","Route Name","Operator","Stops"],
    entries.map(e => [e.routeId, e.name, DATA.short, String(e.stops.length)]));
}
function noticesPage(){
  const notices = load(KEY_NOTICES);
  const cards = notices.map((n,i)=>`<div class="record-card"><div class="notice-icon ${n.type==='Cancellation'?'red':''}">${icon(n.type==='Cancellation'?'alert-circle':'info')}</div><h3>${esc(n.title)}</h3><p>${esc(n.details)}</p><p>${esc(n.at)}</p><span class="tag ${n.type==='Notice'?'gold':''}">${esc(n.type)}</span><div class="actions"><button class="small-btn" onclick="deleteNotice(${i})">Delete</button></div></div>`).join("");
  return `<div class="page-toolbar"><div></div><button class="primary" onclick="createNotice()">${icon("plus")}Create Notice</button></div><div class="page-grid">${cards || `<div class="record-card"><h3>No notices yet</h3><p>Use "Create Notice" to publish one.</p></div>`}</div>`;
}
function createNotice(){
  const t = prompt("Notice title");
  if(!t) return;
  const d = prompt("Notice details") || "";
  const c = confirm("Is this a cancellation?\nOK = Cancellation, Cancel = General notice");
  const notices = load(KEY_NOTICES);
  notices.unshift({title:t, details:d, type:c?"Cancellation":"Notice", at:new Date().toLocaleString("en-IN")});
  save(KEY_NOTICES, notices);
  logActivity("Notice added: " + t, "yellow");
  showToast("Notice created");
  render("notices");
}
function deleteNotice(i){
  const notices = load(KEY_NOTICES);
  const removed = notices.splice(i, 1)[0];
  save(KEY_NOTICES, notices);
  if(removed) logActivity("Notice removed: " + removed.title, "red");
  render("notices");
}
function activityPage(){
  return `<div class="panel"><div class="panel-head"><h2>${icon("history")}All Activity</h2></div><ul class="activity">${activityItems()}</ul></div>`;
}
function profilePage(){return `<div class="panel"><div class="panel-head"><h2>${icon("user-cog")}Administrator Profile</h2></div><div class="form"><div class="field"><label>Name</label><input value="Admin"></div><div class="field"><label>Email</label><input value="admin@bwdbus.local"></div><div class="field"><label>Role</label><input value="${esc(DATA.short)} Administrator"></div><div class="field"><label>Phone</label><input value="+91 00000 00000"></div><div class="field full"><button class="primary" onclick="showToast('Profile saved successfully')">Save Changes</button></div></div></div>`}

function genericPage(page){
 if(page==="buses") return busesPage();
 if(page==="schedules") return schedulesPage();
 if(page==="routes") return routesPage();
 if(page==="notices") return noticesPage();
 if(page==="activity") return activityPage();
 if(page==="profile") return profilePage();
}

function filterTable(input){const q=input.value.toLowerCase();input.closest(".panel").querySelectorAll("tbody tr").forEach(tr=>tr.style.display=tr.innerText.toLowerCase().includes(q)?"":"none")}
function go(page){history.pushState({page}, "", "#"+page);render(page);document.querySelector(".sidebar").classList.remove("open")}
function render(page=location.hash.slice(1)||"dashboard"){
 if(!pageInfo[page]) page="dashboard";
 title.textContent=pageInfo[page][0]; subtitle.textContent=pageInfo[page][1];
 document.querySelectorAll(".nav-item").forEach(b=>b.classList.toggle("active",b.dataset.page===page));
 content.innerHTML=page==="dashboard"?dashboard():genericPage(page);
 refreshIcons();
}
nav.addEventListener("click",e=>{const b=e.target.closest(".nav-item");if(b)go(b.dataset.page)});
document.getElementById("menuBtn").onclick=()=>document.querySelector(".sidebar").classList.toggle("open");
document.getElementById("logoutBtn").onclick=()=>BWDAuth.logout();
window.addEventListener("popstate",()=>render());
window.addEventListener("hashchange",()=>render());
document.getElementById("todayDate").lastChild.textContent =
  new Date().toLocaleDateString("en-GB",{day:"2-digit",month:"short",year:"numeric"});
render();
