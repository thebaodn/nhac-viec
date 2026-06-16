import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.7.1";

serve(async (req) => {
  try {
    const body = await req.json();
    const message = body.message;

    if (!message || !message.text) {
      return new Response("OK", { status: 200 }); // Ignore non-text messages
    }

    const chatId = message.chat.id.toString();
    const text = message.text;

    // Initialize Supabase Client
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    // Simple parsing logic: /task <due_date> <description>
    // e.g. /task 2026-06-11T10:00:00 Buy milk
    let deadline = null;
    let title = text;

    if (text.startsWith('/task')) {
      const parts = text.split(' ');
      if (parts.length >= 3) {
        deadline = parts[1];
        title = parts.slice(2).join(' ');
      }
    }

    // Insert conversation
    await supabase.from("convs").insert([{ chat_id: chatId, role: 'user', message: text }]);

    // Insert task into DB
    const { error } = await supabase
      .from("tasks")
      .insert([{ title, deadline, source: 'telegram' }]);

    if (error) {
      console.error("Error inserting task:", error);
      return new Response(JSON.stringify({ error: error.message }), { status: 500 });
    }

    // Send confirmation back via Telegram
    const botToken = Deno.env.get("TELEGRAM_BOT_TOKEN");
    if (botToken) {
      await fetch(`https://api.telegram.org/bot${botToken}/sendMessage`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          chat_id: chatId,
          text: `✅ Task added: ${title}`,
        }),
      });
      // Insert bot reply to convs
      await supabase.from("convs").insert([{ chat_id: chatId, role: 'assistant', message: `✅ Task added: ${title}` }]);
    }

    return new Response(JSON.stringify({ success: true }), { headers: { "Content-Type": "application/json" } });
  } catch (err) {
    console.error(err);
    return new Response("Internal Server Error", { status: 500 });
  }
});
