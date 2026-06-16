import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.7.1";

serve(async (req) => {
  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);
    const botToken = Deno.env.get("TELEGRAM_BOT_TOKEN");

    // Query pending tasks that are past due
    const now = new Date().toISOString();
    const { data: tasks, error } = await supabase
      .from("tasks")
      .select("*")
      .eq("status", "pending")
      .lte("deadline", now);

    if (error) {
      console.error("Database error:", error);
      return new Response(JSON.stringify({ error: error.message }), { status: 500 });
    }

    if (!tasks || tasks.length === 0) {
      return new Response(JSON.stringify({ message: "No tasks due" }), { status: 200, headers: { "Content-Type": "application/json" } });
    }

    for (const task of tasks) {
      // In a full implementation, you would query pgvector here 
      // to retrieve context from your knowledge base related to the task.
      
      const reminderMessage = `🔔 Reminder: ${task.title}`;

      if (botToken) {
        // You would typically join tasks with convs or have user_id stored to get chat_id.
        // Assuming we broadcast to a main admin chat or pull chat_id from somewhere if single-user.
        // For simplicity, using a fallback Deno env admin chat ID or you'd add user_id to tasks.
        const adminChatId = Deno.env.get("ADMIN_CHAT_ID") || "YOUR_TELEGRAM_ID";
        await fetch(`https://api.telegram.org/bot${botToken}/sendMessage`, {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            chat_id: adminChatId,
            text: reminderMessage,
          }),
        });

        // Insert into reminders
        await supabase.from("reminders").insert([{ 
          task_id: task.id, 
          channel: 'telegram', 
          content: reminderMessage 
        }]);
      }

      // Mark task as completed
      await supabase.from("tasks").update({ status: "completed" }).eq("id", task.id);
    }

    return new Response(JSON.stringify({ processed: tasks.length }), { headers: { "Content-Type": "application/json" } });
  } catch (err) {
    console.error(err);
    return new Response("Internal Server Error", { status: 500 });
  }
});
