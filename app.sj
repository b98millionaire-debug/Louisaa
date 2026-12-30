const DEFAULT_PRODUCTS = [
{ id: "p1", name: "Oud Royal", category: "Woody", size: "100 ml", price: 120, points: 12, notes:
"Agarwood, saffron, cedar", image: "", swatch: "linear-gradient(135deg,#2b1d12,#7a552c)" },
{ id: "p2", name: "Rose Éternelle", category: "Floral", size: "50 ml", price: 95, points: 10, notes:
"Damask rose, peony, musk", image: "", swatch: "linear-gradient(135deg,#6e2d3b,#c27885)" },
{ id: "p3", name: "Ambre Doré", category: "Oriental", size: "100 ml", price: 135, points: 14,
notes: "Amber, vanilla, benzoin", image: "", swatch: "linear-gradient(135deg,#5e3a13,#c88b3a)"
},
{ id: "p4", name: "Fleur d'Orange", category: "Citrus", size: "75 ml", price: 85, points: 9, notes:
"Neroli, bergamot, white tea", image: "", swatch: "linear-gradient(135deg,#2e5948,#7ba887)" },
{ id: "p5", name: "Velours Noir", category: "Oriental", size: "100 ml", price: 150, points: 15,
notes: "Black orchid, incense, leather", image: "", swatch:
"linear-gradient(135deg,#18181b,#4b3f54)" },
{ id: "p6", name: "Jasmin Blanc", category: "Floral", size: "50 ml", price: 80, points: 8, notes:
"Jasmine sambac, pear, sandalwood", image: "", swatch:
"linear-gradient(135deg,#3b4c5e,#869eb5)" }
];
const REWARD_THRESHOLD = 50;
const STORE_KEY = "louisa_state_v1";
const PRODUCTS_KEY = "louisa_products_v1";
function getProducts() {
try {
const raw = localStorage.getItem(PRODUCTS_KEY);
if (!raw) return DEFAULT_PRODUCTS.slice();
const parsed = JSON.parse(raw);
return Array.isArray(parsed) ? parsed : DEFAULT_PRODUCTS.slice();
} catch {
return DEFAULT_PRODUCTS.slice();
}
}
function saveProducts(products) {
localStorage.setItem(PRODUCTS_KEY, JSON.stringify(products));
}
function loadState() {
const fallback = {
cart: [],
points: 20,
history: [
{ date: "2026-12-10", desc: "Welcome Bonus", delta: "+20 pts" } ],
reservations: []
};
try {
const raw = localStorage.getItem(STORE_KEY);
return raw ? { ...fallback, ...JSON.parse(raw) } : fallback;],
reservations: []
};
try {
const raw = localStorage.getItem(STORE_KEY);
return raw ? { ...fallback, ...JSON.parse(raw) } : fallback;
} catch {
return fallback;
}
}
function saveState(state) {
localStorage.setItem(STORE_KEY, JSON.stringify(state));
updateHeaderBadges();
}
function escapeHtml(str) {
return String(str ?? "")
.replace(/&/g, "&amp;")
.replace(/</g, "&lt;")
.replace(/>/g, "&gt;")
.replace(/"/g, "&quot;")
.replace(/'/g, "&#39;");
}
function showToast(msg) {
let el = document.getElementById("toast");
if (!el) {
el = document.createElement("div");
el.id = "toast";
el.className = "toast";
document.body.appendChild(el);
}
el.textContent = msg;
el.classList.add("show");
clearTimeout(showToast._t);
showToast._t = setTimeout(() => el.classList.remove("show"), 2600);
}
function updateHeaderBadges() {
const state = loadState();
const cartCount = state.cart.reduce((sum, item) => sum + item.qty, 0);
document.querySelectorAll("[data-cart-count]").forEach(el => el.textContent = cartCount); document.querySelectorAll("[data-points-count]").forEach(el => el.textContent = state.points);
}
function addToCart(productId) {
const product = getProducts().find(p => p.id === productId);
if (!product) return;
const state = loadState();
const existing = state.cart.find(i => i.id === productId);
if (existing) existing.qty += 1;
else state.cart.push({ id: product.id, name: product.name, price: product.price, points:
product.points, qty: 1 });
saveState(state);
showToast(`${product.name} added to cart (+${product.points} loyalty pts on purchase).`);
}
function removeFromCart(productId) {
const state = loadState();
state.cart = state.cart.filter(i => i.id !== productId);
saveState(state);
renderCheckout();
}
function renderCatalog(filter = "All") {
const grid = document.getElementById("catalog-grid");
if (!grid) return;
const products = getProducts();
const items = filter === "All" ? products : products.filter(p => p.category === filter);
if (!items.length) {
grid.innerHTML = '<p style="color:var(--muted);">No fragrances found in this category.</p>';
return;
}
grid.innerHTML = items.map(p => {
const thumb = p.image
? `<div class="product-thumb has-image"><img src="${escapeHtml(p.image)}"
alt="${escapeHtml(p.name)}" /></div>`
: `<div class="product-thumb" style="background:${p.swatch ||
"linear-gradient(135deg,#2b1d12,#7a552c)"}">${escapeHtml(p.name)}</div>`;
return `
<article class="card">
${thumb}
<div class="product-meta">
<span class="tag">${escapeHtml(p.category)} • ${escapeHtml(p.size || "100 ml")}</span>
<span class="price">$${p.price}</span> </div>
<h3>${escapeHtml(p.name)}</h3>
<p style="color:var(--muted);font-size:0.9rem;">${escapeHtml(p.notes)}</p>
<p style="font-size:0.84rem;color:var(--gold-dark);font-weight:600;">Earn +${p.points} loyalty
points</p>
<div class="card-actions">
<button class="btn btn-primary btn-sm" onclick="addToCart('${escapeHtml(p.id)}')">Add to
Cart</button>
<a class="btn btn-outline btn-sm"
href="reservation.html?product=${encodeURIComponent(p.id)}">Reserve</a>
</div>
</article>
`;
}).join("");
}
function initCatalogFilters() {
const bar = document.getElementById("filter-bar");
if (!bar) return;
bar.querySelectorAll("button").forEach(btn => {
btn.addEventListener("click", () => {
bar.querySelectorAll("button").forEach(b => b.classList.remove("active"));
btn.classList.add("active");
renderCatalog(btn.dataset.filter);
});
});
}
function renderLoyalty() {
const ptsEl = document.getElementById("loyalty-points");
if (!ptsEl) return;
const state = loadState();
const pct = Math.min(100, Math.round((state.points / REWARD_THRESHOLD) * 100));
const remaining = Math.max(0, REWARD_THRESHOLD - state.points);
ptsEl.textContent = state.points;
document.getElementById("loyalty-progress").style.width = pct + "%";
document.getElementById("loyalty-status").textContent =
remaining === 0
? "Congratulations! You can claim your free perfume now."
: `${remaining} more points until a free 50 ml perfume.`;
const claimBtn = document.getElementById("claim-reward-btn");
claimBtn.disabled = state.points < REWARD_THRESHOLD; const historyList = document.getElementById("loyalty-history");
historyList.innerHTML = state.history.slice().reverse().map(h => `
<div class="list-row">
<div><strong>${escapeHtml(h.desc)}</strong><div
style="font-size:0.82rem;color:var(--muted);">${escapeHtml(h.date)}</div></div>
<span style="font-weight:700;color:${h.delta.startsWith("+") ? "var(--success)" :
"var(--gold-dark)"};">${escapeHtml(h.delta)}</span>
</div>
`).join("");
}
function claimFreePerfume() {
const state = loadState();
if (state.points < REWARD_THRESHOLD) return;
state.points -= REWARD_THRESHOLD;
state.history.push({
date: new Date().toISOString().slice(0, 10),
desc: "Redeemed Free 50 ml Perfume Reward",
delta: `-${REWARD_THRESHOLD} pts`
});
saveState(state);
renderLoyalty();
showToast("Free perfume reward claimed! Code: LOUISA-FREE50");
}
function initReservationPage() {
const form = document.getElementById("reservation-form");
if (!form) return;
const products = getProducts();
const select = document.getElementById("res-product");
select.innerHTML = products.map(p => `<option value="${escapeHtml(p.name)}
($${p.price})">${escapeHtml(p.name)} — $${p.price}</option>`).join("");
const params = new URLSearchParams(window.location.search);
const prod = products.find(p => p.id === params.get("product"));
if (prod) select.value = `${prod.name} ($${prod.price})`;
const renderList = () => {
const state = loadState();
const list = document.getElementById("reservations-list");
list.innerHTML = state.reservations.length
? state.reservations.map(r => `
<div class="list-row"> <div><strong>${escapeHtml(r.product)}</strong><div
style="font-size:0.84rem;color:var(--muted);">${escapeHtml(r.store)} • ${escapeHtml(r.date)} at
${escapeHtml(r.time)}</div></div>
<span class="tag">${escapeHtml(r.name)}</span>
</div>
`).join("")
: '<p style="color:var(--muted);">No reservations yet.</p>';
};
renderList();
form.addEventListener("submit", e => {
e.preventDefault();
const state = loadState();
state.reservations.unshift({
name: document.getElementById("res-name").value.trim(),
email: document.getElementById("res-email").value.trim(),
product: select.value,
store: document.getElementById("res-store").value,
date: document.getElementById("res-date").value,
time: document.getElementById("res-time").value
});
saveState(state);
form.reset();
renderList();
showToast("Perfume reservation confirmed!");
});
}
function renderCheckout() {
const cartEl = document.getElementById("cart-items");
if (!cartEl) return;
const state = loadState();
if (!state.cart.length) {
cartEl.innerHTML = '<p style="color:var(--muted);">Your cart is empty. <a href="catalog.html"
style="text-decoration:underline;">Browse perfumes</a>.</p>';
document.getElementById("cart-total").textContent = "$0";
document.getElementById("cart-points-earn").textContent = "+0 pts";
return;
}
const total = state.cart.reduce((s, i) => s + i.price * i.qty, 0);
const ptsEarn = state.cart.reduce((s, i) => s + i.points * i.qty, 0);
cartEl.innerHTML = state.cart.map(i => `
<div class="list-row"> <div><strong>${escapeHtml(i.name)}</strong> × ${i.qty}<div
style="font-size:0.82rem;color:var(--gold-dark);">+${i.points * i.qty} loyalty pts</div></div>
<div style="display:flex;align-items:center;gap:0.7rem;">
<strong>$${i.price * i.qty}</strong>
<button class="btn btn-outline btn-sm"
onclick="removeFromCart('${escapeHtml(i.id)}')">Remove</button>
</div>
</div>
`).join("");
document.getElementById("cart-total").textContent = "$" + total;
document.getElementById("cart-points-earn").textContent = `+${ptsEarn} pts`;
}
function initCheckoutForm() {
const form = document.getElementById("checkout-form");
if (!form) return;
const cardFields = document.getElementById("card-fields");
const toggleCard = () => {
const method = document.querySelector('input[name="payment"]:checked').value;
cardFields.style.display = method === "card" ? "block" : "none";
};
document.querySelectorAll('input[name="payment"]').forEach(r =>
r.addEventListener("change", toggleCard));
toggleCard();
form.addEventListener("submit", e => {
e.preventDefault();
const state = loadState();
if (!state.cart.length) {
showToast("Add a perfume to your cart first.");
return;
}
const method = document.querySelector('input[name="payment"]:checked').value;
if (method === "card") {
const cardNum = document.getElementById("card-number").value.replace(/\s+/g, "");
if (cardNum.length < 12) {
showToast("Please enter a valid credit card number.");
return;
}
}
const earned = state.cart.reduce((s, i) => s + i.points * i.qty, 0);
const total = state.cart.reduce((s, i) => s + i.price * i.qty, 0);
state.points += earned; state.history.push({
date: new Date().toISOString().slice(0, 10),
desc: `Order ($${total}) via ${method === "card" ? "Credit Card" : "Cash on Delivery"}`,
delta: `+${earned} pts`
});
state.cart = [];
saveState(state);
renderCheckout();
form.reset();
toggleCard();
const confirmBox = document.getElementById("order-confirmation");
confirmBox.style.display = "block";
confirmBox.textContent = `Order confirmed! Paid via ${method === "card" ? "Credit Card" :
"Cash on Delivery"}. You earned +${earned} loyalty points (total: ${state.points} pts).`;
showToast("Order placed successfully!");
});
}
function renderAdminProducts() {
const list = document.getElementById("admin-products-list");
if (!list) return;
const products = getProducts();
const countEl = document.getElementById("admin-product-count");
if (countEl) countEl.textContent = `${products.length} item${products.length === 1 ? "" : "s"}`;
if (!products.length) {
list.innerHTML = '<p style="color:var(--muted);">No products yet. Add your first perfume using
the form.</p>';
return;
}
list.innerHTML = products.map(p => {
const thumb = p.image
? `<img class="admin-thumb" src="${escapeHtml(p.image)}" alt="${escapeHtml(p.name)}"
/>`
: `<div class="admin-thumb" style="background:${p.swatch ||
"linear-gradient(135deg,#2b1d12,#7a552c)"}"></div>`;
return `
<div class="list-row admin-row">
<div style="display:flex;align-items:center;gap:0.85rem;min-width:0;">
${thumb}
<div style="min-width:0;">
<strong>${escapeHtml(p.name)}</strong> — <span
style="color:var(--gold-dark);font-weight:700;">$${p.price}</span>
<div style="font-size:0.82rem;color:var(--muted);">${escapeHtml(p.category)} • ${escapeHtml(p.size || "100 ml")} • +${p.points} pts</div>
<div
style="font-size:0.82rem;color:var(--muted);white-space:nowrap;overflow:hidden;text-overflow:el
lipsis;max-width:260px;">${escapeHtml(p.notes)}</div>
</div>
</div>
<div style="display:flex;gap:0.4rem;flex-shrink:0;">
<button class="btn btn-outline btn-sm" type="button"
onclick="editProduct('${escapeHtml(p.id)}')">Edit</button>
<button class="btn btn-danger btn-sm" type="button"
onclick="deleteProduct('${escapeHtml(p.id)}')">Delete</button>
</div>
</div>
`;
}).join("");
}
function resetAdminForm() {
const form = document.getElementById("admin-product-form");
if (!form) return;
form.reset();
document.getElementById("prod-id").value = "";
document.getElementById("prod-size").value = "100 ml";
document.getElementById("admin-form-title").textContent = "Add New Product";
document.getElementById("admin-submit-btn").textContent = "Add Product";
document.getElementById("admin-cancel-btn").style.display = "none";
}
function editProduct(id) {
const product = getProducts().find(p => p.id === id);
if (!product) return;
document.getElementById("prod-id").value = product.id;
document.getElementById("prod-name").value = product.name;
document.getElementById("prod-price").value = product.price;
document.getElementById("prod-size").value = product.size || "100 ml";
document.getElementById("prod-category").value = product.category || "Woody";
document.getElementById("prod-points").value = product.points ?? "";
document.getElementById("prod-image").value = product.image || "";
document.getElementById("prod-notes").value = product.notes || "";
document.getElementById("admin-form-title").textContent = "Edit Product";
document.getElementById("admin-submit-btn").textContent = "Save Changes";
document.getElementById("admin-cancel-btn").style.display = "inline-flex";
document.getElementById("admin-product-form").scrollIntoView({ behavior: "smooth", block: "start" });
}
function deleteProduct(id) {
const products = getProducts();
const target = products.find(p => p.id === id);
if (!target) return;
if (!confirm(`Delete "${target.name}" from the catalog?`)) return;
saveProducts(products.filter(p => p.id !== id));
if (document.getElementById("prod-id")?.value === id) resetAdminForm();
renderAdminProducts();
showToast(`Deleted "${target.name}".`);
}
function resetProducts() {
if (!confirm("Reset the catalog back to the 6 default Louisa fragrances?")) return;
saveProducts(DEFAULT_PRODUCTS.slice());
resetAdminForm();
renderAdminProducts();
showToast("Catalog reset to defaults.");
}
function initAdminPage() {
const form = document.getElementById("admin-product-form");
if (!form) return;
renderAdminProducts();
form.addEventListener("submit", e => {
e.preventDefault();
const id = document.getElementById("prod-id").value.trim();
const name = document.getElementById("prod-name").value.trim();
const price = parseFloat(document.getElementById("prod-price").value);
const size = document.getElementById("prod-size").value.trim() || "100 ml";
const category = document.getElementById("prod-category").value;
const rawPts = document.getElementById("prod-points").value.trim();
const points = rawPts !== "" ? Math.max(0, parseInt(rawPts, 10)) : Math.max(1,
Math.round(price / 10));
const image = document.getElementById("prod-image").value.trim();
const notes = document.getElementById("prod-notes").value.trim();
const products = getProducts();
if (id) {
const idx = products.findIndex(p => p.id === id); if (idx !== -1) {
products[idx] = { ...products[idx], name, price, size, category, points, image, notes };
showToast(`Updated "${name}".`);
}
} else {
const swatches = [
"linear-gradient(135deg,#2b1d12,#7a552c)",
"linear-gradient(135deg,#6e2d3b,#c27885)",
"linear-gradient(135deg,#5e3a13,#c88b3a)",
"linear-gradient(135deg,#2e5948,#7ba887)",
"linear-gradient(135deg,#18181b,#4b3f54)"
];
products.push({
id: "p" + Date.now(),
name,
price,
size,
category,
points,
image,
notes,
swatch: swatches[products.length % swatches.length]
});
showToast(`Added "${name}" to catalog!`);
}
saveProducts(products);
resetAdminForm();
renderAdminProducts();
});
}
document.addEventListener("DOMContentLoaded", () => {
updateHeaderBadges();
renderCatalog("All");
initCatalogFilters();
renderLoyalty();
initReservationPage();
renderCheckout();
initCheckoutForm();
initAdminPage();
}