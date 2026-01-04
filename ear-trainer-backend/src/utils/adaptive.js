function weightedPick(items) {
  const total = items.reduce((s, it) => s + it.weight, 0);
  let r = Math.random() * total;
  for (const it of items) {
    r -= it.weight;
    if (r <= 0) return it.category;
  }
  return items[items.length - 1]?.category;
}
function computeWeights(skillsRows) {
  return skillsRows.map(r => ({
    category: r.category,
    weight: Math.max(0.05, 1 - Number(r.rating || 0.5))
  }));
}
function updateRating(oldRating, outcome) {
  const o = outcome ? 1 : 0;
  const r = Number(oldRating ?? 0.5);
  return 0.8 * r + 0.2 * o;
}
module.exports = { weightedPick, computeWeights, updateRating };
