import os
import time
import asyncio
import schedule
import requests
from dotenv import load_dotenv
from supabase import create_client, Client
from datetime import datetime, timedelta

load_dotenv()

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_KEY = os.getenv("SUPABASE_ANON_KEY")
TELEGRAM_TOKEN = os.getenv("TELEGRAM_BOT_TOKEN")
TELEGRAM_CHAT_ID = None

# Bỏ qua nếu thiếu cấu hình
if not SUPABASE_URL or not SUPABASE_KEY:
    print("Lỗi: Thiếu SUPABASE_URL hoặc SUPABASE_ANON_KEY trong file .env")
    exit(1)

supabase: Client = create_client(SUPABASE_URL, SUPABASE_KEY)

async def process_tasks(days_ahead: int, time_label: str):
    global TELEGRAM_CHAT_ID
    print(f"\n[{datetime.now().strftime('%H:%M:%S')}] Bắt đầu xử lý cho {time_label}...")
    
    # 1. Tự động tìm Chat ID dựa trên lịch sử nhắn tin
    if not TELEGRAM_CHAT_ID:
        res = supabase.table('convs').select('chat_id').limit(1).execute()
        if res.data:
            TELEGRAM_CHAT_ID = res.data[0]['chat_id']
            
    if not TELEGRAM_CHAT_ID:
        print("Lỗi: Chưa tìm thấy cuộc trò chuyện nào trong Database. Vui lòng chat với Bot ít nhất 1 câu.")
        return

    # 2. Kéo dữ liệu công việc từ Supabase
    now = datetime.now()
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
        msg = f"🌟 **Báo cáo {time_label}:**\nTuyệt vời! Sếp không có công việc/lịch hẹn nào bị tồn đọng trong {days_ahead} ngày tới!"
        send_telegram(msg)
        return

    # 3. Chuẩn bị dữ liệu cho NotebookLM
    task_text = f"Dưới đây là danh sách công việc của tôi trong {days_ahead} ngày tới:\n\n"
    for t in tasks:
        # Xử lý timezone đơn giản
        dt_str = t['deadline'].replace('Z', '+00:00')
        dt = datetime.fromisoformat(dt_str).strftime("%d/%m/%Y %H:%M")
        task_text += f"- [{dt}] {t['title']}\n"
        
    # Tạo file tạm thời để NotebookLM đọc
    file_path = f"Current_Tasks_{days_ahead}_days.txt"
    with open(file_path, "w", encoding="utf-8") as f:
        f.write(task_text)

    # 4. Giao việc cho NotebookLM
    try:
        from notebooklm import NotebookLMClient
        async with NotebookLMClient.from_storage() as client:
            # Sử dụng Notebook do sếp chỉ định
            notebook_id = "871c9fb3-399f-4cfe-91b3-ee3967850695"
            
            print("Đang tải dữ liệu công việc lên NotebookLM...")
            # NotebookLM yêu cầu đẩy file làm nguồn
            await client.sources.add_file(notebook_id, file_path, wait=True)
            
            prompt = f"Đây là danh sách lịch trình của sếp trong {days_ahead} ngày tới. Hãy tóm tắt lại lịch trình, chỉ ra công việc nào cần ưu tiên xử lý trước, văn phong chuyên nghiệp và ngắn gọn. Xưng 'em' và gọi là 'Sếp'."
            
            print("Đang chờ NotebookLM phân tích...")
            result = await client.chat.ask(notebook_id, prompt)
            response_text = result.answer
            
            # Gửi tin nhắn về Telegram
            send_telegram(f"🌟 **Báo cáo {time_label}:**\n\n{response_text}")
            print("Đã gửi báo cáo thành công!")
            
    except Exception as e:
        print(f"Lỗi NotebookLM: {e}")
        # Fallback: Gửi danh sách chay nếu AI bị lỗi
        send_telegram(f"🌟 **Báo cáo {time_label}:**\n\n(Xin lỗi sếp, AI đang bận. Dưới đây là danh sách gốc)\n\n{task_text}")

def send_telegram(text: str):
    if not TELEGRAM_TOKEN or not TELEGRAM_CHAT_ID:
        return
    url = f"https://api.telegram.org/bot{TELEGRAM_TOKEN}/sendMessage"
    payload = {
        "chat_id": TELEGRAM_CHAT_ID,
        "text": text,
        "parse_mode": "Markdown"
    }
    requests.post(url, json=payload)

def run_job_1_day():
    asyncio.run(process_tasks(1, "Sáng (1 ngày tới)"))

def run_job_3_days():
    asyncio.run(process_tasks(3, "Chiều (3 ngày tới)"))

def run_job_7_days():
    asyncio.run(process_tasks(7, "Tối (7 ngày tới)"))

if __name__ == "__main__":
    print(f"[{datetime.now().strftime('%H:%M:%S')}] Thư ký ảo đã thức dậy. Đang chờ đến các khung giờ: 06:30, 13:20, 20:00...")
    
    # Hẹn giờ
    schedule.every().day.at("06:30").do(run_job_1_day)
    schedule.every().day.at("13:20").do(run_job_3_days)
    schedule.every().day.at("20:00").do(run_job_7_days)

    # Chạy nháp 1 lần ngay lập tức để kiểm tra xem hệ thống có hoạt động tốt không
    print("Test hệ thống: Chạy thử báo cáo 1 ngày...")
    asyncio.run(process_tasks(1, "TEST RUN"))

    # Vòng lặp vĩnh cửu
    while True:
        schedule.run_pending()
        time.sleep(30)
