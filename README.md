# Distance Sensor Dashboard

A professional web-based dashboard for monitoring IoT distance sensors via MQTT over WebSockets.

## Features

- **Real-time Monitoring**: Live distance sensor data display
- **MQTT Integration**: Connects to MQTT brokers via WebSocket
- **Data Logging**: Automatic data logging every minute
- **Excel Export**: Download sensor data as CSV files
- **Responsive Design**: Works on desktop and mobile devices
- **Professional UI**: Clean white and gray interface

## Quick Start

1. **Start HTTP Server**:
   ```bash
   python3 -m http.server 8000
   ```

2. **Open Dashboard**:
   Navigate to `http://localhost:8000`

3. **Configure MQTT**:
   - Default broker: `wss://broker.hivemq.com:8884/mqtt`
   - Default topic: `UL/Status`
   - Update in `index.html` if needed

## MQTT Configuration

### For HiveMQ Public Broker:
- **WebSocket URL**: `wss://broker.hivemq.com:8884/mqtt`
- **Topic**: `UL/Status`
- **Authentication**: None required

### For Local Mosquitto:
1. Configure `mosquitto.conf`:
   ```
   port 1883
   listener 9001
   protocol websockets
   allow_anonymous true
   ```

2. Update dashboard:
   ```javascript
   const brokerUrl = 'ws://localhost:9001';
   ```

## Data Format

The dashboard expects distance data in these formats:

**JSON Format**:
```json
{"distance": 25.4}
```

**Plain Number**:
```
25.4
```

## Files

- `index.html` - Main dashboard interface
- `mosquitto.conf` - Local MQTT broker configuration
- `debug_mqtt.html` - Connection testing tool
- `test_mqtt.html` - Simple MQTT test page
- `setup_pc2.sh` - Multi-PC setup script

## Testing

### Send Test Data:
```bash
# Using mosquitto_pub
mosquitto_pub -h broker.hivemq.com -t UL/Status -m '{"distance": 30.5}'

# Using MQTT.fx
Topic: UL/Status
Message: {"distance": 25.4}
```

### Debug Connection:
Open `debug_mqtt.html` to test multiple broker connections.

## Features

### Real-time Display
- Current distance reading
- Last update timestamp
- Connection status indicator

### Data Management
- Automatic logging every 60 seconds
- Persistent storage in browser
- CSV export functionality
- Data clearing options

### Professional Interface
- Clean white and gray design
- Responsive layout
- Hover effects and animations
- Status indicators with colors

## Browser Compatibility

- Chrome/Chromium (recommended)
- Firefox
- Safari
- Edge

## Troubleshooting

### Connection Issues:
1. Check broker URL and port
2. Verify WebSocket support
3. Test with debug tool
4. Check browser console for errors

### No Data Received:
1. Verify topic name matches
2. Check data format
3. Test with MQTT.fx or mosquitto_pub
4. Ensure device publishes to correct broker

## License

MIT License - Feel free to use and modify.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

---

**Built with**: HTML5, CSS3, JavaScript, MQTT.js
**Author**: IoT Dashboard Team
**Version**: 1.0.0