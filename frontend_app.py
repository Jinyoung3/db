from __future__ import annotations

import importlib.util
from io import StringIO
from pathlib import Path

import pandas as pd
import streamlit as st


WORKSPACE_DIR = Path(__file__).resolve().parent
DEFAULT_BACKEND_PATH = Path("/Users/jinyoungoh/database_llm.py")


def load_backend_module():
    """Load the existing backend script without requiring you to move it."""
    try:
        import database_llm as backend  # type: ignore

        return backend
    except ImportError:
        backend_path = DEFAULT_BACKEND_PATH
        if not backend_path.exists():
            st.error(
                "Could not find `database_llm.py`. Put this frontend next to your backend, "
                "or update DEFAULT_BACKEND_PATH in frontend_app.py."
            )
            st.stop()

        spec = importlib.util.spec_from_file_location("database_llm_backend", backend_path)
        if spec is None or spec.loader is None:
            st.error(f"Failed to load backend from {backend_path}")
            st.stop()

        backend = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(backend)
        return backend


BACKEND = load_backend_module()
BACKEND_DIR = Path(getattr(BACKEND, "__file__", DEFAULT_BACKEND_PATH)).resolve().parent


def resolve_backend_path(path_str: str) -> str:
    path = Path(path_str)
    if path.is_absolute():
        return str(path)
    return str((BACKEND_DIR / path).resolve())


def parse_table_output(output: str) -> pd.DataFrame | None:
    """Convert ilab_script.py text output back into a dataframe when possible."""
    cleaned = output.strip()
    if not cleaned:
        return pd.DataFrame()

    known_messages = (
        "Query returned no results.",
        "[ilab error]",
        "Database error:",
        "Error: Only SELECT queries are accepted.",
    )
    if cleaned.startswith(known_messages):
        return None

    try:
        df = pd.read_csv(StringIO(cleaned), sep=r"\s{2,}", engine="python")
        df.columns = [str(col).strip() for col in df.columns]
        df = df.dropna(axis=1, how="all")
        unnamed_cols = [col for col in df.columns if col.lower().startswith("unnamed:")]
        if unnamed_cols:
            df = df.drop(columns=unnamed_cols)
        return df
    except Exception:
        try:
            df = pd.read_fwf(StringIO(cleaned))
            df.columns = [str(col).strip() for col in df.columns]
            df = df.dropna(axis=1, how="all")
            unnamed_cols = [col for col in df.columns if col.lower().startswith("unnamed:")]
            if unnamed_cols:
                df = df.drop(columns=unnamed_cols)
            return df
        except Exception:
            return None


@st.cache_resource(show_spinner=False)
def get_schema(schema_path: str) -> str:
    return BACKEND.load_schema(schema_path)


@st.cache_resource(show_spinner=True)
def get_llm(model_path: str):
    return BACKEND.load_llm(model_path)


def generate_sql(question: str, schema_path: str, model_path: str):
    schema = get_schema(schema_path)
    llm = get_llm(model_path)
    prompt = BACKEND.build_prompt(schema, question)
    response = llm(
        prompt,
        max_tokens=BACKEND.MAX_TOKENS,
        stop=["<|im_end|>", "\n\n", "Question:", "Note:", "Answer:"],
        echo=False,
        temperature=0.1,
    )
    raw_completion = response["choices"][0]["text"]
    sql_query = BACKEND.fix_sql(BACKEND.extract_sql(raw_completion))
    raw_llm_output = f"SELECT {raw_completion.strip()}".strip()
    return raw_llm_output, sql_query


def run_query(question: str, password: str, schema_path: str, model_path: str):
    BACKEND.ILAB_USER = st.session_state.get("ilab_username", BACKEND.ILAB_USER)
    raw_llm_output, sql_query = generate_sql(question, schema_path, model_path)
    ssh = BACKEND.connect_ssh(password)
    try:
        result_text = BACKEND.run_query_on_ilab(ssh, sql_query)
    finally:
        ssh.close()
    return raw_llm_output, sql_query, result_text


