from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from threading import Lock
import json
import random

from paho.mqtt import client as mqtt

HOST = "0.0.0.0"
PORT = 8080
BROKER = "broker.hivemq.com"
MQTT_PORT = 1883
TOPIC = "iot_flutter_lab4/ignat/temperature"
CACHE_FILE = Path(__file__).with_name("temperature_data.json")

latest_report = None
report_lock = Lock()


def make_report(temperature):
    return {
        "location": "Living Room",
        "temperature": float(temperature),
        "unit": "C",
        "updatedAt": datetime.now(timezone.utc).isoformat(),
        "windSpeed": 0.0,
    }


def parse_temperature(payload):
    text = payload.strip()
    try:
        data = json.loads(text)
    except json.JSONDecodeError:
        return float(text)

    if isinstance(data, dict):
        return float(data["temperature"])
    return float(data)


def save_report(report):
    with CACHE_FILE.open("w", encoding="utf-8") as file:
        json.dump(report, file, indent=2)


def load_cached_report():
    if not CACHE_FILE.exists():
        return None

    with CACHE_FILE.open("r", encoding="utf-8") as file:
        return json.load(file)


def on_connect(client, userdata, flags, reason_code, properties=None):
    print(f"MQTT connected: {reason_code}")
    client.subscribe(TOPIC)
    print(f"Subscribed to topic: {TOPIC}")


def on_message(client, userdata, message):
    global latest_report
    payload = message.payload.decode("utf-8")
    report = make_report(parse_temperature(payload))

    with report_lock:
        latest_report = report
        save_report(report)

    print(f"Received MQTT data: {payload}")


def start_mqtt_listener():
    client_id = f"lab5_backend_{random.randint(1000, 9999)}"
    client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id)
    client.on_connect = on_connect
    client.on_message = on_message
    client.connect(BROKER, MQTT_PORT, keepalive=60)
    client.loop_start()
    return client


def read_report():
    with report_lock:
        if latest_report is not None:
            return latest_report

    return load_cached_report()


class TemperatureHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/temperature/latest":
            self.send_error(404, "Not found")
            return

        report = read_report()
        if report is None:
            self.send_error(503, "No MQTT temperature received yet")
            return

        self.respond_json(report)

    def respond_json(self, data):
        payload = json.dumps(data).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)


if __name__ == "__main__":
    mqtt_client = start_mqtt_listener()
    print(f"Backend running at http://localhost:{PORT}")
    try:
        HTTPServer((HOST, PORT), TemperatureHandler).serve_forever()
    finally:
        mqtt_client.loop_stop()
        mqtt_client.disconnect()
