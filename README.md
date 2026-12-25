# Hermes Agent: Custom Skills, API, and Automation

This project runs Hermes 4 14B on Kaggle's free 2 x Tesla T4 GPUs, serves it through an OpenAI-compatible API, and connects Hermes Agent to it. It includes two custom skills and one automation.

## Status
- The skill and script files in this repo were recreated from the original working versions and the test notes. They have not been re-run since recreation.
- Test results below come from the original Kaggle session.
- The Kaggle session was lost before the final files were saved, so the live server must be started again to reproduce the demo.

## What was built
- **Model server:** Hermes 4 14B (Q4_K_M GGUF, community quantization by gabriellarson), served by llama.cpp with CUDA on both T4 GPUs.
- **Agent:** Hermes Agent v1.0.8, pointed at the local API (provider `custom`, base URL `http://127.0.0.1:8080/v1`).
- **Skill 1, `file-summary`:** reads a text file and saves a 4-7 bullet summary.
- **Skill 2, `weather-report`:** calls the Open-Meteo API (no key needed) through `fetch_weather.sh` and reports temperature, wind, and humidity.
- **Automation, `weather_automation.sh`:** fetches weather for three cities, asks the model for one line of advice per city, and writes one daily Markdown report.

## Setup (Kaggle)
1. Create a notebook, set the accelerator to GPU T4 x2, and turn Internet on.
2. Download `gabriellarson/Hermes-4-14B-GGUF`, file `Hermes-4-14B-Q4_K_M.gguf` (about 8.4 GiB), into `/kaggle/working/models/`.
3. Build llama.cpp with CUDA for compute capability 75 (T4). The build needed `-DCMAKE_LIBRARY_PATH=/usr/local/nvidia/lib64` so CMake could find the driver library.
4. Start the server with a 64K context:
   `./build/bin/llama-server -m <model> -ngl 99 --host 127.0.0.1 --port 8080 -c 65536 --parallel 1 --rope-scaling yarn --rope-scale 1.6 --yarn-orig-ctx 40960 --jinja`
5. Install Hermes Agent with the official installer (check the current flags at hermesagent.com before running).
6. Set `model.provider: custom` and `model.base_url: http://127.0.0.1:8080/v1` in `~/.hermes/config.yaml`.
7. Copy `skills/` into `~/.hermes/skills/custom/` and run `scripts/weather_automation.sh`.

## Testing the skills
```bash
curl -s http://127.0.0.1:8080/health; echo
hermes chat -q "Summarize the file /kaggle/working/test-doc.txt" -s file-summary --oneshot -Q --max-turns 8 --provider custom --base-url http://127.0.0.1:8080/v1 -m hermes-4-14b
hermes chat -q "Weather for latitude 52.52, longitude 13.41" -s weather-report --oneshot -Q --max-turns 4 --provider custom --base-url http://127.0.0.1:8080/v1 -m hermes-4-14b
hermes chat -q "Summarize the file /kaggle/working/does-not-exist.txt" -s file-summary --oneshot -Q --max-turns 8 --provider custom --base-url http://127.0.0.1:8080/v1 -m hermes-4-14b
```
The third command is the failure test: the agent should report that the file is missing and not invent a summary.

## Test results (original Kaggle session)
- **Health check:** the server returned `{"status":"ok"}`.
- **Inference:** about 25 tokens/s generation in a short test.
- **Agent test:** `hermes chat -q ... --oneshot` answered through the local API with exit code 0.
- **file-summary:** produced a correct 4-bullet summary and saved it to `/kaggle/working/notes/`.
- **weather-report:** the first attempt failed because the model wrote the URL into a shell command incorrectly. Moving the URL into `fetch_weather.sh` fixed it.
- **Automation:** produced a report with advice for Berlin, London, and Tokyo.

## Limitations found
- **Repeated tool calls:** in one test the model ran the same command three times. Limiting `--max-turns` and writing specific skill steps reduced this.
- **Extra text:** the model sometimes adds commentary around its answer, for example a `<change>` block in the automation output. The scripts do not filter this.
- **Context:** the model was trained for 40,960 tokens. The 65,536 setting uses YaRN scaling, which the server accepted. Answer quality at long lengths has not been measured.
- **Speed:** about 25 tokens/s is enough for this demo but slow for long agent sessions.
- **Kaggle limits:** sessions end, and the server and agent stop with them. Files in `/kaggle/working` are kept only if a version is saved.
- **Remote access:** the API is not exposed outside Kaggle. Kaggle's Acceptable Use Policy does not clearly allow tunnels, so none was set up.

## Files
- `skills/file-summary/SKILL.md`
- `skills/weather-report/SKILL.md` and `fetch_weather.sh`
- `scripts/weather_automation.sh`
- `notes-examples/`: reserved for sample outputs and the server log (add these from the original run if you still have them)
