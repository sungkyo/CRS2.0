<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Gemini 채팅 | CRS2.0</title>
    <style>
        :root {
            color-scheme: light;
            font-family: "Segoe UI", "Malgun Gothic", sans-serif;
            color: #172b4d;
            background: #f3f6fb;
        }
        * { box-sizing: border-box; }
        body { min-height: 100vh; margin: 0; padding: 32px 16px; }
        main {
            width: min(100%, 760px);
            min-height: min(820px, calc(100vh - 64px));
            margin: 0 auto;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            background: #fff;
            border: 1px solid #e3e9f2;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgb(23 43 77 / 9%);
        }
        header { padding: 24px 28px; border-bottom: 1px solid #edf0f5; }
        .label { color: #315fba; font-size: 12px; font-weight: 700; letter-spacing: .08em; }
        h1 { margin: 6px 0 0; font-size: 24px; }
        .hint { margin: 8px 0 0; color: #66758b; font-size: 14px; }
        #messages { flex: 1; padding: 24px; overflow-y: auto; }
        .message { max-width: 85%; margin: 0 0 16px; }
        .message.user { margin-left: auto; }
        .bubble {
            padding: 12px 16px;
            border-radius: 16px;
            background: #f0f3f8;
            line-height: 1.6;
            white-space: pre-wrap;
            overflow-wrap: anywhere;
        }
        .user .bubble { color: #fff; background: #315fba; }
        .message-label { margin: 0 0 5px; color: #66758b; font-size: 12px; }
        #status { min-height: 24px; padding: 0 24px; color: #b42318; font-size: 13px; }
        form { display: flex; gap: 10px; padding: 16px 24px 24px; }
        textarea {
            flex: 1;
            min-height: 52px;
            max-height: 160px;
            resize: vertical;
            padding: 14px;
            border: 1px solid #ccd5e2;
            border-radius: 12px;
            font: inherit;
        }
        textarea:focus { outline: 2px solid #9bb8f2; border-color: #315fba; }
        button {
            align-self: flex-end;
            min-width: 90px;
            height: 52px;
            border: 0;
            border-radius: 12px;
            color: #fff;
            background: #315fba;
            font: inherit;
            font-weight: 700;
            cursor: pointer;
        }
        button:disabled { opacity: .6; cursor: wait; }
        @media (max-width: 520px) {
            body { padding: 0; }
            main { min-height: 100vh; border: 0; border-radius: 0; }
            header { padding: 20px; }
            #messages { padding: 20px; }
            form { padding: 12px 16px 20px; }
            .message { max-width: 94%; }
        }
    </style>
</head>
<body>
<main>
    <header>
        <span class="label">CRS2.0 · GEMINI</span>
        <h1>Gemini 채팅 테스트</h1>
        <p class="hint">메시지를 보내면 서버가 Gemini 2.5 Flash에 전달합니다.</p>
    </header>
    <section id="messages" aria-live="polite" aria-label="대화 내용"></section>
    <div id="status" role="status"></div>
    <form id="chat-form">
        <textarea id="message-input" maxlength="4000" aria-label="메시지 입력"
                  placeholder="Gemini에게 질문해 보세요." required></textarea>
        <button id="send-button" type="submit">보내기</button>
    </form>
</main>
<script>
    const chatEndpoint = "${pageContext.request.contextPath}/api/gemini/chat";
    const form = document.getElementById("chat-form");
    const input = document.getElementById("message-input");
    const messages = document.getElementById("messages");
    const status = document.getElementById("status");
    const sendButton = document.getElementById("send-button");

    function addMessage(label, text, role) {
        const item = document.createElement("article");
        item.className = `message ${role}`;
        const title = document.createElement("p");
        title.className = "message-label";
        title.textContent = label;
        const bubble = document.createElement("div");
        bubble.className = "bubble";
        bubble.textContent = text;
        item.append(title, bubble);
        messages.appendChild(item);
        messages.scrollTop = messages.scrollHeight;
    }

    form.addEventListener("submit", async (event) => {
        event.preventDefault();
        const message = input.value.trim();
        if (!message) return;

        addMessage("나", message, "user");
        input.value = "";
        status.textContent = "Gemini가 답변을 작성하고 있습니다...";
        sendButton.disabled = true;
        try {
            const response = await fetch(chatEndpoint, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ message })
            });
            const result = await response.json();
            if (!response.ok) {
                throw new Error(result.message || result.error || `요청 실패 (${response.status})`);
            }
            addMessage("Gemini", result.reply, "assistant");
            status.textContent = "";
        } catch (error) {
            status.textContent = error.message || "요청 중 오류가 발생했습니다.";
        } finally {
            sendButton.disabled = false;
            input.focus();
        }
    });
</script>
</body>
</html>
