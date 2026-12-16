# Lab 8 · RAG behind a model gateway
# The commands from the book, in the book's order. Run them one step at a time as the book
# explains, checking each result; this is not a script to run in one go.

# --- Start the model servers and the database
echo "LITELLM_KEY=sk-$(openssl rand -hex 16)" > .env && chmod 600 .env   # the gateway key
docker compose up -d chat
docker compose logs -f chat          # Ctrl+C after 'Application startup complete'
docker compose up -d embed db

# --- Start the gateway once litellm.yaml is saved
docker compose up -d gateway
set -a; . ./.env; set +a             # load LITELLM_KEY into this shell for curl and Python

# --- Run it (save ingest.py and app.py in this folder first; ask a question your own documents answer)
mkdir -p docs                      # copy your 20 to 50 documents into it
python3 -m venv .venv && . .venv/bin/activate
pip install openai psycopg[binary] pypdf "mcp[cli]>=2.3,<3"
set -a; . ./.env; set +a          # load LITELLM_KEY into this shell (in the Compose folder)
python ingest.py
python app.py "How much GPU memory does a 70B model need at FP8, and why?"
