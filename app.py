#!/usr/bin/env python3
"""
EDGE SIGHT - Modular Voice Assistant System
- Main AI Chat with voice assistant (speech → Gemini → speech)
- Diary Module with voice entry
- Emotional Support Module
- Medical Assistant Module
- Parental Control Module
- OCR Scanner with auto capture & voice
- Object Detection (OpenCV + FPGA YOLO)
- Settings Module
"""

from flask import Flask, jsonify, Response, send_from_directory, request
from dotenv import load_dotenv
import os, subprocess, threading, re, requests, speech_recognition as sr
import cv2, pytesseract, time
import sqlite3
from datetime import datetime

# ---------------------------------------------------------
# CONFIG
# ---------------------------------------------------------
load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
if not GEMINI_API_KEY:
    raise RuntimeError("GEMINI_API_KEY missing in .env")

GEN_API_URL = (
    "https://generativelanguage.googleapis.com/v1beta/models/"
    "gemini-2.0-flash:generateContent"
)

AUDIO_DEVICE = "plughw:0,0"
AUDIO_FILE = "/tmp/speech.wav"
PORT = 5000

# Database Path
DB_FILE = "/tmp/edge_sight.db"

# ------------- OCR Paths -------------
OCR_WORK_DIR = "/root/ocr_cam_app"
os.makedirs(OCR_WORK_DIR, exist_ok=True)
OCR_CAP_IMG = f"{OCR_WORK_DIR}/capture.jpg"
OCR_OUT_IMG = f"{OCR_WORK_DIR}/result.jpg"
OCR_TXT = f"{OCR_WORK_DIR}/ocr.txt"

# ------------- Object Detection Paths -------------
DET_WORK_DIR = "/root/senba/web_app"
os.makedirs(DET_WORK_DIR, exist_ok=True)
DET_CAP_IMG = f"{DET_WORK_DIR}/capture.jpg"
DET_OUT_IMG = f"{DET_WORK_DIR}/result.jpg"     # same as CAP (no boxes)
DETS_FILE = f"{DET_WORK_DIR}/detections.txt"

RUN_MODEL = "/root/VectorBlox-SDK-release-v2.0.3/example/soc-c/run-model"
MODEL = "/root/yolov8n_512x288.vnnx"
POST = "ULTRALYTICS"

# ---------------------------------------------------------
# STATE
# ---------------------------------------------------------
app = Flask(__name__)
recognizer = sr.Recognizer()

state_lock = threading.Lock()
is_recording = False
last_transcript = ""
last_reply = ""
reply_seq = 0
recorder_process = None

ocr_lock = threading.Lock()
detect_lock = threading.Lock()

# ---------------------------------------------------------
# HELPERS — COMMON
# ---------------------------------------------------------
def clean_text(t):
    return re.sub(r"[*_`#>-]+", "", t).strip()


