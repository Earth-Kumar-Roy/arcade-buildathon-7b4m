cd ~/arcade-buildathon-7b4m

cat << 'EOF' > main.py
import os
import time
from flask import Flask, request, render_template_string, jsonify
from google import genai

app = Flask(__name__)
client = genai.Client()

HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Enterprise Evaluator Console | AI Agent Node</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-canvas: #f8fafc;
            --surface: #ffffff;
            --border: #e2e8f0;
            --text-main: #0f172a;
            --text-muted: #64748b;
            --primary: #2563eb;
            --primary-hover: #1d4ed8;
            --accent-glow: rgba(37, 99, 235, 0.08);
            --radius: 12px;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-color: var(--bg-canvas);
            color: var(--text-main);
            line-height: 1.6;
            padding: 40px 20px;
        }

        .container {
            max-width: 900px;
            margin: 0 auto;
        }

        .header-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 32px;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02), 0 2px 4px -2px rgba(0, 0, 0, 0.02);
            margin-bottom: 24px;
        }

        .badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: #eff6ff;
            color: var(--primary);
            font-size: 12px;
            font-weight: 600;
            padding: 4px 12px;
            border-radius: 20px;
            text-transform: uppercase;
            letter-spacing: 0.05em;
            margin-bottom: 16px;
        }

        .badge::before {
            content: '';
            width: 6px;
            height: 6px;
            background: var(--primary);
            border-radius: 50%;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0% { opacity: 1; }
            50% { opacity: 0.4; }
            100% { opacity: 1; }
        }

        h1 {
            font-size: 26px;
            font-weight: 700;
            color: var(--text-main);
            letter-spacing: -0.025em;
            margin-bottom: 8px;
        }

        p.subtitle {
            color: var(--text-muted);
            font-size: 15px;
            margin-bottom: 24px;
        }

        .input-group {
            position: relative;
            margin-bottom: 20px;
        }

        textarea {
            width: 100%;
            height: 180px;
            padding: 16px;
            font-family: 'JetBrains Mono', monospace;
            font-size: 13px;
            background: #fafafa;
            border: 1px solid var(--border);
            border-radius: 8px;
            color: #334155;
            resize: vertical;
            transition: all 0.2s ease;
        }

        textarea:focus {
            outline: none;
            background: var(--surface);
            border-color: var(--primary);
            box-shadow: 0 0 0 3px var(--accent-glow);
        }

        .btn-container {
            display: flex;
            justify-content: flex-end;
        }

        button {
            background: var(--primary);
            color: white;
            border: none;
            padding: 12px 28px;
            font-size: 14px;
            font-weight: 600;
            border-radius: 8px;
            cursor: pointer;
            transition: background 0.2s ease, transform 0.1s ease;
            box-shadow: 0 2px 4px rgba(37, 99, 235, 0.2);
        }

        button:hover {
            background: var(--primary-hover);
        }

        button:active {
            transform: translateY(1px);
        }

        .result-card {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 32px;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.02);
            margin-top: 24px;
            animation: fadeIn 0.3s ease-out;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(6px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .result-header {
            font-size: 16px;
            font-weight: 600;
            color: var(--text-main);
            border-bottom: 1px solid var(--border);
            padding-bottom: 12px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .result-body {
            font-size: 14px;
            color: #334155;
            white-space: pre-wrap;
            line-height: 1.7;
        }

        .result-body h3 {
            font-size: 18px;
            font-weight: 700;
            color: var(--text-main);
            margin: 16px 0 8px 0;
        }

        .result-body strong {
            color: var(--text-main);
        }

        footer {
            text-align: center;
            margin-top: 40px;
            color: var(--text-muted);
            font-size: 12px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header-card">
            <div class="badge">Production Node Active</div>
            <h1>Enterprise Evaluator Console</h1>
            <p class="subtitle">Submit codebase snippets, architecture specs, or technical documents for rigorous AI-driven evaluation and refactoring insights.</p>
            
            <form method="POST">
                <div class="input-group">
                    <textarea name="work" placeholder="Paste source code, Dockerfile, or technical specifications here...">{{ work }}</textarea>
                </div>
                <div class="btn-container">
                    <button type="submit">Run Evaluation</button>
                </div>
            </form>
        </div>

        {% if result %}
        <div class="result-card">
            <div class="result-header">
                <span>Evaluation Analysis Report</span>
                <span style="font-size: 12px; color: var(--text-muted); font-weight: normal;">Model: gemini-3.8-flash</span>
            </div>
            <div class="result-body">{{ result }}</div>
        </div>
        {% endif %}

        <footer>
            Google Cloud Run &bull; Secure Agent Gateway &bull; GCP Event Node
        </footer>
    </div>
</body>
</html>
"""

@app.route("/", methods=["GET", "POST"])
def index():
    result = ""
    work = ""
    if request.method == "POST":
        work = request.form.get("work", "")
        if work.strip():
            prompt = f"You are an expert technical evaluator. Analyze the following work, provide a professional score out of 100, specific constructive findings, and an improved version:\n\n{work}"
            
            # Retry mechanism for transient 503 high demand errors
            max_retries = 3
            for attempt in range(max_retries):
                try:
                    response = client.models.generate_content(
                        model="gemini-3.8-flash",
                        contents=prompt
                    )
                    result = response.text
                    break
                except Exception as e:
                    err_msg = str(e)
                    if "503" in err_msg or "UNAVAILABLE" in err_msg:
                        if attempt < max_retries - 1:
                            time.sleep(2 * (attempt + 1))
                            continue
                    result = f"Error generating evaluation: {err_msg}"
    return render_template_string(HTML_TEMPLATE, result=result, work=work)

@app.route("/health")
def health():
    return "OK", 200

@app.route("/verify")
def verify():
    token = os.environ.get("VERIFY_TOKEN", "")
    provided = request.headers.get("X-Verify-Token") or request.args.get("token", "")
    if token and provided == token:
        return jsonify({"status": "ok", "agent": "evaluator"}), 200
    return jsonify({"status": "unauthorized"}), 401

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8080)))
EOF

VERIFY_TOKEN=$(cat ~/.arcade-agent-verify-token)
gcloud run deploy arcade-agent \
  --source . \
  --region us-central1 \
  --no-invoker-iam-check \
  --max-instances=1 \
  --set-env-vars VERIFY_TOKEN=$VERIFY_TOKEN,GEMINI_API_KEY="<ENTER YOUR GEMINI API KEY>" \
  --quiet
