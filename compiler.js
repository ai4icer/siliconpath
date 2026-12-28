// SiliconPath path compiler: pure logic, shared by page and tests.
// compilePath(data, targetId, knownIds) -> {path, micro, microMinutes, skipped}
// path: concept nodes to learn, prerequisites first (topological order).
// known nodes are pruned with their subtrees; soft prereqs are kept but flagged.
function compilePath(data, targetId, knownIds) {
  const byId = {};
  data.nodes.forEach(n => { byId[n.id] = n; });
  if (!byId[targetId]) throw new Error("unknown target: " + targetId);
  const known = new Set(knownIds || []);
  const order = [];
  const state = {}; // 1 = visiting, 2 = done
  const softOnly = new Set();

  function visit(id, viaSoft) {
    if (known.has(id)) return;
    if (state[id] === 2) { if (!viaSoft) softOnly.delete(id); return; }
    if (state[id] === 1) throw new Error("cycle at " + id);
    state[id] = 1;
    if (viaSoft) softOnly.add(id);
    const prereqs = (byId[id].prereqs || []).slice()
      .sort((a, b) => (byId[a.id].stage - byId[b.id].stage));
    prereqs.forEach(p => visit(p.id, p.type === "soft"));
    state[id] = 2;
    order.push(id);
  }
  visit(targetId, false);

  const pathSet = new Set(order);
  const path = order.map(id => ({
    id: id,
    stage: byId[id].stage,
    title_en: byId[id].title_en,
    title_zh: byId[id].title_zh,
    status: byId[id].status,
    file: byId[id].file,
    optional: softOnly.has(id) && id !== targetId
  }));
  const micro = data.micro.filter(m => m.serves.some(s => pathSet.has(s)));
  const microMinutes = micro.reduce((sum, m) => sum + m.minutes, 0);
  // skipped = known nodes that would otherwise be on this path
  const all = compileAll(data, targetId);
  const skipped = all.filter(id => known.has(id));
  return { path: path, micro: micro, microMinutes: microMinutes, skipped: skipped };
}

function compileAll(data, targetId) {
  const byId = {};
  data.nodes.forEach(n => { byId[n.id] = n; });
  const seen = new Set();
  const order = [];
  (function visit(id) {
    if (seen.has(id)) return;
    seen.add(id);
    (byId[id].prereqs || []).forEach(p => visit(p.id));
    order.push(id);
  })(targetId);
  return order;
}

if (typeof module !== "undefined") {
  module.exports = { compilePath: compilePath, compileAll: compileAll };
}
