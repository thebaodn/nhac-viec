import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.7.1";

serve(async (req) => {
  try {
    const { days_ahead, time_label } = await req.json();

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseKey);

    // 1. Fetch chat ID
    const { data: convs, error: convError } = await supabase
      .from('convs')
      .select('chat_id')
      .limit(1);
    
    if (convError || !convs || convs.length === 0) {
      return new Response("No chat_id found", { status: 400 });
    }
    const chatId = convs[0].chat_id;

    // 2. Fetch tasks
    const now = new Date();
    const endTime = new Date(now.getTime() + days_ahead * 24 * 60 * 60 * 1000);

    const { data: tasks, error: tasksError } = await supabase
      .from('tasks')
      .select('*')
      .gte('deadline', now.toISOString())
      .lte('deadline', endTime.toISOString())
      .eq('status', 'pending')
      .order('deadline');

    const botToken = Deno.env.get("TELEGRAM_BOT_TOKEN");
    const openAIKey = Deno.env.get("OPENAI_API_KEY");

    async function sendTelegram(text: string) {
      if (botToken) {
        await fetch(`https://api.telegram.org/bot${botToken}/sendMessage`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ chat_id: chatId, text: text, parse_mode: "Markdown" })
        });
      }
    }

    if (tasksError || !tasks || tasks.length === 0) {
      await sendTelegram(`🌟 **Báo cáo ${time_label}:**\nTuyệt vời! Sếp không có công việc/lịch hẹn nào bị tồn đọng trong ${days_ahead} ngày tới!`);
      return new Response("OK", { status: 200 });
    }

    // 3. Format tasks
    let taskText = `Dưới đây là danh sách công việc của sếp trong ${days_ahead} ngày tới:\n\n`;
    for (const t of tasks) {
      // Convert UTC to Asia/Ho_Chi_Minh
      const dtObj = new Date(t.deadline);
      const tzOffset = 7 * 60 * 60 * 1000;
      const vnTime = new Date(dtObj.getTime() + tzOffset);
      const dtStr = vnTime.toISOString().replace('T', ' ').substring(0, 16);
      taskText += `- [${dtStr}] ${t.title}\n`;
    }

    // 4. Use OpenAI for summary
    if (!openAIKey) {
      // Fallback
      await sendTelegram(`🌟 **Báo cáo ${time_label}:**\n(Thiếu OPENAI_API_KEY nên chưa thể dùng AI phân tích)\n\n${taskText}`);
      return new Response("OK", { status: 200 });
    }

    const prompt = `Đây là danh sách lịch trình của sếp trong ${days_ahead} ngày tới. Hãy tóm tắt lại lịch trình, chỉ ra công việc nào cần ưu tiên xử lý trước, văn phong chuyên nghiệp, tôn trọng, xưng 'em' và gọi là 'Sếp'. Hãy dùng emoji cho sinh động.\n\n${taskText}`;

    const openAIResponse = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `Bearer ${openAIKey}`
      },
      body: JSON.stringify({
        model: "gpt-4o-mini",
        messages: [
          { role: "system", content: "Bạn là một trợ lý ảo thư ký xuất sắc, luôn hỗ trợ sếp quản lý lịch trình." },
          { role: "user", content: prompt }
        ],
        temperature: 0.7
      })
    });

    if (!openAIResponse.ok) {
      const err = await openAIResponse.text();
      await sendTelegram(`🌟 **Báo cáo ${time_label}:**\n(Lỗi AI: ${err})\n\n${taskText}`);
      return new Response("OK", { status: 200 });
    }

    const aiData = await openAIResponse.json();
    const summary = aiData.choices[0].message.content;

    await sendTelegram(`🌟 **Báo cáo ${time_label}:**\n\n${summary}`);

    return new Response(JSON.stringify({ status: "success" }), {
      headers: { "Content-Type": "application/json" },
    });
  } catch (err) {
    console.error(err);
    return new Response(String(err), { status: 500 });
  }
});
