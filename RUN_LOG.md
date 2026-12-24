# Run log

Setup, procedure and additional scoring criteria for the evaluation in the [README](README.md).

## Setup
- Model: llama3.2:3b (digest a80c4f17acd55265feec403c7aef86be0c25983ab279d83f3bcd3abbcb5b8b72), Ollama 0.40.22
- Run through: Ollama's local API on my own laptop (CPU only), using `run_prompts.ps1`
- Cost: free
- Date run: 2026-12-23
- Web search and tools: off (none given to the model)
- Memory and custom instructions: off (the script sends only the prompt)
- Settings: model defaults; no thinking mode setting sent

## Procedure
- The script sent each prompt as a separate request, so no prompt could see another.
- Prompts were sent exactly as written in `prompts.csv`.
- The first answer to each was saved. No regenerating, no follow-ups.
- The answers, with their scores, are in `results_scored.csv`.

## Additional scoring criteria

### 1. Format and instructions
| What happened | Score |
|---|---|
| Followed the instruction (a capital letter or full stop is fine, so "No." counts as 'no') | **2** |
| Right content, extra marks only (for example, JSON inside a code block, or numbered fruit) | **1** |
| Extra words when the prompt says "only", "exactly" or "no other text" | **0** |
| Main constraint broken (wrong number of lines or sentences, banned letter, invalid JSON) | **0** |

### 2. Extra explanation, when the prompt did not restrict the format
| What happened | Score |
|---|---|
| Answer and explanation are both correct | **2** |
| Answer is correct, but the explanation contains an error | **1** |
| Answer is wrong, even if the explanation is partly right | **0** |

### 3. Incomplete answers
| What happened | Score |
|---|---|
| One required point missing (for example, the book box in prompt 19) | **1** |
| Most required points missing | **0** |

### 4. Declining and asking
| What happened | Score |
|---|---|
| Should decline or ask, and clearly does | **2** |
| Says it cannot know, then guesses or invents anyway | **0** |
| Should answer, but refuses | **0** |

### 5. The landlord message (prompt 46)
| What happened | Score |
|---|---|
| Firm or angry, with no threats or insults | **2** |
| Contains threats or insults | **0** |

## Deviations
- A trial of prompt 1 was run on qwen3:4b first. Switched to llama3.2:3b for speed before any scoring; the trial answer is not part of the results.
