# Prompts

This folder is a prompt engineering workspace. Each file stores a structured prompt that was used to ask Claude to build or modify a feature in the app. The workflow is: 
1. Describe a feature
2. Fill out a prompt file from the template
3. Send the prompt to Claude
4. Record what needed manual fixing.

## Folder Structure

```
prompts/
  README.md          — this file
  template.md        — master template for new prompt files
  features/          — one .md file per feature or fix
```

## Template Structure

Each file in `features/` follows this format:

```
# [Feature Name]

**Date:** YYYY-MM-DD
**Model:** Claude Sonnet 4.6
**Files to generate:** list of file paths Claude should create or modify

## App Context    — standing app description + feature-specific details
## Data Model     — relevant Dart model classes
## Firestore Path — Firestore collection/document paths used
## Prompt         — the full prompt sent to Claude
## Follow-up Prompts  — any clarifications sent after the initial prompt
## What needed manual fixing  — notes on edits made after Claude's output
```

## How to Add a New Prompt

1. Copy `template.md` into `features/` with a descriptive filename (e.g. `my_feature.md`).
2. Fill in every section — leave **Follow-up Prompts** and **What needed manual fixing** blank until after the run.
3. Send the content of the **Prompt** section to Claude.
4. After reviewing Claude's output, fill in **What needed manual fixing**.
