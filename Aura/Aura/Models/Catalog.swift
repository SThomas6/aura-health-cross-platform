import Foundation

/// Static catalogs used in pickers (preset symptom names, context tags, etc.).
enum Catalog {
    static let presetSymptoms: [String] = [
        "Headache", "Migraine", "Nausea", "Fatigue", "Dizziness",
        "Joint pain", "Back pain", "Stomach ache", "Chest tightness",
        "Anxiety", "Insomnia", "Cough", "Sore throat", "Fever",
        "Rash", "Swelling", "Shortness of breath", "Other"
    ]

    static let contextTags: [String] = [
        "Stress", "Poor sleep", "Exercise", "Skipped meal",
        "Dehydration", "Alcohol", "Caffeine", "Travel", "Period",
        "Weather change", "Allergies", "Screen time"
    ]

    static let commonMedications: [String] = [
        "Paracetamol", "Ibuprofen", "Aspirin", "Naproxen",
        "Antihistamine", "None"
    ]
}
