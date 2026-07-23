# AI evaluation quality analysis

## Why I made this

My recent contract work has involved reviewing AI outputs, following detailed rubrics, finding failure cases, and documenting why a response passed or failed. I wanted a portfolio project that showed that experience without copying any confidential prompts, client material, or internal data.

I created a synthetic set of 1,200 evaluation records across text, image, audio, and multi-step workflow tasks. I then used SQL and an Excel dashboard to look for quality changes between model versions.

## What I measured

I focused on measures that would be useful to a QA lead:

- pass rate
- hallucination rate
- critical-failure rate
- review time
- failure category
- model version
- modality
- weekly quality trend

## What is in the folder

- `dashboard/AI_Evaluation_Quality_Dashboard.xlsx` - the main dashboard
- `data/ai_evaluation_records.csv` - the synthetic evaluation records
- `database/ai_evaluation_quality.db` - the SQLite database
- `sql/analysis_queries.sql` - the queries used for the analysis

## What I found in the sample

The overall pass rate is 70.2%, the hallucination rate is 7.2%, and 2.6% of evaluations are marked critical.

Model 1.2 has the strongest pass rate at 74.2%. Workflow tasks are the weakest group at 65.2%. The most common failure is instruction non-compliance.

The model comparison is useful, but I would not approve a release from the overall pass rate alone. I would also review the critical failures, check whether the test mix changed between versions, and make sure reviewers were applying the rubric consistently.

## What I would recommend

1. Increase sampling for workflow and audio tasks.
2. Keep high and critical failures in a separate escalation queue.
3. Compare model versions using the same task mix whenever possible.
4. Review examples behind the largest failure categories instead of relying only on totals.
5. Check reviewer agreement before treating small score differences as meaningful.

## What I would add next

I would add a second-review field so I could calculate reviewer agreement, a release decision field, and a defect-reopen field for failures that returned after a fix.

## Note about the data

Everything in this project is synthetic and anonymized. It does not contain employer data, customer data, internal prompts, or proprietary evaluation material.
