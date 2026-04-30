import sys
import getpass
import re
import paramiko
from llama_cpp import Llama

# ─── CONFIG ───────────────────────────────────────────────────────────────────
ILAB_HOST     = "popsicle.cs.rutgers.edu"
ILAB_USER     = "jo538"
ILAB_SCRIPT   = "~/ilab_script.py"
MODEL_PATH    = "./models/qwen2.5-3b-instruct-q4_k_m.gguf"
SCHEMA_PATH   = "./schema_for_llm.sql"
CONTEXT_SIZE  = 2048
MAX_TOKENS    = 200
# ─────────────────────────────────────How many applications were denied?─────────────────────────────────────────


def normalize_question(question):
    """Lowercase and collapse whitespace for simple pattern matching."""
    return " ".join(question.lower().split())


def load_schema(path):
    """Read the schema SQL file."""
    try:
        with open(path, "r") as f:
            return f.read()
    except FileNotFoundError:
        print(f"Error: Schema file not found at {path}")
        sys.exit(1)


def load_llm(model_path):
    """Load the local LLM with Metal acceleration for M1 Mac."""
    print("Loading LLM... (this may take up to 30 seconds)")
    try:
        llm = Llama(
            model_path=model_path,
            n_ctx=CONTEXT_SIZE,
            n_gpu_layers=-1,   # -1 = offload all layers to Metal GPU on M1
            verbose=False
        )
        print("LLM loaded.\n")
        return llm
    except Exception as e:
        print(f"Error loading LLM: {e}")
        print(f"Make sure the model file exists at: {model_path}")
        sys.exit(1)


def build_prompt(schema, question):
    """
    Build a Qwen2.5 chat-format prompt.
    We end the prompt with 'SELECT' so the model continues directly into SQL.
    """
    system_msg = (
        "You are a PostgreSQL expert. Given a database schema and a question, "
        "write a single valid SELECT SQL query. "
        "Rules you must always follow: "
        "1. NEVER show raw numeric IDs in results. Always JOIN the lookup table to get the name column. "
        "2. To find the most common or least common of anything, use COUNT(*) with GROUP BY and ORDER BY COUNT(*) DESC LIMIT 1. "
        "3. To filter by a category like 'denied' or 'owner occupied', JOIN the lookup table and use WHERE name = '...' not WHERE id = number. "
        "4. When counting or aggregating, make sure you are querying the right table. "
        "   - Loan status and action (denied, approved etc) is in Application.action_taken -> Action.action_taken_name "
        "   - Denial reasons are in DenialReason joined to DenialReasonName, linked by application_id "
        "   - Loan types are in Application.loan_type -> LoanType.loan_type_name "
        "   - Owner occupancy is in Application.owner_occupancy -> OwnerOccupancy.owner_occupancy_name "
        "5. Always alias aggregates with meaningful names like COUNT(*) AS count or AVG(...) AS average. "
        "6. The columns are applicant_income_000s and loan_amount_000s in thousands. "
        "7. The ONLY valid loan amount column is loan_amount_000s. There is no column called application_amount_000s. "
        "8. Only use column names that are explicitly defined in the schema provided. "
        "9. The denial reason tables use denial_reason NOT donation_reason. "
        "DenialReason has columns: application_id, denial_reason, denial_reason_col. "
        "DenialReasonName has columns: denial_reason, denial_reason_name. "
        "To find the MOST COMMON denial reason use COUNT(*) GROUP BY ORDER BY COUNT(*) DESC LIMIT 1. "
        "Output ONLY the raw SQL query. No explanations, no markdown, no backticks. "
        "Start your response directly with SELECT."
        "10. NEVER use AVG() or SUM() on ID columns like application_id. "
        "Only aggregate on numeric measure columns like loan_amount_000s or applicant_income_000s. "
        "11. DenialReason joins to Application using application_id NOT action_taken. "
        "The correct join is: JOIN DenialReason dr ON Application.application_id = dr.application_id. "
        "12. The Action table primary key is action_taken, there is no column called action_taken_id. "
        "13. If the question asks 'how many', return a single COUNT(*) query unless it explicitly asks for a breakdown by category. "
        "Do NOT select application_id, do NOT GROUP BY application_id, and do NOT use LIMIT 1 for a plain 'how many' question. "
        "14. If the question only compares loan_amount_000s and applicant_income_000s, use only the Application table. "
        "Do NOT join DenialReason, DenialReasonName, or any lookup table unless the question explicitly needs them. "
        "15. Never reference denial_reason from the Application table. "
        "Application does not have a denial_reason column. "
    )

    user_msg = (
        f"Database schema:\n{schema}\n\n"
        f"Question: {question}\n\n"
        f"SQL query:"
    )

    # Qwen2.5 instruct chat template
    prompt = (
        f"<|im_start|>system\n{system_msg}<|im_end|>\n"
        f"<|im_start|>user\n{user_msg}<|im_end|>\n"
        f"<|im_start|>assistant\nSELECT"
    )
    return prompt


