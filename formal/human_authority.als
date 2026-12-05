/*
ERFlow: Human authority over triage priority

Requirement: FR-007 says that ERFlow must not automatically assign
the final triage priority.

Related acceptance criterion: AC-009 says that displaying an urgency
recommendation does not automatically assign the final priority.

Model assumptions:
1. Each display event represents one encounter's recommendation display.
2. The event has a before state and an after state.
3. Displaying the recommendation leaves the encounter's existing
   final priority unchanged. This is our interpretation for this
   particular event; spec.md does not state it in these exact words.
4. Start and end are integer time slots used to describe the display
   event. The interval is half-open: [start, end). The specification
   does not define these times or require a display duration.
*/

// Domain Model: A recommendation and final priority relate to an encounter.
sig PatientEncounter {}

// Domain Model: TriagePriority is the final clinician-selected priority.
sig TriagePriority {}

// AC-009: Model an event in which a recommendation is displayed.
sig RecommendationDisplay {
    // AC-009: The display concerns a patient encounter.
    encounter: one PatientEncounter,

    // Modeling assumption: The display has an integer start time.
    start: one Int,

    // Modeling assumption: The display has an integer end time.
    end: one Int,

    // FR-007: The encounter may have a final priority before display.
    priorityBefore: lone TriagePriority,

    // FR-007: The encounter may have a final priority after display.
    priorityAfter: lone TriagePriority
}

// AC-009 and assumption 3: Displaying a recommendation does not
// change the encounter's final priority.
pred safeDisplay[d: RecommendationDisplay] {
    // Modeling assumption: The half-open interval has positive length.
    d.start < d.end

    // FR-007 and AC-009: Display does not assign or change the priority.
    d.priorityAfter = d.priorityBefore
}

// FR-007 and AC-009: Every modeled recommendation display must
// follow the safe display rule.
fact DisplaysAreSafe {
    all d: RecommendationDisplay | safeDisplay[d]
}

// FR-007 and AC-009: Displaying a recommendation cannot create a
// final priority when the encounter did not already have one.
assert NoAutomaticPriorityAssignment {
    all d: RecommendationDisplay |
        no d.priorityBefore implies no d.priorityAfter
}

// AC-009: Show an example of a safe display with no final priority.
run {
    some d: RecommendationDisplay |
        safeDisplay[d] and no d.priorityBefore
} for 3 but 4 Int

// FR-007 and AC-009: Search for a counterexample within this scope.
check NoAutomaticPriorityAssignment for 3 but 4 Int

// Modeling assumption: Show a display where an existing final
// priority remains unchanged.
run {
    some d: RecommendationDisplay |
        some d.priorityBefore and
        d.priorityAfter = d.priorityBefore
} for 3 but 4 Int