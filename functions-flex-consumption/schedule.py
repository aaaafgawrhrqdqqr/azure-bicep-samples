# 放置時間を変えて 3 つのアプリを同時に呼ぶ（使い方: python schedule.py 5 10 20）
import sys, time, subprocess
for m in sys.argv[1:]:
    time.sleep(float(m) * 60)
    subprocess.run([sys.executable, "-X", "utf8", "probe.py", f"idle{m}m", "2", "1"])
print("done", flush=True)