def fix_sql(sql):
    # Fix AVG on wrong columns
    sql = re.sub(r'AVG\s*\(\s*application_id\s*\)', 'AVG(loan_amount_000s)', sql, flags=re.IGNORECASE)
    sql = re.sub(r'AVG\s*\(\s*application_amount_000s\s*\)', 'AVG(loan_amount_000s)', sql, flags=re.IGNORECASE)
    sql = re.sub(r'AVG\s*\(\s*loan_value\s*\)', 'AVG(loan_amount_000s)', sql, flags=re.IGNORECASE)

    # Fix DenialReason wrong join condition
    sql = re.sub(
        r'JOIN\s+DenialReason\s+(\w+)\s+ON\s+\w+\.action_taken\s*=\s*\w+\.action_taken',
        r'JOIN DenialReason \1 ON Application.application_id = \1.application_id',
        sql, flags=re.IGNORECASE
    )

    # Fix hallucinated action_taken_id column
    sql = re.sub(r'action_taken_id', 'action_taken', sql, flags=re.IGNORECASE)
    sql = re.sub(
        r'ON\s+Application\.loan_type\s*=\s*LoanType\.loan_type_name',
        'ON Application.loan_type = LoanType.loan_type',
        sql, flags=re.IGNORECASE
    )
    return sql


def repair_sql_for_question(question, sql):
    """
    Repair obviously wrong SQL using the original user question as context.
    """
    normalized = normalize_question(question)
    compact_sql = " ".join(sql.split())

    # If the model references denial_reason as if it were an Application column,
    # replace the query with the minimal valid form needed for a loan/income count.
    if re.search(r"\.\s*denial_reason\b", compact_sql, re.IGNORECASE) and re.search(
        r"loan_amount_000s\s*>\s*\w+\.?applicant_income_000s|loan_amount_000s\s*>\s*applicant_income_000s",
        compact_sql,
        re.IGNORECASE,
    ):
        return (
            "SELECT COUNT(*) AS count "
            "FROM Application "
            "WHERE loan_amount_000s > applicant_income_000s;"
        )

    # "How many" questions should be aggregate counts, not grouped by application_id.
    if (
        "how many" in normalized
        and re.search(r"select\s+.*application_id", compact_sql, re.IGNORECASE)
        and re.search(r"group\s+by\s+.*application_id", compact_sql, re.IGNORECASE)
    ):
        sql = re.sub(
            r"SELECT\s+.*?\s+FROM\s+Application(?:\s+AS\s+\w+)?",
            "SELECT COUNT(*) AS count FROM Application",
            sql,
            flags=re.IGNORECASE | re.DOTALL,
        )
        sql = re.sub(r"\s+GROUP\s+BY\s+.*?(?=\s+ORDER\s+BY|$)", "", sql, flags=re.IGNORECASE | re.DOTALL)
        sql = re.sub(r"\s+LIMIT\s+\d+\s*$", "", sql, flags=re.IGNORECASE)

    # Non-denial questions should not join denial tables unless the question mentions denial.
    if "denial" not in normalized and "denied" not in normalized:
        sql = re.sub(
            r"\s+JOIN\s+DenialReasonName\s+(?:AS\s+)?\w+\s+ON\s+.*?(?=\s+JOIN|\s+WHERE|\s+GROUP\s+BY|\s+ORDER\s+BY|$)",
            "",
            sql,
            flags=re.IGNORECASE | re.DOTALL,
        )
        sql = re.sub(
            r"\s+JOIN\s+DenialReason\s+(?:AS\s+)?\w+\s+ON\s+.*?(?=\s+JOIN|\s+WHERE|\s+GROUP\s+BY|\s+ORDER\s+BY|$)",
            "",
            sql,
            flags=re.IGNORECASE | re.DOTALL,
        )
    # "how many denied" should never join DenialReason - only needs Action join
    if re.search(r'how many', normalized) and re.search(r'deni', normalized):
      if re.search(r'JOIN\s+DenialReason', sql, re.IGNORECASE) and \
        re.search(r'Action\.action_taken_name', sql, re.IGNORECASE) and \
        not re.search(r'JOIN\s+Action\b', sql, re.IGNORECASE):
          return (
              "SELECT COUNT(*) AS denied_count "
              "FROM Application "
              "JOIN Action ON Application.action_taken = Action.action_taken "
              "WHERE Action.action_taken_name = 'Application denied by financial institution';"
          )
    return sql


