-- Hẹn giờ báo cáo buổi sáng (1 ngày tới) vào 6h30 sáng (Giờ VN) tức là 23:30 UTC
SELECT cron.schedule(
  'report-morning',
  '30 23 * * *',
  $$
    select net.http_post(
      url:='https://fqighxeyxllgwmlccetq.supabase.co/functions/v1/daily-summary',
      headers:='{"Content-Type": "application/json"}'::jsonb,
      body:='{"days_ahead": 1, "time_label": "Buổi sáng"}'::jsonb
    );
  $$
);

-- Hẹn giờ báo cáo buổi chiều (3 ngày tới) vào 13h20 chiều (Giờ VN) tức là 06:20 UTC
SELECT cron.schedule(
  'report-afternoon',
  '20 6 * * *',
  $$
    select net.http_post(
      url:='https://fqighxeyxllgwmlccetq.supabase.co/functions/v1/daily-summary',
      headers:='{"Content-Type": "application/json"}'::jsonb,
      body:='{"days_ahead": 3, "time_label": "Buổi chiều"}'::jsonb
    );
  $$
);

-- Hẹn giờ báo cáo buổi tối (7 ngày tới) vào 20h00 tối (Giờ VN) tức là 13:00 UTC
SELECT cron.schedule(
  'report-evening',
  '0 13 * * *',
  $$
    select net.http_post(
      url:='https://fqighxeyxllgwmlccetq.supabase.co/functions/v1/daily-summary',
      headers:='{"Content-Type": "application/json"}'::jsonb,
      body:='{"days_ahead": 7, "time_label": "Buổi tối"}'::jsonb
    );
  $$
);
