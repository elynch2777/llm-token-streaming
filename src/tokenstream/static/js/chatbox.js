
async function getSimilar(text) {
  payload = { 'query': text };


}

function createMsgBubble(msg, textDiv, className){
  var subDiv = document.createElement('div');
  subDiv.classList.add(className);
  subDiv.textContent = msg;
  // add to chatbox
  textDiv.appendChild(subDiv);
  return textDiv;
}

function createChatBox() {
  // parent div
  let chatBoxDiv = document.getElementById("chatbox");
  // create the text display window
  let textDiv = document.createElement('div');
  textDiv.id = "chatboxTextBox"
  textDiv.classList.add('chatBox')

  // create the text area input
  let textArea = document.createElement('textarea');
  textArea.classList.add('userInput');

  // create submit button
  let submitBtn = document.createElement('button');
  // add class
  submitBtn.classList.add('submitBtn');
  submitBtn.textContent = "send";
  submitBtn.addEventListener("click", async () => {
    const message = textArea.value.trim();
    // clear div
    textArea.innerHTML = "";
    textArea.value = "";
    if (!message) return;
    // add to chat
    textDiv = createMsgBubble(message, textDiv, "textBubble");
    console.log("Sending:", message);

    // create the text bubble
    textDiv = createMsgBubble("", textDiv, "textBubbleAlt");

    const response = await fetch("/chat", {
  method: "POST",
  headers: {
    "Content-Type": "application/json"
  },
  body: JSON.stringify({ message })
});

console.log("Status:", response.status);

// Prepare stream reader
const reader = response.body.getReader();
const decoder = new TextDecoder();

let buffer = "";

while (true) {
  const { value, done } = await reader.read();
  if (done) break;

  buffer += decoder.decode(value, { stream: true });

  // Split on newline (server delimiter)
  const lines = buffer.split("\n");
  buffer = lines.pop(); // keep incomplete line

  lines.forEach(line => {
    if (!line.trim()) return;

    const data = JSON.parse(line);

    if (data.sigkill) {
      console.log("Stream finished");
      return;
    }

    // Append token as it arrives
    textDiv.lastChild.textContent += data.token;
  });
}

  });

  // append to parent
  chatBoxDiv.appendChild(textDiv);
  chatBoxDiv.appendChild(textArea);
  chatBoxDiv.appendChild(submitBtn);
}

document.addEventListener("DOMContentLoaded", (event) => {
  console.log("creating chatbox");
  createChatBox();
});