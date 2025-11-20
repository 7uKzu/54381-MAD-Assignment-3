import 'package:flutter/material.dart';

void main() => runApp(App());

class App extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: Dashboard(),
    );
  }
}

class Device {
  String name;
  String type;
  String room;
  bool status;
  double level;
  Device({
    required this.name,
    required this.type,
    required this.room,
    this.status = false,
    this.level = 50,
  });
}

class Dashboard extends StatefulWidget {
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  List<Device> devices = [
    Device(
      name: "Living Room Light",
      type: "Light",
      room: "Living Room",
      status: false,
    ),
    Device(name: "Bedroom Fan", type: "Fan", room: "Bedroom", status: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Smart Home Dashboard"),
        leading: Icon(Icons.menu),
        actions: [
          Padding(padding: EdgeInsets.only(right: 12), child: CircleAvatar()),
        ],
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.9,
        ),
        itemCount: devices.length,
        itemBuilder: (context, index) {
          final d = devices[index];
          return InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DeviceDetails(device: d)),
              );
            },
            child: Card(
              elevation: 3,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_getIcon(d.type), size: 40),
                    SizedBox(height: 10),
                    Text(d.name, textAlign: TextAlign.center),
                    Switch(
                      value: d.status,
                      onChanged: (v) {
                        setState(() => d.status = v);
                      },
                    ),
                    Text(d.status ? "${d.type} is ON" : "${d.type} is OFF"),
                  ],
                ),
              ),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => AddDeviceDialog(
              onAdd: (device) {
                setState(() => devices.add(device));
              },
            ),
          );
        },
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case "Light":
        return Icons.lightbulb;
      case "Fan":
        return Icons.toys;
      case "AC":
        return Icons.ac_unit;
      case "Camera":
        return Icons.camera_alt;
      default:
        return Icons.device_unknown;
    }
  }
}

class DeviceDetails extends StatefulWidget {
  final Device device;
  DeviceDetails({required this.device});

  @override
  State<DeviceDetails> createState() => _DeviceDetailsState();
}

class _DeviceDetailsState extends State<DeviceDetails> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.device.name)),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.settings, size: 120),
            SizedBox(height: 20),
            Text(widget.device.status ? "Status: ON" : "Status: OFF"),
            SizedBox(height: 20),
            Slider(
              value: widget.device.level,
              min: 0,
              max: 100,
              onChanged: (v) {
                setState(() => widget.device.level = v);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class AddDeviceDialog extends StatefulWidget {
  final Function(Device) onAdd;
  AddDeviceDialog({required this.onAdd});

  @override
  State<AddDeviceDialog> createState() => _AddDeviceDialogState();
}

class _AddDeviceDialogState extends State<AddDeviceDialog> {
  TextEditingController nameCtrl = TextEditingController();
  TextEditingController roomCtrl = TextEditingController();
  String type = "Light";

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Add Device"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameCtrl,
            decoration: InputDecoration(labelText: "Device Name"),
          ),
          TextField(
            controller: roomCtrl,
            decoration: InputDecoration(labelText: "Room Name"),
          ),
          DropdownButton<String>(
            value: type,
            items: [
              "Light",
              "Fan",
              "AC",
              "Camera",
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => type = v!),
          ),
        ],
      ),
      actions: [
        TextButton(
          child: Text("Add"),
          onPressed: () {
            widget.onAdd(
              Device(name: nameCtrl.text, type: type, room: roomCtrl.text),
            );
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
