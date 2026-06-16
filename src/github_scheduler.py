import os
import sys
import argparse
import asyncio
from datetime import datetime, timedelta
from supabase import create_client, Client
import requests

async def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--days', type=int, required=True)
    parser.add_argument('--label', type=str, required=True)
    args = parser.parse_args()

    days_ahead = args.days
    time_label = args.label

    # Lấy các biến bảo mật từ GitHub Secrets
    supabase_url = os.environ.get("SUPABASE_URL")
    supabase_key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY")
    bot_token = os.environ.get("TELEGRAM_BOT_TOKEN")
    
    if not all([supabase_url, supabase_key, bot_token]):
        print("Lỗi: Thiếu các biến môi trường bảo mật (Secrets).")
        sys.exit(1)

    supabase: Client = create_client(supabase_url, supabase_key)

    # 1. Tìm chat_id của sếp
    res = supabase.table('convs').select('chat_id').limit(1).execute()
    if not res.data:
        print("Không tìm thấy chat_id nào trong Database.")
        sys.exit(1)
    chat_id = res.data[0]['chat_id']

    def send_telegram(text):
        url = f"https://api.telegram.org/bot{bot_token}/sendMessage"
        payload = {"chat_id": chat_id, "text": text, "parse_mode": "Markdown"}
        requests.post(url, json=payload)

    # 2. Quét công việc từ Supabase
    now = datetime.utcnow()
    end_time = now + timedelta(days=days_ahead)
    
    res = supabase.table('tasks') \
        .select('*') \
        .gte('deadline', now.isoformat()) \
        .lte('deadline', end_time.isoformat()) \
        .eq('status', 'pending') \
        .order('deadline') \
        .execute()
        
    tasks = res.data
    
    if not tasks:
        send_telegram(f"🌟 **Báo cáo {time_label}:**\nTuyệt vời! Sếp không có công việc/lịch hẹn nào bị tồn đọng trong {days_ahead} ngày tới!")
        return

    # Tạo file text tạm thời chứa danh sách công việc
    file_path = "temp_tasks.txt"
    task_text = f"Dưới đây là danh sách công việc của sếp trong {days_ahead} ngày tới:\n\n"
    for t in tasks:
        # Chuyển giờ quốc tế về giờ VN đơn giản
        dt_str = t['deadline'].replace('Z', '+00:00')
        dt = datetime.fromisoformat(dt_str) + timedelta(hours=7)
        task_text += f"- [{dt.strftime('%d/%m/%Y %H:%M')}] {t['title']}\n"
        
    with open(file_path, "w", encoding="utf-8") as f:
        f.write(task_text)

    # 3. Giao việc cho NotebookLM
    try:
        from notebooklm import NotebookLMClient
        # Client sẽ tự động đọc file cookie từ ~/.notebooklm/profiles/default/storage_state.json
        async with NotebookLMClient.from_storage() as client:
            notebook_id = "871c9fb3-399f-4cfe-91b3-ee3967850695"
            
            print("Đang tải file công việc lên NotebookLM...")
            await client.sources.add_file(notebook_id, file_path, wait=True)
            
            prompt = f"Đây là danh sách lịch trình của sếp trong {days_ahead} ngày tới. Hãy tóm tắt lại lịch trình, chỉ ra công việc nào cần ưu tiên xử lý trước, văn phong chuyên nghiệp và ngắn gọn. Xưng 'em' và gọi là 'Sếp'. Dùng emoji cho sinh động."
            
            print("Đang chờ NotebookLM phân tích...")
            result = await client.chat.ask(notebook_id, prompt)
            response_text = result.answer
            
            # Gửi tin nhắn về Telegram
            msg = f"🌟 **Báo cáo {time_label}:**\n\n{response_text}"
            send_telegram(msg)
            print("Đã gửi báo cáo thành công!")
            
    except Exception as e:
        print(f"Lỗi khi xử lý NotebookLM: {e}")
        send_telegram(f"🌟 **Báo cáo {time_label}:**\n(Hệ thống bị lỗi kết nối với NotebookLM, có thể do Thẻ Cookie hết hạn. Sếp vui lòng cập nhật lại Cookie trên GitHub nhé!)\n\n**Danh sách thô:**\n{task_text}")
        
    if os.path.exists(file_path):
        os.remove(file_path)

if __name__ == "__main__":
    asyncio.run(main())
