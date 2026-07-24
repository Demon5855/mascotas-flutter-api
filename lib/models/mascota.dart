class Mascota {
  int? id;
  String nombre;
  String especie;
  String? raza;
  int? edad;
  double? peso;

  Mascota({
    this.id,
    required this.nombre,
    required this.especie,
    this.raza,
    this.edad,
    this.peso,
  });

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
      'edad': edad,
      'peso': peso,
    };
  }

  factory Mascota.fromJson(Map<String, dynamic> json) {
    return Mascota(
      id: json['id'] as int?,
      nombre: json['nombre'] as String,
      especie: json['especie'] as String,
      raza: json['raza'] as String?,
      edad: json['edad'] as int?,
      peso: json['peso'] != null ? (json['peso'] as num).toDouble() : null,
    );
  }
}
