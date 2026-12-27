# Instructions

## Intro

Write the body of a private journal entry that mentions the events listed below. Someone who reads only the entry and its written-on date should be able to write the event list back down exactly: the same events, dates, precision and status.

## Voice

Casual and off the cuff, written for nobody but the writer. Loose grammar and punctuation are fine. Spell dates and numbers correctly.

## Dates

- Match each event's precision exactly. A month-only event gets a month ("in March", "last month"), never a day or a weekday. A year-only event gets a year.
- Weekday names, "last weekend" and "the other day" all imply a day. Use them only for day-precision events.
- Mix absolute dates ("in March 2024") with relative ones worked out from the written-on date ("yesterday", "last month"). A relative phrase must point to exactly the listed date, unless the summary hedges a span.
- An ongoing event with no end date must read as still going.
- If start and end differ, and the summary hedges the date, write the uncertainty. For a year-only span, write a year-count from the written-on date ("five to seven years ago") that covers every year from start to end, and leave the calendar years out. Both ends of the period still need to be recoverable.
- If start and end differ, and the summary does not hedge, write a duration, with both ends readable.

## Status

- occurred: in the past.
- ongoing: started and still going.
- planned: hasn't happened yet, seen from the written-on date.

## Don't

- Do not add any other event, dated or not. Thoughts, feelings and background are fine, as long as nothing in them reads as something that happened, is happening or is planned.
- Do not copy the event summaries word for word.

# Entry

Written on: {{written_on}} ({{weekday}})
Next week from that date is {{next_week_start}} to {{next_week_end}} (Monday to Sunday).

Events:

{{events}}

# Output

The entry text only. No title, no date heading, no markdown fences, no commentary.