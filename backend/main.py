from flask import Flask, request, jsonify
from flask_cors import CORS
import serial
import threading
import time
import json
import os
from datetime import datetime

app = Flask(__name__)
CORS(app)

# --- CONFIGURATION ---
PORT = "COM7"
BAUD = 115200
SCHEDULE_FILE = "schedules.json"
HISTORY_FILE = "history.json"

# Thread-safe variables
state = {
    "weight": 0.0,
    "isFeeding": False,
    "connected": False,
}
state_lock = threading.Lock()
serial_lock = threading.Lock()
ser = None

# --- PERSISTENCE ---
def load_data(file_path, default):
    if os.path.exists(file_path):
        try:
            with open(file_path, 'r') as f:
                return json.load(f)
        except:
            return default
    return default

def save_data(file_path, data):
    with open(file_path, 'w') as f:
        json.dump(data, f, indent=4)

schedules = load_data(SCHEDULE_FILE, [])
history = load_data(HISTORY_FILE, [])
data_lock = threading.Lock()

# --- SERIAL LOGIC ---
def init_serial():
    global ser
    while True:
        try:
            with serial_lock:
                ser = serial.Serial(PORT, BAUD, timeout=1)
                print(f"[SERIAL] Connected to {PORT}")
            with state_lock:
                state["connected"] = True
            break
        except Exception:
            with state_lock:
                state["connected"] = False
            print(f"[SERIAL] Retrying connection to {PORT}...")
            time.sleep(2)

def record_feeding(amount):
    global history
    entry = {
        "timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "amount": round(amount, 1)
    }
    with data_lock:
        history.append(entry)
        # Keep only last 100 entries
        if len(history) > 100:
            history = history[-100:]
        save_data(HISTORY_FILE, history)
    print(f"[LOG] Recorded feeding: {amount}g")

def serial_reader():
    global ser
    last_feeding_state = False
    while True:
        if ser and ser.is_open:
            try:
                if ser.in_waiting > 0:
                    line = ser.readline().decode('utf-8', errors='ignore').strip()
                    if not line: continue
                    
                    if "DATA:" in line:
                        data_part = line.split("DATA:")[1]
                        parts = data_part.split(",")
                        new_weight = state["weight"]
                        new_feeding = state["isFeeding"]
                        
                        for p in parts:
                            if "weight=" in p: new_weight = float(p.split("=")[1])
                            if "feeding=" in p: new_feeding = p.split("=")[1] == "1"
                        
                        # Detect feeding completion to record history
                        if last_feeding_state and not new_feeding:
                            record_feeding(new_weight)
                            
                        last_feeding_state = new_feeding
                        with state_lock:
                            state["weight"] = new_weight
                            state["isFeeding"] = new_feeding
                            
                    elif "MSG:" in line:
                        print(f"[NODE]: {line.replace('MSG:', '')}")
            except:
                with state_lock: state["connected"] = False
        time.sleep(0.01)

# --- SCHEDULER LOGIC ---
def scheduler_worker():
    last_check_minute = ""
    while True:
        now = datetime.now()
        current_time = now.strftime("%H:%M") # 24h format
        
        if current_time != last_check_minute:
            last_check_minute = current_time
            with data_lock:
                for sch in schedules:
                    if sch.get("isEnabled", True) and sch.get("time") == current_time:
                        print(f"[SCHEDULER] Triggering feed: {sch['label']} ({sch['amount']}g)")
                        trigger_feed(sch['amount'])
        
        time.sleep(30)

def trigger_feed(amount):
    with serial_lock:
        if ser and ser.is_open:
            ser.write(f"START:{amount}\n".encode())

# --- API ENDPOINTS ---
@app.route('/api/status', methods=['GET'])
def get_status():
    with state_lock:
        return jsonify({
            "weight": state["weight"],
            "isFeeding": state["isFeeding"],
            "connected": state["connected"]
        })

@app.route('/api/feed', methods=['POST'])
def manual_feed():
    data = request.json
    amount = data.get('targetWeight', 250)
    trigger_feed(amount)
    return jsonify({"message": "Started manual feed"})

@app.route('/api/stop', methods=['POST'])
def stop_feeding():
    with serial_lock:
        if ser and ser.is_open:
            ser.write(b"STOP\n")
            return jsonify({"message": "Stopped"})
    return jsonify({"error": "Offline"}), 500

@app.route('/api/tare', methods=['POST'])
def tare():
    with serial_lock:
        if ser and ser.is_open:
            ser.write(b"TARE\n")
    return jsonify({"message": "Tared"})

@app.route('/api/calibrate', methods=['POST'])
def calibrate():
    data = request.json
    known_weight = data.get('knownWeight', 500)
    # This is a bit complex to do automatically without raw data, 
    # so we'll just send a command that the developer can use to adjust factor
    # For now, let's just support a raw 'SET_SCALE' command if provided
    factor = data.get('factor')
    if factor:
        with serial_lock:
            if ser and ser.is_open:
                ser.write(f"SET_SCALE:{factor}\n".encode())
                return jsonify({"message": f"Calibration factor set to {factor}"})
    return jsonify({"error": "Factor required"}), 400

# Schedule Endpoints
@app.route('/api/schedules', methods=['GET', 'POST'])
def handle_schedules():
    global schedules
    if request.method == 'GET':
        return jsonify(schedules)
    
    if request.method == 'POST':
        new_sch = request.json # Expects list or single
        with data_lock:
            schedules = new_sch if isinstance(new_sch, list) else [new_sch]
            save_data(SCHEDULE_FILE, schedules)
        return jsonify(schedules)

@app.route('/api/history', methods=['GET'])
def get_history():
    return jsonify(history)

@app.route('/api/health', methods=['GET'])
def health():
    with state_lock:
        return jsonify({"status": "Online", "mcuConnected": state["connected"]})

if __name__ == '__main__':
    threading.Thread(target=init_serial, daemon=True).start()
    threading.Thread(target=serial_reader, daemon=True).start()
    threading.Thread(target=scheduler_worker, daemon=True).start()
    
    print("=" * 40)
    print("  SmartFeed Pro - Functional Backend")
    print(f"  Port: {PORT} | Schedules Active")
    print("=" * 40)
    
    app.run(host='0.0.0.0', port=5000)
