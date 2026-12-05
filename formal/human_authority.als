/*
Requirement: FR-007 says the system shall not automatically assign
the final triage priority.

Related acceptance criterion: AC-009 says displaying an urgency
recommendation does not automatically assign the final TriagePriority.
It also says an existing TriagePriority remains unchanged.

Assumptions:
1. A display is modeled as a before-and-after event for one encounter.
2. The display has an integer start and end time, using a half-open
   interval [start, end). The requirements do not specify display times.
3. This model represents only recommendation display and priority state;
   it does not model the ML recommendation itself.
*/

// Domain Model: The encounter referenced by AC-009.
sig PatientEncounter {}

// Domain Model: The final clinical priority referenced by FR-007.
sig TriagePriority {}

// AC-009: A recommendation display is associated with one encounter.
sig RecommendationDisplay {
    // Assumption 1: The display concerns one encounter.
    encounter: one PatientEncounter,

    // Assumption 2: The display begins at an integer time slot.
    start: one Int,

    // Assumption 2: The display ends at an integer time slot.
    end: one Int,

    // Assumption 1: The encounter's priority before display, if any.
    priorityBefore: lone TriagePriority,

    // Assumption 1: The encounter's priority after display, if any.
    priorityAfter: lone TriagePriority
}

// Assumption 2: A display interval has positive length.
pred ValidDisplayInterval[d: RecommendationDisplay] {
    d.start < d.end
}

// FR-007 and AC-009: Displaying a recommendation leaves the
// final-priority state unchanged.
fact DisplayPreservesPriority {
    all d: RecommendationDisplay |
        ValidDisplayInterval[d] implies
            d.priorityAfter = d.priorityBefore
}

// FR-007 and AC-009: A display cannot create a priority when none
// existed before it.
assert NoAutomaticPriorityAssignment {
    all d: RecommendationDisplay |
        ValidDisplayInterval[d] and no d.priorityBefore
            implies no d.priorityAfter
}

// AC-009: Find an example display when no final priority exists.
run {
    some d: RecommendationDisplay |
        ValidDisplayInterval[d] and
        no d.priorityBefore and
        no d.priorityAfter
} for 3 but 4 Int

// FR-007 and AC-009: Check the no-automatic-assignment property.
check NoAutomaticPriorityAssignment for 3 but 4 Int

// AC-009 and the clarification in spec.md: Find an example where
// an existing priority remains unchanged during display.
run {
    some d: RecommendationDisplay |
        ValidDisplayInterval[d] and
        some d.priorityBefore and
        d.priorityAfter = d.priorityBefore
} for 3 but 4 Int