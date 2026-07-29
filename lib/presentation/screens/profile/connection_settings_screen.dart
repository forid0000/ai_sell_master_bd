import 'package:flutter/material.dart';

class ConnectionSettingsScreen extends StatefulWidget {
  const ConnectionSettingsScreen({super.key});

  @override
  State<ConnectionSettingsScreen> createState() => _ConnectionSettingsScreenState();
}

class _ConnectionSettingsScreenState extends State<ConnectionSettingsScreen> {
  bool _isFbConnected = false;
  bool _isWaConnected = false;
  String _waNumber = "";

  void _connectFacebook() {
    // Simulate Facebook OAuth Login
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Facebook Login"),
        content: const Text("Connect your Facebook Business Page to AI Sell Master BD?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              setState(() => _isFbConnected = true);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Facebook connected successfully!")),
              );
            },
            child: const Text("Continue as Karim"),
          ),
        ],
      ),
    );
  }

  void _connectWhatsApp() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Connect WhatsApp"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Enter the WhatsApp number used for your business."),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                hintText: "01XXXXXXXXX",
                prefixIcon: Icon(Icons.phone),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (controller.text.length >= 11) {
                setState(() {
                  _isWaConnected = true;
                  _waNumber = controller.text;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("WhatsApp number linked successfully!")),
                );
              }
            },
            child: const Text("Verify & Link"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Connections")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Social & Messaging",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          // Facebook Card
          Card(
            child: ListTile(
              leading: const Icon(Icons.facebook, color: Colors.blue, size: 40),
              title: const Text("Facebook Page"),
              subtitle: Text(_isFbConnected ? "Connected: AI Sell Master Page" : "Not connected"),
              trailing: Switch(
                value: _isFbConnected,
                onChanged: (val) {
                  if (val) {
                    _connectFacebook();
                  } else {
                    setState(() => _isFbConnected = false);
                  }
                },
              ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          // WhatsApp Card
          Card(
            child: ListTile(
              leading: const Icon(Icons.message, color: Colors.green, size: 40),
              title: const Text("WhatsApp Business"),
              subtitle: Text(_isWaConnected ? "Linked: $_waNumber" : "Not linked"),
              trailing: Switch(
                value: _isWaConnected,
                onChanged: (val) {
                  if (val) {
                    _connectWhatsApp();
                  } else {
                    setState(() => _isWaConnected = false);
                  }
                },
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          const Text(
            "Important: Connecting your accounts allows AI Sell Master BD to import orders and send automatic updates to your customers.",
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
