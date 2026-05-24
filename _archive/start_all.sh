#!/bin/bash
pkill -f "python main.py" || true
sleep 2

cd /home/szmyt/server-services
source .venv/bin/activate

# Start researchOS
cd /home/szmyt/server-services/researchOS
nohup python main.py > dashboard.log 2>&1 &

# Start healthOS
cd /home/szmyt/server-services/healthOS
nohup python main.py > healthos.log 2>&1 &

# Start codingOS
cd /home/szmyt/server-services/codingOS
nohup python main.py > dashboard.log 2>&1 &

sleep 3
ps aux | grep "python main.py" | grep -v grep
