enum SmartDeviceKind { light, plug, climate, speaker }

class SmartDevice {
  const SmartDevice({
    required this.id,
    required this.room,
    required this.name,
    required this.kind,
    required this.isOn,
  });

  final String id;
  final String room;
  final String name;
  final SmartDeviceKind kind;
  final bool isOn;

  SmartDevice copyWith({bool? isOn}) => SmartDevice(
        id: id,
        room: room,
        name: name,
        kind: kind,
        isOn: isOn ?? this.isOn,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'room': room,
        'name': name,
        'kind': kind.name,
        'isOn': isOn,
      };

  factory SmartDevice.fromJson(Map<String, Object?> json) => SmartDevice(
        id: json['id'] as String,
        room: json['room'] as String,
        name: json['name'] as String,
        kind: SmartDeviceKind.values.firstWhere(
          (kind) => kind.name == json['kind'],
          orElse: () => SmartDeviceKind.plug,
        ),
        isOn: json['isOn'] as bool? ?? false,
      );
}

const demoSmartDevices = <SmartDevice>[
  SmartDevice(
      id: 'living-light',
      room: 'Salon',
      name: 'Tavan lambası',
      kind: SmartDeviceKind.light,
      isOn: true),
  SmartDevice(
      id: 'living-plug',
      room: 'Salon',
      name: 'Akıllı priz',
      kind: SmartDeviceKind.plug,
      isOn: false),
  SmartDevice(
      id: 'living-speaker',
      room: 'Salon',
      name: 'Hoparlör',
      kind: SmartDeviceKind.speaker,
      isOn: false),
  SmartDevice(
      id: 'bedroom-light',
      room: 'Yatak odası',
      name: 'Komodin lambası',
      kind: SmartDeviceKind.light,
      isOn: false),
  SmartDevice(
      id: 'bedroom-climate',
      room: 'Yatak odası',
      name: 'Klima',
      kind: SmartDeviceKind.climate,
      isOn: true),
  SmartDevice(
      id: 'kitchen-plug',
      room: 'Mutfak',
      name: 'Kahve makinesi prizi',
      kind: SmartDeviceKind.plug,
      isOn: false),
];
