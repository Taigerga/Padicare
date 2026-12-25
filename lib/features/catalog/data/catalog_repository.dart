import '../domain/disease_info.dart';

class CatalogRepository {
  const CatalogRepository();

  Future<List<DiseaseInfo>> loadAll() async => _items;

  DiseaseInfo? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

const _disclaimer =
    'Informasi ini bersifat edukasi awal, bukan diagnosis pasti. Untuk kepastian, '
    'periksa kondisi tanaman di lapangan dan konsultasikan dengan penyuluh pertanian/BPTP setempat.';

const List<DiseaseInfo> _items = [
  DiseaseInfo(
    id: 'bacterial_leaf_blight',
    nameId: 'Hawar Daun Bakteri',
    nameEn: 'Bacterial Leaf Blight',
    scientificName: 'Xanthomonas oryzae pv. oryzae',
    category: 'Penyakit',
    description:
        'Penyakit bakteri pada daun padi yang dapat menurunkan hasil, terutama saat cuaca lembap dan banyak hujan. $_disclaimer',
    symptoms: [
      'Bercak basah memanjang dari tepi daun.',
      'Daun menguning lalu mengering seperti terbakar.',
      'Gejala sering mulai dari ujung/tepi daun.',
    ],
    actions: [
      'Gunakan varietas tahan bila tersedia.',
      'Atur jarak tanam dan pemupukan nitrogen agar tidak berlebihan.',
      'Perbaiki sirkulasi air dan sanitasi lahan.',
      'Jika serangan parah, konsultasikan pengendalian ke penyuluh setempat.',
    ],
    references: [
      'IRRI Rice Knowledge Bank',
      'Panduan perlindungan tanaman padi setempat',
    ],
  ),
  DiseaseInfo(
    id: 'blast',
    nameId: 'Blas',
    nameEn: 'Blast',
    scientificName: 'Pyricularia oryzae (Magnaporthe oryzae)',
    category: 'Penyakit',
    description:
        'Penyakit jamur penting pada padi yang menyerang daun dan bagian tanaman lain. $_disclaimer',
    symptoms: [
      'Bercak belah ketupat pada daun dengan pusat abu-abu dan tepi cokelat.',
      'Bercak dapat membesar dan menyatu.',
      'Tanaman tampak lemah pada serangan berat.',
    ],
    actions: [
      'Gunakan varietas tahan dan benih sehat.',
      'Hindari pemupukan nitrogen berlebihan.',
      'Jaga pengairan dan sanitasi jerami/sisa tanaman sakit.',
      'Konsultasikan fungisida yang sesuai bila ambang serangan tercapai.',
    ],
    references: [
      'IRRI Rice Knowledge Bank',
      'Panduan perlindungan tanaman padi setempat',
    ],
  ),
  DiseaseInfo(
    id: 'brown_spot',
    nameId: 'Bercak Cokelat',
    nameEn: 'Brown Spot',
    scientificName: 'Bipolaris oryzae',
    category: 'Penyakit',
    description:
        'Penyakit bercak daun yang sering terkait kondisi tanaman kurang sehat atau lahan kurang subur. $_disclaimer',
    symptoms: [
      'Bercak bulat/oval cokelat pada daun.',
      'Pusat bercak bisa lebih pucat dengan tepi lebih gelap.',
      'Daun dapat mengering pada serangan berat.',
    ],
    actions: [
      'Perbaiki kesuburan tanah dan pemupukan berimbang.',
      'Gunakan benih sehat dan perlakuan benih bila dianjurkan.',
      'Kurangi stres tanaman (air, hara, gulma).',
      'Pantau perkembangan gejala dan konsultasikan pengendalian setempat.',
    ],
    references: [
      'IRRI Rice Knowledge Bank',
      'Panduan perlindungan tanaman padi setempat',
    ],
  ),
  DiseaseInfo(
    id: 'harvest_stage',
    nameId: 'Fase Panen',
    nameEn: 'Harvest Stage',
    scientificName: '-',
    category: 'Fase pertumbuhan',
    description:
        'Gambar menunjukkan kondisi daun/tanaman pada fase panen atau menjelang panen, bukan penyakit spesifik. $_disclaimer',
    symptoms: [
      'Daun/malai tampak menguning alami.',
      'Tanaman mendekati umur panen.',
      'Tidak selalu ada pola bercak penyakit yang jelas.',
    ],
    actions: [
      'Pastikan waktu panen sesuai umur varietas dan kondisi gabah.',
      'Gunakan metode panen dan perontokan yang baik untuk mengurangi susut.',
      'Keringkan gabah sesuai anjuran.',
      'Jika masih ragu penyakit atau fase panen, ambil foto daun yang lebih jelas.',
    ],
    references: ['Panduan budidaya padi setempat', 'IRRI Rice Knowledge Bank'],
  ),
  DiseaseInfo(
    id: 'healthy',
    nameId: 'Sehat',
    nameEn: 'Healthy',
    scientificName: '-',
    category: 'Normal',
    description:
        'Daun tampak sehat tanpa gejala penyakit yang jelas pada gambar. Tetap lakukan pemantauan rutin. $_disclaimer',
    symptoms: [
      'Daun hijau relatif seragam.',
      'Tidak tampak bercak/kerusakan khas penyakit.',
      'Pertumbuhan tanaman tampak normal.',
    ],
    actions: [
      'Lanjutkan pemantauan rutin kondisi tanaman.',
      'Jaga pemupukan berimbang dan pengairan.',
      'Kendalikan gulma/hama secara terpadu.',
      'Ambil foto ulang jika muncul gejala baru.',
    ],
    references: ['Panduan budidaya padi setempat', 'IRRI Rice Knowledge Bank'],
  ),
  DiseaseInfo(
    id: 'hispa_paddy',
    nameId: 'Hispa Padi',
    nameEn: 'Hispa Paddy',
    scientificName: 'Dicladispa armigera',
    category: 'Hama',
    description:
        'Kerusakan akibat hama hispa yang mengikis jaringan daun sehingga tampak bekas goresan/jalur putih. $_disclaimer',
    symptoms: [
      'Goresan memanjang sejajar tulang daun, tampak putih/keperakan.',
      'Permukaan daun tampak terkelupas tipis.',
      'Serangan berat membuat daun mengering.',
    ],
    actions: [
      'Pantau populasi hama dan tingkat kerusakan daun.',
      'Kumpulkan/kurangi serangga bila memungkinkan pada serangan ringan.',
      'Jaga sanitasi lahan dan tanaman inang sekitar.',
      'Konsultasikan insektisida yang sesuai dan aman bila ambang terkendali terlampaui.',
    ],
    references: ['IRRI Rice Knowledge Bank', 'Panduan PHT padi setempat'],
  ),
  DiseaseInfo(
    id: 'neck_blast',
    nameId: 'Blas Leher',
    nameEn: 'Neck Blast',
    scientificName: 'Pyricularia oryzae (Magnaporthe oryzae)',
    category: 'Penyakit',
    description:
        'Serangan blas pada leher malai yang dapat menyebabkan malai hampa atau gabah tidak terisi. $_disclaimer',
    symptoms: [
      'Bercak cokelat/keabu-abuan pada leher malai.',
      'Malai dapat patah atau mengering.',
      'Gabah hampa atau pengisian buruk.',
    ],
    actions: [
      'Gunakan varietas tahan blas.',
      'Hindari nitrogen berlebihan terutama menjelang berbunga.',
      'Pantau fase berbunga karena sangat rentan.',
      'Konsultasikan tindakan pengendalian dengan penyuluh setempat.',
    ],
    references: [
      'IRRI Rice Knowledge Bank',
      'Panduan perlindungan tanaman padi setempat',
    ],
  ),
  DiseaseInfo(
    id: 'sheath_blight',
    nameId: 'Busuk Pelepah Daun',
    nameEn: 'Sheath Blight',
    scientificName: 'Rhizoctonia solani',
    category: 'Penyakit',
    description:
        'Penyakit jamur pada pelepah/daun dekat permukaan air, sering berkembang pada kanopi rapat dan lembap. $_disclaimer',
    symptoms: [
      'Bercak oval abu-abu kehijauan pada pelepah daun.',
      'Tepi bercak cokelat, dapat menyatu.',
      'Serangan naik ke daun atas pada kondisi lembap.',
    ],
    actions: [
      'Atur jarak tanam agar tidak terlalu rapat.',
      'Kurangi kelembapan kanopi dengan pengelolaan air/pemupukan tepat.',
      'Bersihkan sisa tanaman terinfeksi.',
      'Konsultasikan pengendalian fungisida sesuai anjuran lokal bila perlu.',
    ],
    references: [
      'IRRI Rice Knowledge Bank',
      'Panduan perlindungan tanaman padi setempat',
    ],
  ),
  DiseaseInfo(
    id: 'tungro',
    nameId: 'Tungro',
    nameEn: 'Tungro',
    scientificName:
        'Rice tungro bacilliform/spherical virus (ditularkan wereng hijau)',
    category: 'Penyakit',
    description:
        'Penyakit virus padi yang ditularkan wereng hijau dan dapat menyebabkan pertumbuhan kerdil serta hasil turun. $_disclaimer',
    symptoms: [
      'Daun menguning/oranye terutama daun muda.',
      'Tanaman kerdil dan anakan berkurang.',
      'Pertumbuhan tidak merata di petakan.',
    ],
    actions: [
      'Gunakan varietas tahan tungro bila tersedia.',
      'Tanam serempak untuk memutus siklus vektor.',
      'Pantau dan kendalikan wereng hijau sesuai ambang.',
      'Cabut tanaman terinfeksi berat sesuai anjuran penyuluh.',
    ],
    references: ['IRRI Rice Knowledge Bank', 'Panduan PHT padi setempat'],
  ),
  DiseaseInfo(
    id: 'bukan_daun',
    nameId: 'Bukan Daun Padi',
    nameEn: 'Not a Rice Leaf',
    scientificName: '-',
    category: 'Bukan daun',
    description:
        'Gambar tidak dikenali sebagai daun padi yang sesuai untuk analisis model. $_disclaimer',
    symptoms: [
      'Objek bukan daun padi (benda lain/manusia/latar).',
      'Foto terlalu jauh, gelap, blur, atau daun tidak terlihat jelas.',
      'Bagian tanaman yang difoto bukan target model.',
    ],
    actions: [
      'Ambil foto ulang daun padi dengan jarak dekat dan fokus jelas.',
      'Pastikan pencahayaan cukup dan latar sederhana.',
      'Gunakan satu helai daun padi sebagai objek utama.',
      'Jika gejala penyakit terlihat, foto bagian daun yang sakit dengan jelas.',
    ],
    references: ['Panduan penggunaan PadiCare'],
  ),
];
