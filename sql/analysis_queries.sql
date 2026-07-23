-- This uses SQLite so the analysis is easy to reproduce.
-- The records are synthetic and do not contain employer, client, or customer information.
-- I organized the queries around the checks I would want before comparing model releases.

-- 1. Overall quality metrics
SELECT
    COUNT(*) AS evaluations,
    ROUND(AVG(pass_flag), 4) AS pass_rate,
    ROUND(AVG(hallucination_flag), 4) AS hallucination_rate,
    ROUND(AVG(CASE WHEN severity = 'Critical' THEN 1.0 ELSE 0 END), 4) AS critical_failure_rate,
    ROUND(AVG(review_seconds), 1) AS avg_review_seconds
FROM evaluations;

-- 2. Compare model versions
SELECT
    model_version,
    COUNT(*) AS evaluations,
    ROUND(AVG(pass_flag), 4) AS pass_rate,
    ROUND(AVG(hallucination_flag), 4) AS hallucination_rate,
    ROUND(AVG(instruction_score), 2) AS avg_instruction_score,
    ROUND(AVG(factual_score), 2) AS avg_factual_score
FROM evaluations
GROUP BY model_version
ORDER BY model_version;

-- 3. Quality by modality
SELECT
    modality,
    COUNT(*) AS evaluations,
    ROUND(AVG(pass_flag), 4) AS pass_rate,
    ROUND(AVG(hallucination_flag), 4) AS hallucination_rate,
    ROUND(AVG(review_seconds), 1) AS avg_review_seconds
FROM evaluations
GROUP BY modality
ORDER BY pass_rate DESC;

-- 4. Failure pattern ranking
SELECT
    failure_type,
    COUNT(*) AS failures,
    ROUND(1.0 * COUNT(*) / (SELECT COUNT(*) FROM evaluations), 4) AS share_of_all_evaluations
FROM evaluations
WHERE failure_type <> 'None'
GROUP BY failure_type
ORDER BY failures DESC;

-- 5. Critical failures requiring escalation
SELECT
    evaluation_id,
    evaluation_date,
    model_version,
    modality,
    task_type,
    failure_type,
    review_notes
FROM evaluations
WHERE severity = 'Critical'
ORDER BY evaluation_date DESC;

-- 6. Weekly quality trend
SELECT
    strftime('%Y-%W', evaluation_date) AS year_week,
    COUNT(*) AS evaluations,
    ROUND(AVG(pass_flag), 4) AS pass_rate,
    ROUND(AVG(hallucination_flag), 4) AS hallucination_rate
FROM evaluations
GROUP BY year_week
ORDER BY year_week;

-- 7. Reviewer consistency
SELECT
    reviewer,
    COUNT(*) AS evaluations,
    ROUND(AVG(pass_flag), 4) AS pass_rate_assigned,
    ROUND(AVG(review_seconds), 1) AS avg_review_seconds,
    ROUND(AVG(instruction_score), 2) AS avg_instruction_score
FROM evaluations
GROUP BY reviewer
ORDER BY reviewer;

-- 8. Highest-risk task combinations
SELECT
    modality,
    task_type,
    COUNT(*) AS evaluations,
    ROUND(AVG(pass_flag), 4) AS pass_rate,
    ROUND(AVG(CASE WHEN severity IN ('High','Critical') THEN 1.0 ELSE 0 END), 4) AS high_severity_rate
FROM evaluations
GROUP BY modality, task_type
HAVING COUNT(*) >= 15
ORDER BY high_severity_rate DESC, pass_rate ASC;
