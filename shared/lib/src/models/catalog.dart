class Service {
  const Service({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.visitFeePaise,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final int visitFeePaise;

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      description: json['description'],
      visitFeePaise: json['visitFeePaise'],
    );
  }
}

class Area {
  const Area({required this.id, required this.name});

  final String id;
  final String name;

  factory Area.fromJson(Map<String, dynamic> json) {
    return Area(id: json['id'], name: json['name']);
  }
}

/// An issue the customer can pick for a service.
class NoteOption {
  const NoteOption({
    required this.code,
    required this.label,
    required this.serviceId,
  });

  final String code;
  final String label;
  final String serviceId;

  factory NoteOption.fromJson(Map<String, dynamic> json) {
    return NoteOption(
      code: json['code'],
      label: json['label'],
      serviceId: json['serviceId'],
    );
  }
}

class Slot {
  const Slot({required this.id, required this.label, required this.available});

  final String id;
  final String label;
  final bool available;

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      id: json['id'],
      label: json['label'],
      available: json['available'],
    );
  }
}

class Catalog {
  const Catalog({
    required this.services,
    required this.areas,
    required this.noteOptions,
  });

  final List<Service> services;
  final List<Area> areas;
  final List<NoteOption> noteOptions;

  factory Catalog.fromJson(Map<String, dynamic> json) {
    return Catalog(
      services: [for (final item in json['services']) Service.fromJson(item)],
      areas: [for (final item in json['areas']) Area.fromJson(item)],
      noteOptions: [
        for (final item in json['noteOptions']) NoteOption.fromJson(item),
      ],
    );
  }

  Service? findService(String id) {
    return services.where((service) => service.id == id).firstOrNull;
  }

  List<NoteOption> notesFor(String serviceId) {
    return noteOptions.where((note) => note.serviceId == serviceId).toList();
  }

  String? noteLabel(String? code) {
    return noteOptions.where((note) => note.code == code).firstOrNull?.label;
  }
}

/// The API sends fees in paise, so 34900 becomes ₹349.
String formatFee(int paise) {
  final rupees = paise / 100;
  return '₹${rupees.toStringAsFixed(paise % 100 == 0 ? 0 : 2)}';
}
