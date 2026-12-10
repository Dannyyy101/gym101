# 0064: Accepting an invitation copies the template

- **Date:** 2026-12-10
- **Status:** Accepted
- **Replaces part of:** [0063](0063-training-planning-calendar.md) (the invited friend trains the owner's live template)

## Context

With [0063](0063-training-planning-calendar.md) an invited friend only saw the owner's template inside the invitation, with the owner's weights and repetitions.

## Decision

- **No sharing of templates.** Accepting an invitation copies the template to the friend's own templates, with no mark that it came from someone else. If an occurrence has its own template, that one is copied too. A copy that is missing when the training is started is made then.
- **Only once.** A copy stores `origin_id`, the template it was first copied from; copies of copies keep it. A user already has a template if one of theirs has that id or that `origin_id`. A deleted template doesn't count.
- **Values:** weights are 10 kg and repetitions 10. Sets, rest times, durations and distances are the owner's. As for every template, a workout starts with the values of the last time the exercise was done.
- The calendar entry still follows the owner's changes of date and repetition.

## Consequences

- The copy belongs to the friend: they can edit it, and it stays when the invitation or calendar entry is gone. Later changes of the owner's exercises don't reach it.
- Templates that two users created independently are not recognized as the same.
