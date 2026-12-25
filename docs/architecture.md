# Architecture: Hermes Agent in this project

This note describes how the pieces fit together. Items marked **(verified)** were observed in our tests. Items marked **(to verify)** come from the Hermes docs or the brief and still need a test run.

## 1. Overall layout

```
 Hermes 4 14B model (GGUF, llama.cpp, 2 x T4 GPUs)
        |  OpenAI-compatible API  http://127.0.0.1:8080/v1   (verified)
        v
 Hermes Agent  (config: ~/.hermes/config.yaml, secrets: ~/.hermes/.env)   (verified: config path)
        |-- Skills   ~/.hermes/skills/custom/<name>/SKILL.md                (verified)
        |-- Tools    terminal, file read, etc. the agent calls during a task (verified: used in tests)
        |-- Memory   facts kept across sessions                             (to verify)
        v
 Task execution: one-shot runs with `hermes chat -q ... --oneshot`        (verified)
        |
        v
 Automation script calls the agent once per city, writes a Markdown report (verified)
```

## 2. Model layer
- The model is a separate program. Hermes Agent does not run it. We serve the model with llama.cpp and connect Hermes Agent to it by setting the provider to `custom` and the base URL to the local API (verified).
- The model's answers are the only "intelligence" in the loop. The agent decides which tool to call based on what the model returns, so a weak model can produce repeated or wrong tool calls (verified: the model repeated a command three times).

## 3. Skills
- A skill is a folder with a `SKILL.md` file. The file has a short header (name, description, version, tags) and plain-language steps for the model to follow (verified).
- The agent loads a skill when it is named, for example with `-s file-summary` (verified).
- Our skills:
  - `file-summary`: reads a file with the agent's file tool and saves a 4-7 bullet summary (verified).
  - `weather-report`: calls `fetch_weather.sh`, which runs `curl` against the Open-Meteo API (verified).
- Lesson: when the model was asked to build the URL inside a command, it made mistakes. Moving the URL into a script fixed this (verified). Keep skill steps specific and put fragile parts in scripts.

## 4. Tools
- Tools are actions the agent can take, such as reading a file or running a shell command (verified in tests).
- Tool use is limited by `--max-turns`. Lower values stop runaway loops but can cut off a useful answer (verified).
- (to verify) The full list of tools the agent has, from the memory and tools test.

## 5. Memory
- (to verify) How memory is stored, what the agent saves on its own, and whether a fact survives a new session. The memory test in the brief covers this. Record the exact steps and output in `docs/test-log.md`.

## 6. Task execution and the automation
- A task runs as one request: the prompt, the chosen skill, and a turn limit (verified).
- The automation script (`scripts/weather_automation.sh`) runs the same request for each city and writes one report file per day (verified).
- The script does not filter extra text from the model, so the report can contain commentary (verified).

## 7. Limits of this design
- The model runs only while the Kaggle session is alive. The API is not reachable from outside Kaggle (verified).
- Speed is about 25 tokens/s (verified in a short test). This is fine for one-line answers but slow for long sessions.
- Answer quality with the 64K context (YaRN scaling) has not been measured (open question).
