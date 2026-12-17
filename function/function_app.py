import json
import logging
import os

import azure.functions as func
import requests

app = func.FunctionApp(http_auth_level=func.AuthLevel.FUNCTION)


@app.route(route="AlertSummary", methods=["POST"])
def AlertSummary(req: func.HttpRequest) -> func.HttpResponse:
    try:
        alert = req.get_json()
    except ValueError:
        return func.HttpResponse("Bad request", status_code=400)

    essentials = alert.get("data", {}).get("essentials", {})
    alert_name = essentials.get("alertRule", "unknown alert")
    severity = essentials.get("severity", "unknown")
    condition = essentials.get("monitorCondition", "unknown")

    prompt = (
        "You are a DevOps assistant. Explain this Azure alert in 3 short lines: "
        "what happened, the likely cause, and what to check first.\n\n"
        + json.dumps(alert)[:4000]
    )

    endpoint = os.environ["OPENAI_ENDPOINT"].rstrip("/")
    deployment = os.environ["OPENAI_DEPLOYMENT"]
    url = f"{endpoint}/openai/deployments/{deployment}/chat/completions?api-version=2024-10-21"

    try:
        ai = requests.post(
            url,
            headers={"api-key": os.environ["OPENAI_KEY"]},
            json={"messages": [{"role": "user", "content": prompt}], "max_tokens": 200},
            timeout=30,
        )
        ai.raise_for_status()
        summary = ai.json()["choices"][0]["message"]["content"]
    except Exception as e:
        logging.error(f"OpenAI call failed: {e}")
        summary = "AI summary unavailable."

    text = f"*{alert_name}* ({severity}, {condition})\n{summary}"
    requests.post(os.environ["SLACK_WEBHOOK_URL"], json={"text": text}, timeout=10)

    return func.HttpResponse("ok", status_code=200)