st.set_page_config(page_title="Mortgage DB NLQ Frontend", page_icon=":material/table_chart:", layout="wide")

st.markdown(
    """
    <style>
    @import url('https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;700&family=IBM+Plex+Mono:wght@400;500&display=swap');

    .stApp {
        background:
            radial-gradient(circle at top left, rgba(255, 183, 77, 0.20), transparent 30%),
            radial-gradient(circle at top right, rgba(255, 241, 118, 0.18), transparent 28%),
            linear-gradient(180deg, #fffaf1 0%, #f6efe0 100%);
    }
    html, body, [class*="css"]  {
        font-family: "Space Grotesk", "Avenir Next", "Segoe UI", sans-serif;
        color: #221b12;
    }
    .stApp, .stApp p, .stApp label, .stApp span, .stApp div, .stApp li {
        color: #221b12;
    }
    .stTextInput input, .stTextArea textarea {
        color: #221b12 !important;
        -webkit-text-fill-color: #221b12 !important;
        background: rgba(255,255,255,0.94) !important;
    }
    .hero {
        padding: 1.5rem 1.75rem;
        border-radius: 24px;
        background: linear-gradient(135deg, rgba(255,255,255,0.88), rgba(255,244,214,0.88));
        border: 1px solid rgba(84, 60, 38, 0.10);
        box-shadow: 0 20px 60px rgba(87, 58, 25, 0.10);
        margin-bottom: 1rem;
    }
    .hero h1 {
        margin: 0;
        font-size: 2.3rem;
        letter-spacing: -0.04em;
    }
    .hero p {
        margin: 0.6rem 0 0 0;
        font-size: 1rem;
        max-width: 60rem;
    }
    .label-chip {
        display: inline-block;
        margin-top: 0.75rem;
        padding: 0.35rem 0.7rem;
        border-radius: 999px;
        background: #221b12;
        color: #fff8ec;
        font-size: 0.78rem;
        letter-spacing: 0.04em;
        text-transform: uppercase;
    }
    .panel {
        background: rgba(255,255,255,0.84);
        color: #221b12;
        border: 1px solid rgba(84, 60, 38, 0.10);
        border-radius: 20px;
        padding: 1rem 1.1rem;
        box-shadow: 0 8px 30px rgba(87, 58, 25, 0.07);
    }
    .panel-title {
        font-size: 0.85rem;
        font-weight: 700;
        letter-spacing: 0.08em;
        text-transform: uppercase;
        color: #8b5e34;
        margin-bottom: 0.55rem;
    }
    .mono {
        font-family: "IBM Plex Mono", "SFMono-Regular", monospace;
        font-size: 0.9rem;
        color: #221b12;
        white-space: pre-wrap;
        word-break: break-word;
    }
    div[data-testid="stMarkdownContainer"] code {
        color: #221b12;
    }
    div[data-testid="stDataFrame"] {
        border-radius: 18px;
        overflow: hidden;
        border: 1px solid rgba(84, 60, 38, 0.10);
    }
    </style>
    """,
    unsafe_allow_html=True,
)

st.markdown(
    """
    <div class="hero">
        <h1>Mortgage Database Natural Language Frontend</h1>
        <p>
            Ask a plain-English question, let the local LLM produce SQL, run it on ILAB through SSH,
            and inspect the original prompt output, extracted SQL, and final table in one place.
        </p>
        <div class="label-chip">Extra Credit Frontend</div>
    </div>
    """,
    unsafe_allow_html=True,
)