def extract_sql(raw_output):
    """
    Extract just the SQL SELECT query from the LLM's raw output.
    Since the prompt ends with 'SELECT', we prepend it to the output.
    """
    # The model generated everything after SELECT, so add it back
    full_text = "SELECT " + raw_output.strip()

    # Remove any markdown code fences if the model added them anyway
    full_text = re.sub(r"```(?:sql)?", "", full_text, flags=re.IGNORECASE)
    full_text = full_text.replace("```", "").strip()

    # Cut off at the first semicolon (end of query)
    if ";" in full_text:
        full_text = full_text[:full_text.index(";") + 1]

    # Cut off at any obvious non-SQL continuation (model rambling)
    stop_patterns = [
        r"\n\n",          # blank line = model started explaining
        r"<\|im_end\|>",  # chat token leaked through
        r"Question:",
        r"Answer:",
        r"Note:",
        r"This query",
        r"The above",
    ]
    for pattern in stop_patterns:
        match = re.search(pattern, full_text, re.IGNORECASE)
        if match:
            full_text = full_text[:match.start()]

    return full_text.strip()


def connect_ssh(password):
    """Open an SSH connection to ilab."""
    ssh = paramiko.SSHClient()
    ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
    try:
        ssh.connect(ILAB_HOST, username=ILAB_USER, password=password, timeout=15)
        return ssh
    except paramiko.AuthenticationException:
        print("SSH authentication failed. Check your password.")
        sys.exit(1)
    except Exception as e:
        print(f"SSH connection failed: {e}")
        sys.exit(1)


def run_query_on_ilab(ssh, sql_query):
    """Send the SQL query to ilab_script.py over SSH and return the output."""
    # Wrap query in single quotes, escape any single quotes inside it
    safe_query = sql_query.replace("'", "'\\''")
    command = f"python3 {ILAB_SCRIPT} '{safe_query}'"

    stdin, stdout, stderr = ssh.exec_command(command)
    output = stdout.read().decode("utf-8", errors="replace")
    error  = stderr.read().decode("utf-8", errors="replace")

    if error.strip() and not output.strip():
        return f"[ilab error]\n{error.strip()}"
    return output.strip()


def main():
    print("=" * 55)
    print("  Database Natural Language Query System")
    print("=" * 55)
    print()

    # Securely get SSH password
    print(f"Connecting to {ILAB_HOST} as {ILAB_USER}")
    ssh_password = getpass.getpass("Enter your ilab password: ")
    print("Connecting...")
    ssh = connect_ssh(ssh_password)
    print("Connected to ilab!\n")

    # Load schema and LLM
    schema = load_schema(SCHEMA_PATH)
    llm    = load_llm(MODEL_PATH)

    print("Ready! Ask questions in plain English.")
    print("Type 'exit' to quit.\n")

    while True:
        try:
            question = input("Question: ").strip()
        except (EOFError, KeyboardInterrupt):
            print("\nGoodbye!")
            break

        if question == "exit":
            print("Goodbye!")
            break

        if not question:
            continue

        # ── Step 1: Generate SQL with LLM ──────────────────────────────────
        print("\nGenerating SQL...")
        prompt = build_prompt(schema, question)

        response = llm(
            prompt,
            max_tokens=MAX_TOKENS,
            stop=["<|im_end|>", "\n\n", "Question:", "Note:", "Answer:"],
            echo=False,
            temperature=0.1,   # low temp = more deterministic SQL
        )

        raw_text  = response["choices"][0]["text"]
        sql_query = extract_sql(raw_text)
        sql_query = fix_sql(sql_query)
        sql_query = repair_sql_for_question(question, sql_query)
        print(f"\nGenerated SQL:\n  {sql_query}\n")

        # ── Step 2: Run on ilab DB ──────────────────────────────────────────
        if not sql_query.upper().startswith("SELECT"):
            print("Could not extract a valid SELECT query. Try rephrasing.\n")
            continue

        print("Running on database...")
        result = run_query_on_ilab(ssh, sql_query)

        print("\nResults:")
        print("-" * 55)
        print(result if result else "(no results)")
        print("-" * 55)
        print()

    ssh.close()


if __name__ == "__main__":
    main()
