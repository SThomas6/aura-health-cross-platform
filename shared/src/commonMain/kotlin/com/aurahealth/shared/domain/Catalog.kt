package com.aurahealth.shared.domain

/// Static catalogs used in pickers — preset symptom names, context tags,
/// common medications. Mirrored exactly between Android and iOS.
object Catalog {
    val presetSymptoms: List<String> = listOf(
        "Headache", "Migraine", "Nausea", "Fatigue", "Dizziness",
        "Joint pain", "Back pain", "Stomach ache", "Chest tightness",
        "Anxiety", "Insomnia", "Cough", "Sore throat", "Fever",
        "Rash", "Swelling", "Shortness of breath", "Other"
    )

    val contextTags: List<String> = listOf(
        "Stress", "Poor sleep", "Exercise", "Skipped meal",
        "Dehydration", "Alcohol", "Caffeine", "Travel", "Period",
        "Weather change", "Allergies", "Screen time"
    )

    val commonMedications: List<String> = listOf(
        "Paracetamol", "Ibuprofen", "Aspirin", "Naproxen",
        "Antihistamine", "None"
    )
}
