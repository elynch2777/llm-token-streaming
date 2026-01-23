from flask import (
    Flask, render_template, Response, request, jsonify,
    Response, stream_with_context
)
import json
import time
import torch
from llm import stream_tokens, format_prompt

from transformers import AutoModelForCausalLM, AutoTokenizer
app = Flask(__name__)

# globals
model_name = 'distilgpt2'
model = AutoModelForCausalLM.from_pretrained(model_name)
tokenizer = AutoTokenizer.from_pretrained(model_name)
model.eval()
n_tokens = 128



@app.route("/")
def index():
    return render_template("index.html")


# stream tokens
@app.route("/chat", methods=["POST"])
def chat():
    data = request.get_json(silent=True)

    if not data or "message" not in data:
        return jsonify({"error": "Invalid or missing JSON"}), 400

    txt = data["message"]

    prompt = format_prompt(txt)
    input_ids = tokenizer(prompt, return_tensors="pt").input_ids
    def generate():
        for token in stream_tokens(model, tokenizer, input_ids):
            yield json.dumps({"token": token}) + "\n"

    return Response(stream_with_context(generate()), mimetype="text/plain")


if __name__ == "__main__":
    app.run(port=8080, debug=True)
