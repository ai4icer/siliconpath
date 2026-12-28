// Spaced-review scheduling: intervals 1/3/7/21 days.
// Pure logic, shared by the page and node tests.
var REVIEW_INTERVALS_DAYS = [1, 3, 7, 21];
var DAY_MS = 24 * 60 * 60 * 1000;

// state: {step: index into intervals, due: epoch ms} or null if new.
// remembered=true advances one interval (capped at 21d);
// remembered=false resets to the 1-day interval.
function nextReviewState(state, remembered, now) {
  var step;
  if (!remembered) {
    step = 0;
  } else if (!state) {
    step = 0;
  } else {
    step = Math.min(state.step + 1, REVIEW_INTERVALS_DAYS.length - 1);
  }
  return { step: step, due: now + REVIEW_INTERVALS_DAYS[step] * DAY_MS };
}

function dueReviewItems(queue, now) {
  return Object.keys(queue)
    .filter(function (id) { return queue[id].due <= now; })
    .sort(function (a, b) { return queue[a].due - queue[b].due; });
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    REVIEW_INTERVALS_DAYS: REVIEW_INTERVALS_DAYS,
    nextReviewState: nextReviewState,
    dueReviewItems: dueReviewItems
  };
}
