
import torch
from torch import argmax

sys_prompt = "you are a helpful chatbot trying to respond to the user: "


def format_prompt(user_text):
    return (
        "The following is a conversation with a helpful AI assistant.\n"
        "User: " + user_text + "\n"
        "Assistant:"
    )


def sample_next_token(logits, temperature=0.8, top_p=0.9):
    logits = logits / temperature
    probs = torch.softmax(logits, dim=-1)

    # top-p nucleus sampling
    sorted_probs, sorted_indices = torch.sort(probs, descending=True)
    cumulative_probs = torch.cumsum(sorted_probs, dim=-1)

    cutoff = cumulative_probs > top_p
    cutoff[..., 1:] = cutoff[..., :-1].clone()
    cutoff[..., 0] = False

    sorted_probs[cutoff] = 0.0
    sorted_probs /= sorted_probs.sum(dim=-1, keepdim=True)

    next_token = torch.multinomial(sorted_probs, 1)
    return sorted_indices.gather(-1, next_token)


def stream_tokens(model, tokenizer, input_ids, max_tokens=128):
    past = None

    for _ in range(max_tokens):
        with torch.no_grad():
            outputs = model(
                input_ids=input_ids[:, -1:] if past else input_ids,
                past_key_values=past,
                use_cache=True
            )

        logits = outputs.logits[:, -1, :]
        past = outputs.past_key_values

        next_token_id = sample_next_token(
            logits,
            temperature=0.8,
            top_p=0.9
        )

        input_ids = torch.cat([input_ids, next_token_id], dim=1)

        token = tokenizer.decode(next_token_id[0])

        yield token

        if next_token_id.item() == tokenizer.eos_token_id:
            break

