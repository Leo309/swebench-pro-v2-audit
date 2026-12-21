# Leaderboard impact of removing flagged tasks

Source: the 14 submissions under `evaluation/multilingual` in SWE-bench/experiments (all mini-SWE-agent, single attempt). Scores are percent resolved; a task missing from a submission counts as unresolved. "Removed" drops the tasks from numerator and denominator.

## Removing all 27 flagged (27 tasks, 273 left)

| model | tasks submitted | score on 300 | rank | resolved in removed set | score after | change | rank after |
|---|---|---|---|---|---|---|---|
| Gemini 3 Flash | 300 | 72.7 | 1 | 4/27 | 78.4 | +5.7 | 1 |
| Claude 4.6 Opus | 300 | 72.0 | 2 | 7/27 | 76.6 | +4.6 | 2 |
| Claude 4.5 Opus | 300 | 70.7 | 3 | 5/27 | 75.8 | +5.2 | 3 |
| GLM 5 | 300 | 69.7 | 4 | 3/27 | 75.5 | +5.8 | 4 |
| Gemini 3 Pro | 300 | 68.7 | 5 | 4/27 | 74.0 | +5.3 | 5 |
| MiniMax M2.5 | 297 | 67.7 | 6 | 2/27 | 73.6 | +6.0 | 6 |
| Kimi K2.5 | 300 | 67.3 | 7 | 1/27 | 73.6 | +6.3 | 6 |
| Claude 4.5 Sonnet | 300 | 67.0 | 8 | 3/27 | 72.5 | +5.5 | 8 |
| Gemini 3.5 Flash | 264 | 67.0 | 8 | 3/27 | 72.5 | +5.5 | 8 |
| GPT 5.2 (high) | 300 | 66.7 | 10 | 3/27 | 72.2 | +5.5 | 10 |
| GPT 5.2 Codex | 300 | 66.3 | 11 | 2/27 | 72.2 | +5.8 | 10 |
| Claude 4.5 Haiku | 300 | 64.7 | 12 | 3/27 | 70.0 | +5.3 | 12 |
| DeepSeek V3.2 | 300 | 59.0 | 13 | 5/27 | 63.0 | +4.0 | 13 |
| GPT 5 mini | 300 | 39.7 | 14 | 0/27 | 43.6 | +3.9 | 14 |

Change in score: min +3.9, max +6.3, mean +5.3 points; spread between models 2.4. Pairs of models whose order flips: 0 of 91. Models whose rank changes: Kimi K2.5, GPT 5.2 Codex.

## Removing 23 confirmed by a second model (23 tasks, 277 left)

| model | tasks submitted | score on 300 | rank | resolved in removed set | score after | change | rank after |
|---|---|---|---|---|---|---|---|
| Gemini 3 Flash | 300 | 72.7 | 1 | 3/23 | 77.6 | +5.0 | 1 |
| Claude 4.6 Opus | 300 | 72.0 | 2 | 5/23 | 76.2 | +4.2 | 2 |
| Claude 4.5 Opus | 300 | 70.7 | 3 | 5/23 | 74.7 | +4.1 | 3 |
| GLM 5 | 300 | 69.7 | 4 | 3/23 | 74.4 | +4.7 | 4 |
| Gemini 3 Pro | 300 | 68.7 | 5 | 3/23 | 73.3 | +4.6 | 5 |
| MiniMax M2.5 | 297 | 67.7 | 6 | 2/23 | 72.6 | +4.9 | 6 |
| Kimi K2.5 | 300 | 67.3 | 7 | 1/23 | 72.6 | +5.2 | 6 |
| Claude 4.5 Sonnet | 300 | 67.0 | 8 | 3/23 | 71.5 | +4.5 | 8 |
| Gemini 3.5 Flash | 264 | 67.0 | 8 | 3/23 | 71.5 | +4.5 | 8 |
| GPT 5.2 (high) | 300 | 66.7 | 10 | 2/23 | 71.5 | +4.8 | 8 |
| GPT 5.2 Codex | 300 | 66.3 | 11 | 2/23 | 71.1 | +4.8 | 11 |
| Claude 4.5 Haiku | 300 | 64.7 | 12 | 3/23 | 69.0 | +4.3 | 12 |
| DeepSeek V3.2 | 300 | 59.0 | 13 | 5/23 | 62.1 | +3.1 | 13 |
| GPT 5 mini | 300 | 39.7 | 14 | 0/23 | 43.0 | +3.3 | 14 |

Change in score: min +3.1, max +5.2, mean +4.4 points; spread between models 2.1. Pairs of models whose order flips: 0 of 91. Models whose rank changes: GPT 5.2 (high), Kimi K2.5.

## Removing 12 firm (12 tasks, 288 left)