def init_database():
    """Initialize SQLite database with required tables"""
    conn = sqlite3.connect(DB_FILE)
    cursor = conn.cursor()
    
    # Chat History Table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS chat_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            message TEXT NOT NULL,
            response TEXT NOT NULL,
            timestamp INTEGER NOT NULL
        )
    ''')
    
    # Diary Table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS diary (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            title TEXT,
            content TEXT NOT NULL,
            date TEXT NOT NULL,
            timestamp INTEGER NOT NULL
        )
    ''')
    
    # Emotion Log Table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS emotion_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            emotion TEXT NOT NULL,
            context TEXT,
            response TEXT,
            timestamp INTEGER NOT NULL
        )
    ''')
    
    # Medical Reminders Table
    cursor.execute('''
        CREATE TABLE IF NOT EXISTS medical_reminders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            medicine_name TEXT NOT NULL,
            dosage TEXT,
            frequency TEXT NOT NULL,
            time TEXT NOT NULL,
            start_date TEXT NOT NULL,
            end_date TEXT,
            active INTEGER NOT NULL DEFAULT 1
        )
    ''')
    
    conn.commit()
    conn.close()


def ask_gemini_text(text):
    headers = {"Content-Type": "application/json"}
    payload = {
        "contents": [{"parts": [{"text": text}]}],
        "generationConfig": {"temperature": 0.2, "maxOutputTokens": 400},
    }

    try:
        res = requests.post(
            GEN_API_URL + "?key=" + GEMINI_API_KEY,
            headers=headers,
            json=payload,
            timeout=25,
        )
        if res.status_code != 200:
            return f"Gemini Error: {res.text}"

        data = res.json()
        cand = data.get("candidates", [])
        if cand:
            parts = cand[0].get("content", {}).get("parts", [])
            msg = "".join(p.get("text", "") for p in parts)
            return clean_text(msg)

        return "No reply from Gemini."
    except Exception as e:
        return f"Exception: {e}"


def safe_remove(p):
    try:
        if os.path.exists(p):
            os.remove(p)
    except Exception:
        pass


# ---------------------------------------------------------
# CAMERA SETTINGS (same values for OCR + DETECT)
# ---------------------------------------------------------
def apply_camera_settings():
    cmds = [
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=auto_exposure=1"],
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=exposure_time_absolute=250"],
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=gain=0"],
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=brightness=0"],
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=contrast=32"],
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=gamma=150"],
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=backlight_compensation=0"],
        ["v4l2-ctl", "-d", "/dev/video0", "--set-ctrl=white_balance_automatic=1"],
    ]
    for c in cmds:
        subprocess.run(c, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


# ---------------------------------------------------------
# OCR HELPERS (GStreamer capture)
# ---------------------------------------------------------
def ocr_capture_frame():
    """Capture single frame for OCR using GStreamer pipeline."""
    apply_camera_settings()

    gst_cmd = (
        "gst-launch-1.0 -e "
        "v4l2src device=/dev/video0 num-buffers=1 ! "
        "image/jpeg,width=640,height=480 ! "
        "jpegdec ! jpegenc ! "
        f"filesink location={OCR_CAP_IMG}"
    )
    os.system(gst_cmd)

    if not os.path.exists(OCR_CAP_IMG):
        print("[ERROR] OCR capture failed")
        return False

    os.system(f"cp {OCR_CAP_IMG} {OCR_OUT_IMG}")
    return True


def preprocess_for_ocr():
    img = cv2.imread(OCR_CAP_IMG)
    if img is None:
        return None

    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    gray = cv2.resize(gray, None, fx=1.5, fy=1.5)
    gray = cv2.GaussianBlur(gray, (3, 3), 0)

    _, th = cv2.threshold(
        gray, 0, 255,
        cv2.THRESH_BINARY + cv2.THRESH_OTSU
    )
    return th


def run_ocr(img_bin):
    text = pytesseract.image_to_string(
        img_bin,
        lang="eng",
        config="--oem 3 --psm 6"
    )
    open(OCR_TXT, "w").write(text)
    return text


# ---------------------------------------------------------
# OBJECT DETECTION HELPERS (OpenCV + FPGA YOLO — your code)
# ---------------------------------------------------------
DET_RE = re.compile(
    r"([A-Za-z0-9_]+)"
    r"(?:\s+(\d*\.\d+|\d+))?"
    r".*?(\d+)[,\s]+(\d+)[,\s]+(\d+)[,\s]+(\d+)",
    re.MULTILINE
)


def parse_detections(output):
    dets = []
    for cls, conf, x, y, w, h in DET_RE.findall(output):
        conf = float(conf) if conf else 1.0
        dets.append((cls, conf, int(x), int(y), int(w), int(h)))
    return dets


def detect_capture_frame():
    """Capture single frame for object detection using your OpenCV code."""
    apply_camera_settings()

    cap = cv2.VideoCapture(0, cv2.CAP_V4L2)
    cap.set(cv2.CAP_PROP_FOURCC, cv2.VideoWriter_fourcc(*"MJPG"))
    cap.set(cv2.CAP_PROP_FRAME_WIDTH, 640)
    cap.set(cv2.CAP_PROP_FRAME_HEIGHT, 480)

    time.sleep(0.08)
    ret, frame = cap.read()
    cap.release()

    if not ret:
        print("[ERROR] Detect: camera capture failed")
        return False

    cv2.imwrite(DET_CAP_IMG, frame, [int(cv2.IMWRITE_JPEG_QUALITY), 90])
    cv2.imwrite(DET_OUT_IMG, frame, [int(cv2.IMWRITE_JPEG_QUALITY), 90])
    return True


def run_fpga_inference(img):
    try:
        out = subprocess.check_output(
            [RUN_MODEL, MODEL, img, POST],
            stderr=subprocess.STDOUT,
            timeout=20
        ).decode()
        return out
    except Exception as e:
        print("[ERROR] FPGA inference failed:", e)
        return ""


# ---------------------------------------------------------
# AUDIO PROCESSING (CHATBOT)
# ---------------------------------------------------------
def process_audio():
    global last_transcript, last_reply, reply_seq

    if not os.path.exists(AUDIO_FILE):
        with state_lock:
            last_transcript = ""
            last_reply = "No audio recorded."
            reply_seq += 1
        return

    # Speech → Text
    try:
        with sr.AudioFile(AUDIO_FILE) as src:
            audio = recognizer.record(src)
            text = recognizer.recognize_google(audio)
    except Exception as e:
        with state_lock:
            last_transcript = ""
            last_reply = f"STT Error: {e}"
            reply_seq += 1
        safe_remove(AUDIO_FILE)
        return

    with state_lock:
        last_transcript = text

    # Text → Gemini
    reply = ask_gemini_text(text)

    with state_lock:
        last_reply = reply
        reply_seq += 1

    safe_remove(AUDIO_FILE)


# ---------------------------------------------------------
# ROUTES — AUDIO CONTROL
# ---------------------------------------------------------
@app.route("/start")
def start_record():
    global is_recording, recorder_process

    with state_lock:
        if is_recording:
            return jsonify({"status": "already_recording"})
        is_recording = True
        safe_remove(AUDIO_FILE)

        recorder_process = subprocess.Popen(
            ["arecord", "-D", AUDIO_DEVICE, "-f", "S16_LE", "-r", "16000", "-c", "1", AUDIO_FILE],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )

    return jsonify({"status": "recording_started"})


@app.route("/stop")
def stop_record():
    global is_recording, recorder_process

    with state_lock:
        if not is_recording:
            return jsonify({"status": "not_recording"})
        is_recording = False
        proc = recorder_process
        recorder_process = None

    if proc:
        try:
            proc.terminate()
            proc.wait(timeout=2)
        except Exception:
            proc.kill()

    process_audio()
    return jsonify({"status": "recording_stopped"})


@app.route("/upload_audio", methods=["POST"])
def upload_audio():
    """Handle audio upload from mobile app"""
    if 'audio' not in request.files:
        return jsonify({"error": "No audio file"}), 400
    
    audio_file = request.files['audio']
    if audio_file.filename == '':
        return jsonify({"error": "Empty filename"}), 400
    
    # Save uploaded audio
    safe_remove(AUDIO_FILE)
    audio_file.save(AUDIO_FILE)
    
    # Process the audio
    process_audio()
    
    return jsonify({"status": "success"})


@app.route("/get_latest")
def get_latest():
    with state_lock:
        return jsonify({
            "seq": reply_seq,
            "transcript": last_transcript,
            "reply": last_reply
        })


@app.route("/status")
def status():
    with state_lock:
        return jsonify({"is_recording": is_recording, "seq": reply_seq})


# ---------------------------------------------------------
# ROUTES — MAIN / OCR / DETECT (serve external HTML files)
# ---------------------------------------------------------
@app.route("/")
def home():
    # Serve ui.html from current directory
    return send_from_directory(".", "ui.html")


@app.route("/ocr")
def ocr_page():
    with ocr_lock:
        safe_remove(OCR_CAP_IMG)
        safe_remove(OCR_OUT_IMG)
        safe_remove(OCR_TXT)
    return send_from_directory(".", "ocr.html")


@app.route("/detect")
def detect_page():
    with detect_lock:
        safe_remove(DET_CAP_IMG)
        safe_remove(DET_OUT_IMG)
        safe_remove(DETS_FILE)
    return send_from_directory(".", "detect.html")


# ----- OCR ROUTES -----
@app.route("/ocr_capture")
def ocr_capture():
    with ocr_lock:
        if not ocr_capture_frame():
            return "Capture failed", 500

        img_bin = preprocess_for_ocr()
        if img_bin is None:
            return "Preprocess failed", 500

        run_ocr(img_bin)
        return "OK"


@app.route("/ocr_result.jpg")
def ocr_result_img():
    if os.path.exists(OCR_OUT_IMG):
        return Response(open(OCR_OUT_IMG, "rb").read(), mimetype="image/jpeg")
    return "No image", 404


@app.route("/ocr_text")
def ocr_text_route():
    if os.path.exists(OCR_TXT):
        return open(OCR_TXT).read()
    return ""


# ----- OBJECT DETECTION ROUTES -----
@app.route("/detect_capture")
def detect_capture():
    with detect_lock:
        if not detect_capture_frame():
            return "Capture failed", 500

        # Run FPGA YOLO inference
        output = run_fpga_inference(DET_CAP_IMG)

        # Parse detections: list of tuples (class, conf, x, y, w, h)
        dets = parse_detections(output)

        # -------------------------------
        # NEW: COUNT EACH DETECTED CLASS
        # -------------------------------
        if dets:
            from collections import Counter

            cls_list = [d[0] for d in dets]      # extract class names
            counts = Counter(cls_list)           # count occurrences

            # Format like: "3 person, 2 chair"
            det_text = ", ".join([f"{counts[c]} {c}" for c in counts])
        else:
            det_text = "No object detected"

        # Save result text
        with open(DETS_FILE, "w") as f:
            f.write(det_text)

        return "OK"


@app.route("/detect_result.jpg")
def detect_result_img():
    if os.path.exists(DET_OUT_IMG):
        return Response(open(DET_OUT_IMG, "rb").read(), mimetype="image/jpeg")
    return "No image", 404


@app.route("/det_text")
def det_text_route():
    if os.path.exists(DETS_FILE):
        return open(DETS_FILE).read()
    return ""


# ---------------------------------------------------------
# MAIN
# ---------------------------------------------------------
if __name__ == "__main__":
    # Initialize database on startup
    init_database()
    print(f"\nEDGE SIGHT Modular System running at http://0.0.0.0:{PORT}\n")
    print("Modules: Chat, Diary, Emotional, Medical, Parental, OCR, Detection, Settings\n")
    app.run(host="0.0.0.0", port=PORT, debug=False)
