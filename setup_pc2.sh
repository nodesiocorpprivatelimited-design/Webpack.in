#!/bin/bash
echo "Setting up MQTT Dashboard on PC 2..."

# Create the HTML file for PC 2
cat > index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Distance Sensor Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; background-color: #f5f5f5; }
        .container { background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .status { padding: 10px; border-radius: 4px; margin-bottom: 20px; font-weight: bold; }
        .connected { background-color: #d4edda; color: #155724; }
        .disconnected { background-color: #f8d7da; color: #721c24; }
        .connecting { background-color: #fff3cd; color: #856404; }
        .messages { border: 1px solid #ddd; height: 400px; overflow-y: auto; padding: 10px; background-color: #f8f9fa; border-radius: 4px; }
        .message { padding: 8px; margin-bottom: 8px; border-left: 3px solid #007bff; background-color: white; border-radius: 4px; }
        .timestamp { color: #666; font-size: 0.9em; }
        .topic { font-weight: bold; color: #007bff; }
        .payload { margin-top: 5px; font-family: monospace; }
        button { background-color: #007bff; color: white; border: none; padding: 10px 20px; border-radius: 4px; cursor: pointer; margin-right: 10px; }
        button:hover { background-color: #0056b3; }
        button:disabled { background-color: #6c757d; cursor: not-allowed; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Distance Sensor Dashboard (PC 2)</h1>
        <div id="status" class="status disconnected">Disconnected</div>
        <div>
            <button id="connectBtn" onclick="connect()">Connect</button>
            <button id="disconnectBtn" onclick="disconnect()" disabled>Disconnect</button>
            <button onclick="clearMessages()">Clear Messages</button>
        </div>
        <div style="display: flex; gap: 20px; margin: 20px 0;">
            <div style="background: #e3f2fd; padding: 15px; border-radius: 8px; flex: 1;">
                <h4 style="margin: 0 0 10px 0; color: #1976d2;">Current Distance</h4>
                <div id="currentDistance" style="font-size: 2em; font-weight: bold; color: #1976d2;">-- cm</div>
            </div>
            <div style="background: #f3e5f5; padding: 15px; border-radius: 8px; flex: 1;">
                <h4 style="margin: 0 0 10px 0; color: #7b1fa2;">MQTT Broker</h4>
                <div style="font-size: 1.2em; color: #7b1fa2;">192.168.31.218:9002</div>
            </div>
        </div>
        <h3>Distance Sensor Data:</h3>
        <div id="messages" class="messages">
            <div style="color: #666; text-align: center; padding: 20px;">No messages yet. Click Connect to start receiving data.</div>
        </div>
    </div>
    <script src="https://unpkg.com/mqtt@4.3.7/dist/mqtt.min.js"></script>
    <script>
        let client = null;
        const statusEl = document.getElementById('status');
        const messagesEl = document.getElementById('messages');
        const connectBtn = document.getElementById('connectBtn');
        const disconnectBtn = document.getElementById('disconnectBtn');
        
        const brokerUrl = 'ws://192.168.31.218:9002';
        const topic = 'Hi/Status';
        
        function updateStatus(message, className) {
            statusEl.textContent = message;
            statusEl.className = `status ${className}`;
            console.log(`Status: ${message}`);
        }
        
        function updateDistanceDisplay(distance) {
            const currentDistanceEl = document.getElementById('currentDistance');
            if (currentDistanceEl) {
                currentDistanceEl.textContent = `${distance} cm`;
            }
        }
        
        function addMessage(topic, payload) {
            const timestamp = new Date().toLocaleTimeString();
            const messageDiv = document.createElement('div');
            messageDiv.className = 'message';
            messageDiv.innerHTML = `
                <div class="timestamp">${timestamp}</div>
                <div class="topic">Topic: ${topic}</div>
                <div class="payload">${payload}</div>
            `;
            if (messagesEl.firstChild) {
                messagesEl.insertBefore(messageDiv, messagesEl.firstChild);
            } else {
                messagesEl.appendChild(messageDiv);
            }
            while (messagesEl.children.length > 50) {
                messagesEl.removeChild(messagesEl.lastChild);
            }
        }
        
        function connect() {
            if (client && client.connected) return;
            updateStatus('Connecting to PC 1...', 'connecting');
            connectBtn.disabled = true;
            
            client = mqtt.connect(brokerUrl, {
                clientId: 'pc2_dashboard_' + Math.random().toString(16).substr(2, 8),
                keepalive: 30,
                reconnectPeriod: 5000,
                connectTimeout: 10000
            });
            
            client.on('connect', function() {
                updateStatus('Connected to PC 1 MQTT broker', 'connected');
                connectBtn.disabled = true;
                disconnectBtn.disabled = false;
                
                client.subscribe(topic, function(err) {
                    if (!err) {
                        addMessage('system', `✅ Subscribed to ${topic} on PC 1`);
                    }
                });
            });
            
            client.on('message', function(receivedTopic, message) {
                const payload = message.toString();
                console.log(`Received: ${receivedTopic} -> ${payload}`);
                
                try {
                    const data = JSON.parse(payload);
                    if (data.distance !== undefined) {
                        updateDistanceDisplay(data.distance);
                    }
                } catch (e) {
                    const distance = parseFloat(payload);
                    if (!isNaN(distance)) {
                        updateDistanceDisplay(distance);
                    }
                }
                
                addMessage(receivedTopic, payload);
            });
            
            client.on('error', function(error) {
                updateStatus(`Connection error: ${error.message}`, 'disconnected');
                connectBtn.disabled = false;
                disconnectBtn.disabled = true;
            });
            
            client.on('close', function() {
                updateStatus('Disconnected from PC 1', 'disconnected');
                connectBtn.disabled = false;
                disconnectBtn.disabled = true;
            });
        }
        
        function disconnect() {
            if (client) {
                client.end();
                client = null;
            }
        }
        
        function clearMessages() {
            messagesEl.innerHTML = '<div style="color: #666; text-align: center; padding: 20px;">Messages cleared.</div>';
        }
    </script>
</body>
</html>
EOF

echo "✅ Created index.html for PC 2"
echo "🚀 Starting HTTP server..."
python3 -m http.server 8000