const functions = require('firebase-functions');
const admin = require('firebase-admin');
const { calculatePriority } = require('./ai/priorityLogic');
const { makeDecision } = require('./ai/decisionEngine');

admin.initializeApp();

/**
 * Triggered when a new emergency is created by a patient.
 * Automatically calculates priority and attempts auto-acceptance.
 */
exports.onEmergencyCreated = functions.firestore
    .document('emergencies/{emergencyId}')
    .onCreate(async (snap, context) => {
        const data = snap.data();
        const emergencyId = context.params.emergencyId;

        // 1. Run AI Priority Logic
        const aiScore = calculatePriority(data.condition, data.patientAge);
        
        // 2. Run Decision Engine for Auto-Acceptance
        const hospitalResources = await admin.firestore().doc(`hospitals/${data.hospitalId}`).get();
        const availableICU = hospitalResources.data().availableICU;
        
        const autoAccepted = makeDecision(aiScore, availableICU);

        // 3. Update the document with AI insights
        return snap.ref.update({
            aiPriorityScore: aiScore,
            status: autoAccepted ? 'accepted' : 'pending',
            aiInsight: `AI prioritized this case with a score of ${aiScore}. ${autoAccepted ? 'Auto-accepted based on resource availability.' : 'Awaiting manual staff review.'}`,
            updatedAt: admin.firestore.FieldValue.serverTimestamp()
        });
    });

/**
 * Triggered when a patient is admitted. 
 * Decrements ICU count.
 */
exports.onPatientAdmitted = functions.firestore
    .document('emergencies/{emergencyId}')
    .onUpdate(async (change, context) => {
        const newData = change.after.data();
        const oldData = change.before.data();

        if (newData.status === 'admitted' && oldData.status !== 'admitted') {
            const hospitalRef = admin.firestore().doc(`hospitals/${newData.hospitalId}`);
            return admin.firestore().runTransaction(async (transaction) => {
                const doc = await transaction.get(hospitalRef);
                const currentICU = doc.data().availableICU;
                transaction.update(hospitalRef, { availableICU: currentICU - 1 });
            });
        }
        return null;
    });
