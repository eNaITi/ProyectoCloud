class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String hospital;
  final double rating;
  final int reviews;
  final String availability;
  final bool isAvailable;
  final String avatarInitials;
  final String experience;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.rating,
    required this.reviews,
    required this.availability,
    required this.isAvailable,
    required this.avatarInitials,
    required this.experience,
  });
}

final List<Doctor> mockDoctors = [
  const Doctor(
    id: '1',
    name: 'Dr. Carlos Mendoza',
    specialty: 'Cardiología',
    hospital: 'Clínica Santa María',
    rating: 4.9,
    reviews: 128,
    availability: 'Lun - Vie',
    isAvailable: true,
    avatarInitials: 'CM',
    experience: '15 años',
  ),
  const Doctor(
    id: '2',
    name: 'Dra. Ana Rodríguez',
    specialty: 'Pediatría',
    hospital: 'Hospital Central',
    rating: 4.8,
    reviews: 96,
    availability: 'Mar - Sáb',
    isAvailable: true,
    avatarInitials: 'AR',
    experience: '12 años',
  ),
  const Doctor(
    id: '3',
    name: 'Dr. Jorge Herrera',
    specialty: 'Neurología',
    hospital: 'Centro Médico Sur',
    rating: 4.7,
    reviews: 74,
    availability: 'Lun - Jue',
    isAvailable: false,
    avatarInitials: 'JH',
    experience: '20 años',
  ),
  const Doctor(
    id: '4',
    name: 'Dra. Laura Vega',
    specialty: 'Dermatología',
    hospital: 'Clínica del Norte',
    rating: 4.9,
    reviews: 152,
    availability: 'Mié - Dom',
    isAvailable: true,
    avatarInitials: 'LV',
    experience: '10 años',
  ),
  const Doctor(
    id: '5',
    name: 'Dr. Miguel Torres',
    specialty: 'Traumatología',
    hospital: 'Hospital San José',
    rating: 4.6,
    reviews: 61,
    availability: 'Lun - Vie',
    isAvailable: true,
    avatarInitials: 'MT',
    experience: '18 años',
  ),
  const Doctor(
    id: '6',
    name: 'Dra. Sofia Castillo',
    specialty: 'Ginecología',
    hospital: 'Clínica Santa María',
    rating: 4.8,
    reviews: 110,
    availability: 'Mar - Vie',
    isAvailable: true,
    avatarInitials: 'SC',
    experience: '14 años',
  ),
];

final List<String> specialties = [
  'Todas',
  'Cardiología',
  'Pediatría',
  'Neurología',
  'Dermatología',
  'Traumatología',
  'Ginecología',
];
