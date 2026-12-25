---
name: file-summary
description: Summarize a text file into 4-7 bullet points and save the summary.
version: 1.0.0
metadata:
  hermes:
    tags: [files, summarization]
    category: custom
---

# file-summary

## Steps
1. Use read_file to read the file path the user names.
2. If the file does not exist, say so and stop. Do not invent a summary.
3. Write a summary of 4 to 7 bullet points, based only on the file's content.
4. Save the summary to /kaggle/working/notes/<filename>.summary.md (create the folder if needed).
5. Reply with the bullets and the saved path.
