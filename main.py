import os
import time
import socket
from flask import Flask, render_template, Response, jsonify
import mss
import mss.tools
from PIL import Image
import io
import threading

app = Flask(__name__)

# Global variable to store current monitor index
# 0 = All monitors (mss standard)
# 1 = First monitor
# 2 = Second monitor, etc.
current_monitor_idx = 1 

def get_local_ip():
    """Get the local IP address of this computer."""
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        ip = s.getsockname()[0]
        s.close()
        return ip
    except Exception:
        return "127.0.0.1"

def gen_frames():
    """Generate MJPEG frames."""
    with mss.mss() as sct:
        while True:
            # Get the selected monitor
            monitors = sct.monitors
            idx = current_monitor_idx
            
            # Boundary check
            if idx >= len(monitors):
                idx = 1
            
            monitor = monitors[idx]
            
            # Capture the screen
            sct_img = sct.grab(monitor)
            
            # Convert to PIL Image
            img = Image.frombytes("RGB", sct_img.size, sct_img.bgra, "raw", "BGRX")
            
            # Optional: Resize to reduce bandwidth if needed
            # img = img.resize((1280, 720), Image.Resampling.LANCZOS)
            
            # Compress to JPEG
            buffer = io.BytesIO()
            img.save(buffer, format="JPEG", quality=70)
            frame = buffer.getvalue()
            
            yield (b'--frame\r\n'
                   b'Content-Type: image/jpeg\r\n\r\n' + frame + b'\r\n')
            
            # Small delay to reduce CPU usage
            time.sleep(0.05)

@app.route('/')
def index():
    """Main viewer page."""
    return render_template('index.html', ip=get_local_ip())

@app.route('/video_feed')
def video_feed():
    """Route for the MJPEG stream."""
    return Response(gen_frames(),
                    mimetype='multipart/x-mixed-replace; boundary=frame')

@app.route('/monitors')
def list_monitors():
    """List available monitors."""
    with mss.mss() as sct:
        return jsonify(sct.monitors)

@app.route('/set_monitor/<int:idx>')
def set_monitor(idx):
    """Change which monitor is being streamed."""
    global current_monitor_idx
    with mss.mss() as sct:
        if 0 <= idx < len(sct.monitors):
            current_monitor_idx = idx
            return jsonify({"status": "success", "monitor": idx})
    return jsonify({"status": "error", "message": "Invalid monitor index"}), 400

if __name__ == '__main__':
    # Print instructions
    ip = get_local_ip()
    port = 5000
    print(f"==========================================")
    print(f"  Local PC Monitor Service")
    print(f"  Browser URL: http://{ip}:{port}")
    print(f"==========================================")
    
    # Run server
    # host='0.0.0.0' is crucial for LAN access
    app.run(host='0.0.0.0', port=port, threaded=True, debug=False)