with st.sidebar:
    st.markdown("### Connection")
    username = st.text_input("ILAB username", value=getattr(BACKEND, "ILAB_USER", ""))
    st.session_state["ilab_username"] = username
    password = st.text_input("ILAB password", type="password")

    st.markdown("### Paths")
    schema_path = st.text_input(
        "Schema file",
        value=resolve_backend_path(getattr(BACKEND, "SCHEMA_PATH", "./schema_for_llm.sql")),
        help="This should point to the reduced schema file you feed into the LLM.",
    )
    model_path = st.text_input(
        "GGUF model file",
        value=resolve_backend_path(getattr(BACKEND, "MODEL_PATH", "")),
        help="Example: qwen2.5-3b-instruct-q4_k_m.gguf",
    )

    st.markdown("### Notes")
    st.caption("The backend still enforces SELECT-only execution through your existing ILAB script.")
    st.caption("Streamlit tables are sortable and scrollable, which covers the interactive table requirement.")


question = st.text_area(
    "Natural language query",
    placeholder="Example: What is the average income of owner occupied applications?",
    height=120,
)

col_a, col_b = st.columns([1, 5])
with col_a:
    run_clicked = st.button("Run Query", type="primary", use_container_width=True)
with col_b:
    clear_clicked = st.button("Clear Output", use_container_width=True)

if clear_clicked:
    for key in ("last_question", "raw_llm_output", "sql_query", "result_text"):
        st.session_state.pop(key, None)
    st.rerun()

if run_clicked:
    if not question.strip():
        st.warning("Enter a natural language question first.")
    elif not password:
        st.warning("Enter your ILAB password in the sidebar.")
    else:
        with st.spinner("Generating SQL and querying the database..."):
            try:
                raw_llm_output, sql_query, result_text = run_query(
                    question=question.strip(),
                    password=password,
                    schema_path=schema_path.strip(),
                    model_path=model_path.strip(),
                )
            except Exception as exc:
                st.error(f"Request failed: {exc}")
            else:
                st.session_state["last_question"] = question.strip()
                st.session_state["raw_llm_output"] = raw_llm_output
                st.session_state["sql_query"] = sql_query
                st.session_state["result_text"] = result_text


if "last_question" in st.session_state:
    top_left, top_right = st.columns([1.2, 1])

    with top_left:
        st.markdown('<div class="panel-title">User Question</div>', unsafe_allow_html=True)
        st.markdown(
            f'<div class="panel">{st.session_state["last_question"]}</div>',
            unsafe_allow_html=True,
        )

    with top_right:
        st.markdown('<div class="panel-title">Extracted SQL</div>', unsafe_allow_html=True)
        st.markdown(
            f'<div class="panel mono">{st.session_state["sql_query"]}</div>',
            unsafe_allow_html=True,
        )

    mid_left, mid_right = st.columns([1.1, 1.4])

    with mid_left:
        st.markdown('<div class="panel-title">Raw LLM Output</div>', unsafe_allow_html=True)
        st.markdown(
            f'<div class="panel mono">{st.session_state["raw_llm_output"]}</div>',
            unsafe_allow_html=True,
        )

    with mid_right:
        st.markdown('<div class="panel-title">ILAB Terminal Output</div>', unsafe_allow_html=True)
        st.markdown(
            f'<div class="panel mono">{st.session_state["result_text"] or "(no results)"}'
            "</div>",
            unsafe_allow_html=True,
        )

    st.markdown('<div class="panel-title">Interactive Result Table</div>', unsafe_allow_html=True)
    parsed_df = parse_table_output(st.session_state["result_text"])
    if isinstance(parsed_df, pd.DataFrame):
        if parsed_df.empty:
            st.info("Query returned no rows.")
        else:
            st.dataframe(parsed_df, use_container_width=True, hide_index=True)
            csv_bytes = parsed_df.to_csv(index=False).encode("utf-8")
            st.download_button(
                "Download results as CSV",
                data=csv_bytes,
                file_name="query_results.csv",
                mime="text/csv",
                use_container_width=False,
            )
    else:
        st.warning("Could not convert the terminal table into an interactive dataframe.")
