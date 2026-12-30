# Raspberry Pi Setup Guide

## Hardware Requirements

- Raspberry Pi (3, 4, or 5 recommended)
- RFID Reader (MFRC522 RC522 or Adafruit PN532)
- Micro SD Card (32GB recommended)
- Power supply (5V 2.5A+)
- Network connection (Wi-Fi or Ethernet)

## RFID Reader Wiring

### MFRC522 RC522 via SPI

| MFRC522 | Raspberry Pi GPIO |
|---------|-------------------|
| VCC     | 3.3V (Pin 1)      |
| GND     | GND (Pin 6)       |
| SDA     | GPIO 8 (Pin 24)   |
| SCK     | GPIO 11 (Pin 23)  |
| MOSI    | GPIO 10 (Pin 19)  |
| MISO    | GPIO 9 (Pin 21)   |
| IRQ     | GPIO 7 (Pin 26)   |

### Adafruit PN532 via I2C

| PN532   | Raspberry Pi GPIO |
|---------|-------------------|
| VCC     | 3.3V (Pin 1)      |
| GND     | GND (Pin 6)       |
| SDA     | GPIO 2 (Pin 3)    |
| SCL     | GPIO 3 (Pin 5)    |

## Software Installation

### 1. Update System

```bash
sudo apt-get update
sudo apt-get upgrade -y
```

### 2. Enable SPI/I2C (if using RFID reader via SPI/I2C)

```bash
sudo raspi-config
# Navigate to: Interface Options → SPI/I2C → Enable
```

### 3. Install Python and pip

```bash
sudo apt-get install python3 python3-pip python3-dev python3-venv git -y
```

### 4. Clone NAVYA-RFID Repository

```bash
cd ~
git clone https://github.com/your-org/NAVYA-RFID.git
cd NAVYA-RFID
```

### 5. Set up Python Virtual Environment

```bash
cd collector
python3 -m venv venv
source venv/bin/activate
```

### 6. Install Dependencies

```bash
pip install --upgrade pip
pip install -r requirements.txt

# For MFRC522
pip install mfrc522

# For PN532
pip install pn532
```

### 7. Configure Environment

```bash
cp .env.example .env
nano .env
```

Update the following:
```
MQTT_BROKER=your-server-ip
MQTT_PORT=1883
API_BASE_URL=http://your-server-ip:8000
API_TOKEN=your-api-token
RFID_READER_TYPE=mfrc522  # or pn532
```

### 8. Set up Tag Mapping

Edit `tag_mapping.json` with your RFID tag UIDs and medicine IDs:

```json
{
  "AA:BB:CC:DD": 1,
  "EE:FF:00:11": 2,
  "22:33:44:55": 3
}
```

### 9. Test the Collector

```bash
source venv/bin/activate
python rfid_collector.py
```

### 10. Set up Systemd Service

Create `/etc/systemd/system/navya-collector.service`:

```bash
sudo nano /etc/systemd/system/navya-collector.service
```

Copy the following content:

```ini
[Unit]
Description=NAVYA-RFID Collector Service
After=network.target

[Service]
Type=simple
User=pi
WorkingDirectory=/home/pi/NAVYA-RFID/collector
Environment="PATH=/home/pi/NAVYA-RFID/collector/venv/bin"
ExecStart=/home/pi/NAVYA-RFID/collector/venv/bin/python rfid_collector.py
Restart=on-failure
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

### 11. Enable and Start Service

```bash
sudo systemctl daemon-reload
sudo systemctl enable navya-collector
sudo systemctl start navya-collector
```

### 12. Check Service Status

```bash
sudo systemctl status navya-collector
sudo journalctl -u navya-collector -f
```

## Troubleshooting

### RFID Reader Not Detected

1. Check wiring connections
2. Verify SPI/I2C is enabled: `sudo raspi-config`
3. Test with SPI/I2C tools:
   ```bash
   sudo apt-get install python3-smbus i2c-tools -y
   i2cdetect -y 1
   ```

### Cannot Connect to MQTT Broker

1. Verify broker is running: `docker-compose ps`
2. Check firewall rules: `sudo ufw allow 1883`
3. Test connection: `telnet broker-ip 1883`

### Authentication Failed

1. Verify API token is correct
2. Check token expiration
3. Ensure server is reachable: `curl http://server-ip:8000/health`

### Service Not Starting

1. Check logs: `sudo journalctl -u navya-collector -n 50`
2. Verify Python path: `which python3`
3. Check permissions on collector directory

## Performance Optimization

### Increase Read Frequency

Edit `.env`:
```
RFID_READ_INTERVAL=0.5  # seconds
```

### Optimize Polling

Adjust in `rfid_collector.py`:
```python
time.sleep(0.5)  # Reduce sleep time for faster polling
```

## Security

### Set Static IP

Edit `/etc/dhcpcd.conf`:
```
interface wlan0
static ip_address=192.168.1.100/24
static routers=192.168.1.1
static domain_name_servers=8.8.8.8 8.8.4.4
```

### Firewall

```bash
sudo ufw enable
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 1883  # MQTT
sudo ufw allow 8000  # API (if on same network)
```

### SSH Hardening

1. Change default password
2. Disable root login
3. Use SSH keys instead of passwords

## Monitoring

### Check Collector Status

```bash
systemctl status navya-collector
```

### View Recent Logs

```bash
sudo journalctl -u navya-collector -n 20
```

### Monitor System Resources

```bash
top
htop  # if installed
```

## Backup Configuration

```bash
# Backup collector configuration
tar -czf ~/navya-collector-backup.tar.gz ~/NAVYA-RFID/collector/

# Backup to external location
scp ~/navya-collector-backup.tar.gz user@backup-server:/backups/
```

## Useful Commands

```bash
# Restart service
sudo systemctl restart navya-collector

# Stop service
sudo systemctl stop navya-collector

# Check if service is running
ps aux | grep rfid_collector

# Test MQTT connection
mosquitto_sub -h broker-ip -t medicine/tags

# Restart Pi
sudo reboot

# Shutdown Pi
sudo shutdown -h now
```
