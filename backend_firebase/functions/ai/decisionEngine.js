/**
 * Logic to decide if an emergency should be auto-accepted.
 * @param {number} priorityScore - The AI-calculated priority score.
 * @param {number} availableICU - Current free ICU beds.
 * @returns {boolean}
 */
function makeDecision(priorityScore, availableICU) {
    // If critical and we have a bed, auto-accept.
    if (priorityScore >= 85 && availableICU > 0) return true;
    
    // If high priority and we have plenty of space, auto-accept.
    if (priorityScore >= 70 && availableICU > 3) return true;

    return false;
}

module.exports = { makeDecision };