| model | tasks submitted | score on 300 | rank | resolved in removed set | score after | change | rank after |
|---|---|---|---|---|---|---|---|
| Gemini 3 Flash | 300 | 72.7 | 1 | 3/12 | 74.7 | +2.0 | 1 |
| Claude 4.6 Opus | 300 | 72.0 | 2 | 4/12 | 73.6 | +1.6 | 2 |
| Claude 4.5 Opus | 300 | 70.7 | 3 | 3/12 | 72.6 | +1.9 | 3 |
| GLM 5 | 300 | 69.7 | 4 | 1/12 | 72.2 | +2.6 | 4 |
| Gemini 3 Pro | 300 | 68.7 | 5 | 2/12 | 70.8 | +2.2 | 5 |
| MiniMax M2.5 | 297 | 67.7 | 6 | 1/12 | 70.1 | +2.5 | 6 |
| Kimi K2.5 | 300 | 67.3 | 7 | 1/12 | 69.8 | +2.5 | 7 |
| Claude 4.5 Sonnet | 300 | 67.0 | 8 | 1/12 | 69.4 | +2.4 | 8 |
| Gemini 3.5 Flash | 264 | 67.0 | 8 | 2/12 | 69.1 | +2.1 | 9 |
| GPT 5.2 (high) | 300 | 66.7 | 10 | 1/12 | 69.1 | +2.4 | 9 |
| GPT 5.2 Codex | 300 | 66.3 | 11 | 1/12 | 68.8 | +2.4 | 11 |
| Claude 4.5 Haiku | 300 | 64.7 | 12 | 1/12 | 67.0 | +2.3 | 12 |
| DeepSeek V3.2 | 300 | 59.0 | 13 | 2/12 | 60.8 | +1.8 | 13 |
| GPT 5 mini | 300 | 39.7 | 14 | 0/12 | 41.3 | +1.7 | 14 |

Change in score: min +1.6, max +2.6, mean +2.2 points; spread between models 0.9. Pairs of models whose order flips: 0 of 91. Models whose rank changes: GPT 5.2 (high), Gemini 3.5 Flash.

## Removing 9 agreed by a second model (9 tasks, 291 left)

| model | tasks submitted | score on 300 | rank | resolved in removed set | score after | change | rank after |
|---|---|---|---|---|---|---|---|
| Gemini 3 Flash | 300 | 72.7 | 1 | 3/9 | 73.9 | +1.2 | 1 |
| Claude 4.6 Opus | 300 | 72.0 | 2 | 3/9 | 73.2 | +1.2 | 2 |
| Claude 4.5 Opus | 300 | 70.7 | 3 | 3/9 | 71.8 | +1.2 | 3 |
| GLM 5 | 300 | 69.7 | 4 | 1/9 | 71.5 | +1.8 | 4 |
| Gemini 3 Pro | 300 | 68.7 | 5 | 2/9 | 70.1 | +1.4 | 5 |
| MiniMax M2.5 | 297 | 67.7 | 6 | 1/9 | 69.4 | +1.7 | 6 |
| Kimi K2.5 | 300 | 67.3 | 7 | 1/9 | 69.1 | +1.7 | 7 |
| Claude 4.5 Sonnet | 300 | 67.0 | 8 | 1/9 | 68.7 | +1.7 | 8 |
| Gemini 3.5 Flash | 264 | 67.0 | 8 | 2/9 | 68.4 | +1.4 | 9 |
| GPT 5.2 (high) | 300 | 66.7 | 10 | 1/9 | 68.4 | +1.7 | 9 |
| GPT 5.2 Codex | 300 | 66.3 | 11 | 1/9 | 68.0 | +1.7 | 11 |
| Claude 4.5 Haiku | 300 | 64.7 | 12 | 1/9 | 66.3 | +1.7 | 12 |
| DeepSeek V3.2 | 300 | 59.0 | 13 | 2/9 | 60.1 | +1.1 | 13 |
| GPT 5 mini | 300 | 39.7 | 14 | 0/9 | 40.9 | +1.2 | 14 |

Change in score: min +1.1, max +1.8, mean +1.5 points; spread between models 0.7. Pairs of models whose order flips: 0 of 91. Models whose rank changes: GPT 5.2 (high), Gemini 3.5 Flash.

## Removing 3 of kind A only (3 tasks, 297 left)

| model | tasks submitted | score on 300 | rank | resolved in removed set | score after | change | rank after |
|---|---|---|---|---|---|---|---|
| Gemini 3 Flash | 300 | 72.7 | 1 | 0/3 | 73.4 | +0.7 | 1 |
| Claude 4.6 Opus | 300 | 72.0 | 2 | 0/3 | 72.7 | +0.7 | 2 |
| Claude 4.5 Opus | 300 | 70.7 | 3 | 0/3 | 71.4 | +0.7 | 3 |
| GLM 5 | 300 | 69.7 | 4 | 0/3 | 70.4 | +0.7 | 4 |
| Gemini 3 Pro | 300 | 68.7 | 5 | 0/3 | 69.4 | +0.7 | 5 |
| MiniMax M2.5 | 297 | 67.7 | 6 | 0/3 | 68.4 | +0.7 | 6 |
| Kimi K2.5 | 300 | 67.3 | 7 | 0/3 | 68.0 | +0.7 | 7 |
| Claude 4.5 Sonnet | 300 | 67.0 | 8 | 0/3 | 67.7 | +0.7 | 8 |
| Gemini 3.5 Flash | 264 | 67.0 | 8 | 0/3 | 67.7 | +0.7 | 8 |
| GPT 5.2 (high) | 300 | 66.7 | 10 | 0/3 | 67.3 | +0.7 | 10 |
| GPT 5.2 Codex | 300 | 66.3 | 11 | 0/3 | 67.0 | +0.7 | 11 |
| Claude 4.5 Haiku | 300 | 64.7 | 12 | 0/3 | 65.3 | +0.7 | 12 |
| DeepSeek V3.2 | 300 | 59.0 | 13 | 0/3 | 59.6 | +0.6 | 13 |
| GPT 5 mini | 300 | 39.7 | 14 | 0/3 | 40.1 | +0.4 | 14 |

Change in score: min +0.4, max +0.7, mean +0.7 points; spread between models 0.3. Pairs of models whose order flips: 0 of 91. Models whose rank changes: none.

## Scale

For comparison, the binomial standard error of a single score near 73% on 300 tasks is about 2.6 points, before any run-to-run variance of the agent.
