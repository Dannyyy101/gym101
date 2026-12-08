extension TemplateSetValue {
    /// The template set with the values of a set done before; the rest stays the template's.
    func withValues(of previous: WorkoutSetValue) -> TemplateSetValue {
        var set = self
        set.reps = previous.reps
        set.weightKg = previous.weightKg
        set.durationSeconds = previous.durationSeconds
        set.distanceMeters = previous.distanceMeters
        return set
    }
}
