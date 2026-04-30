# Project 2: Natural Language Database Query System

This project implements a natural language interface for a PostgreSQL mortgage database using a local LLM. The system takes a plain-English question, generates a SQL `SELECT` query with a local model, sends that query to an ILAB machine over SSH, runs it against the Rutgers PostgreSQL database, and displays the results back to the user.

## Team Members

- Jonathan Talmor
- Jinyoung Oh
- Sheehan Maitra
- Jensen Lin

## Contributions

- Jinyoung Oh: implemented `database_llm.py`, integrated the local LLM workflow, handled SQL extraction and repair logic, and connected the local program to ILAB over SSH.
- Jonathan Talmor: helped test natural-language queries against the database, checked generated SQL results, and helped identify prompt and schema issues during debugging.
- Sheehan Maitra: helped validate database behavior and query outputs, assisted with backend testing, and reviewed how the generated SQL matched the schema.
- Jensen Lin: helped with project testing and debugging, checked frontend/backend behavior on sample queries, and helped verify the final user flow for demonstration.

## Features Implemented

### Required backend features

- Local Python backend in `database_llm.py`
- ILAB-side query runner in `ilab_script.py`
- Secure password input using `getpass` so the ILAB password is not shown on screen
- Local LLM prompt construction using a reduced schema file
- SQL extraction logic to isolate a single `SELECT` query from model output
- SQL cleanup and repair logic to correct common hallucinations from the model
- Interactive command-line loop that keeps accepting questions until the user enters `exit`
- SSH connection to ILAB using `paramiko`
- Query execution on the Rutgers PostgreSQL database
- Formatted tabular output from the ILAB script using `pandas`

### Extra credit frontend features

- Web frontend built with Streamlit
- Text box for entering a natural-language question
- Hidden password field for ILAB credentials
- Separate output boxes for:
  - the original user question
  - the raw LLM output
  - the extracted SQL query
  - the ILAB terminal output
- Interactive sortable table for query results
- Clear button to reset the displayed output
- Light styling for a cleaner and more modern interface

## What We Found Challenging

- Getting the local LLM to generate correct SQL consistently was the hardest part. The model would sometimes hallucinate column names, use the wrong table, or add unnecessary joins.
- We had to carefully adjust the prompt and add schema-specific hints so the model would generate valid SQL more reliably.
- Extracting a single clean `SELECT` statement from the model output took debugging because the model would sometimes include extra text or incorrect formatting.
- Setting up the SSH tunnel and passing the SQL query safely, including escaping quotes correctly, took debugging to get right.
- The PostgreSQL setup on ILAB required connecting to `postgres.cs.rutgers.edu` rather than `localhost`, which caused authentication and connection issues until fixed.
- Converting terminal-style output into a clean interactive frontend table also took extra debugging.

## What We Found Interesting

- It was surprising how much the wording of the prompt affected the quality of the SQL the LLM generated. Small changes in instructions made a noticeable difference.
- A small local model could still do useful text-to-SQL generation when the schema and prompt were constrained carefully.
- Running a 3B parameter model locally on an M1 Mac with Metal acceleration was faster and more practical than we expected.
- The HMDA mortgage dataset itself was interesting because it showed real patterns in mortgage lending, denial reasons, and income relationships.
- Reusing the backend logic made it possible to add a frontend without rewriting the full project.

## Extra Credit

Yes. We implemented the extra credit frontend.

The frontend was written by adapting the existing backend and implementing the UI directly from the assignment requirements

## Citations

- Qwen2.5-3B-Instruct-GGUF: [https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF](https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF)
- `llama-cpp-python`: [https://github.com/abetlen/llama-cpp-python](https://github.com/abetlen/llama-cpp-python)
- `paramiko`: [https://www.paramiko.org](https://www.paramiko.org)
- AI assistance: Claude (Anthropic) used for code generation and debugging. Full transcript included in submission.
- Claude transcript link: [https://claude.ai/share/42596b6a-c7c7-45a5-a85d-baf2b228aba5](https://claude.ai/share/42596b6a-c7c7-45a5-a85d-baf2b228aba5)
