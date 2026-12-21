use HospitalClinicalDB;

// 1. Create 'clinical_notes' collection with $jsonSchema validator allowing variable structure
db.createCollection("clinical_notes", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["visitId", "patientId", "diagnosis", "recordedAt"],
      properties: {
        visitId: {
          bsonType: "int",
          description: "SQL Server VisitID reference is required"
        },
        patientId: {
          bsonType: "int",
          description: "SQL Server PatientID reference is required"
        },
        diagnosis: {
          bsonType: "string",
          description: "Primary diagnosis string is required"
        },
        recordedAt: {
          bsonType: "date"
        }
      },
      additionalProperties: true // Enables flexible/variable clinical shapes (vitals, labPanels, imaging, etc.)
    }
  }
});

// 2. Insert documents with two distinct structural shapes
db.clinical_notes.insertMany([
  // Shape A: Cardiology Outpatient Note (includes vitals object and ECG summary)
  {
    visitId: NumberInt(5000),
    patientId: NumberInt(1000),
    diagnosis: "Hypertension Stage 1",
    vitals: {
      bpSystolic: 146,
      bpDiastolic: 92,
      heartRateBpm: 78,
      spo2Percent: 99
    },
    ecgFindings: "Normal sinus rhythm, no ST-T changes",
    doctorObservations: "Advised DASH diet, reduced sodium intake, and morning walk for 30 mins.",
    recordedAt: new Date("2026-12-03T10:45:00Z")
  },
  // Shape B: Neurology / Diagnostic Note (includes painScale, triggers array, and imaging referral)
  {
    visitId: NumberInt(5004),
    patientId: NumberInt(1004),
    diagnosis: "Chronic Migraine",
    painScale: NumberInt(8),
    triggers: ["screen glare", "sleep deprivation", "dehydration"],
    imagingReferral: {
      modality: "MRI Brain",
      contrastRequired: false,
      urgency: "Routine"
    },
    followUpDays: NumberInt(14),
    recordedAt: new Date("2026-12-18T16:20:00Z")
  }
]);

// 3. Query clinical notes by diagnosis (case-insensitive regex match)
db.clinical_notes.find(
  { diagnosis: { $regex: "Hypertension", $options: "i" } },
  { _id: 0 }
);
