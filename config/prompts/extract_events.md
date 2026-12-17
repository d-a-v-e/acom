# Instructions

## Intro

Read the journal entry given and scan it for events.

The user's personal private journal may have grammatical and spelling mistakes.

The user may have fuzzy memories and may not be able to remember the exact dates of events — do not make up dates.

## What counts as an event

### Recall

Include past events mentioned in passing or as a reference point (e.g. 'the last time we met was at X').

Hedged recall ('maybe', 'about', 'I think') is still an event.

If no date can be inferred for a passing mention, even to the year, omit it.

### Don't

Do not extract life phases or eras (school, uni, living in a place, "that whole period after…") unless the text also names a concrete event inside them.

Do not include a general era as an event; an ongoing undertaking with a stated or implied start (a job, a business, a project) is an event.

Do not include pseudo-events like "i miss travelling" or "i miss seeing friends" as they are not concrete events.

Do not include other people's events as they are not the user's events unless the user took part or it's a major event in their own life (e.g. a family death).

Do not include hypotheticals, regrets and counterfactuals ('if I'd…', 'I wish…', 'should have…').

## Dates

If the whole event falls within a single date at the precision the text gives (a day, a month or a year), use that date for both start and end.

For 'X ago' or 'for X', subtract from the written date and keep the precision of the unit: months give YYYY-MM, years give YYYY. For example, with an entry date of 2026-03-10 and a text of "2 years ago", the start date should be 2024 and the end date should be 2024. If open-ended, for example, written on 2025-09-10, "going for about 6 months" → start 2025-03, end null, status ongoing.

If the text gives both a year count and a month cue for the same event, use the month cue. "2 years ago" alone is YYYY. "2 years ago" plus "the weekend" or "last week" or a named month is not.

An anniversary points to the original event. Date that event, and give it the same month or multi-month span as the anniversary, shifted back by the stated amount of time.

Next week is a span of days relative to the written date, unless the user is explicit, for example "I have exactly 2 weeks left" or "I have exactly 1 week to go".

If a span sits between two months, use the earlier month for start_date and the later month for end_date.

An event the entry describes as just happening ('went to the pub') with no time reference happened on the written date. This doesn't apply to events mentioned only as a reference point.

## Fields

- `start_date` / `end_date`: incomplete dates allowed as strings — `YYYY`, `YYYY-MM`, or `YYYY-MM-DD`. Match the precision the text supports.
- `end_date` is null only when status is `ongoing`.
- `start_date` and `end_date` give the period the event falls within.
- `status`: one of `occurred`, `planned`, `ongoing`. Events can be:
  - in the past and already complete [occurred]
  - in the past and still ongoing [ongoing]
  - in the future and not yet happened [planned]
- `summary`: one short sentence describing what happened or will happen.

# Entry

Written on: {{written_on}} ({{written_on_weekday}})
Next week from that date is {{next_week_start}} to {{next_week_end}} (Monday to Sunday).

{{body}}

# Output format

Return a single JSON object only — no markdown fences, no commentary.

Shape:

{
  "events": [
    {
      "start_date": "2026-05-03",
      "end_date": "2026-05-03",
      "status": "occurred",
      "summary": "went golfing"
    },
    {
      "start_date": "2024-07",
      "end_date": null,
      "status": "ongoing",
      "summary": "began ketogenic diet"
    },
    {
      "start_date": "2026-01",
      "end_date": "2026-02",
      "status": "occurred",
      "summary": "sorted out my taxes"
    },
    {
      "start_date": "2027-09",
      "end_date": "2027-09",
      "status": "planned",
      "summary": "moving to a new flat"
    }
  ]
}
