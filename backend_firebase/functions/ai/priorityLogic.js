/**
 * Core AI logic for calculating emergency priority scores.
 * @param {string} condition - The patient's reported emergency condition.
 * @param {number} age - Patient age.
 * @returns {number} Score from 0 to 100.
 */
function calculatePriority(condition, age) {
    let score = 50;
    const criticalKeywords = ['cardiac', 'unconscious', 'arrest', 'stroke', 'bleeding', 'accident', 'trauma'];
    
    const conditionLower = condition.toLowerCase();
    
    criticalKeywords.forEach(word => {
        if (conditionLower.includes(word)) score += 25;
    });

    if (age > 65 || age < 5) score += 15;

    return Math.min(score, 100);
}

module.exports = { calculatePriority };
