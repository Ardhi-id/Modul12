// Import paket yang dibutuhkan [cite: 28, 30, 32, 34]
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

// Fungsi main() dan kelas MyApp [cite: 36]
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lokasi Saya',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
      ),
      home: const LocationScreen(), //
    );
  }
}

// Kelas LocationScreen (StatefulWidget) [cite: 38]
// (Catatan: Nama kelas disesuaikan menjadi LocationScreen agar cocok dengan 'home' di MyApp)
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key}); //

  @override
  State<LocationScreen> createState() => _LocationScreenState(); //
}

// State untuk LocationScreen
class _LocationScreenState extends State<LocationScreen> {
  // Variabel untuk menyimpan data lokasi, status loading, dan error
  // (Catatan: Nama variabel disesuaikan dengan yang digunakan di fungsi & UI [cite: 53, 56])
  String? _kecamatan;
  String? _kota;
  bool _isLoading = false;
  String? _errorMessage;

  // Fungsi untuk mendapatkan lokasi [cite: 53]
  Future<void> _getLocation() async {
    // 1. Set status loading dan reset data
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _kecamatan = null;
      _kota = null;
    });

    try {
      // 2. Cek apakah layanan lokasi (GPS) aktif
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // (Logika diperbaiki sesuai deskripsi modul [cite: 45])
        // Jika GPS tidak aktif, tampilkan pesan error
        throw Exception('Layanan lokasi tidak aktif. Mohon aktifkan GPS.');
      }

      // 3. Periksa izin akses lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        //
        // Jika izin belum diberikan, minta izin kepada pengguna
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          //
          throw Exception('Izin lokasi ditolak oleh pengguna.'); //
        }
      }

      if (permission == LocationPermission.deniedForever) {
        //
        // Jika izin ditolak permanen, beri instruksi
        throw Exception(
          'Izin lokasi ditolak permanen. Anda harus mengubahnya di pengaturan aplikasi.',
        );
      }

      // 4. Ambil posisi perangkat saat ini
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ); //

      // 5. Lakukan reverse geocoding
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ); //

      if (placemarks.isNotEmpty) {
        //
        // Ambil data lokasi pertama
        Placemark place = placemarks[0];
        setState(() {
          _kecamatan = place.subLocality; //
          _kota = place.subAdministrativeArea; //
        });
      } else {
        // Jika tidak ada data alamat
        throw Exception('Tidak dapat menemukan informasi alamat.');
      }
    } catch (e) {
      // 6. Tangani error dan tampilkan pesan
      setState(() {
        _errorMessage = e.toString().replaceAll("Exception: ", ""); //
      });
    } finally {
      // 7. Hentikan status loading
      setState(() {
        _isLoading = false; //
      });
    }
  }

  // Tampilan UI [cite: 56]
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //
      appBar: AppBar(
        //
        title: const Text(
          //
          'Lokasi Saya', //
          style: TextStyle(color: Colors.white), //
        ),
        backgroundColor: const Color(0xFF1A237E), //
      ),
      body: Padding(
        //
        padding: const EdgeInsets.all(10.0), //
        child: Column(
          //
          mainAxisAlignment: MainAxisAlignment.center, //
          crossAxisAlignment: CrossAxisAlignment.stretch, //
          children: [
            Card(
              //
              elevation: 4.0, //
              shape: RoundedRectangleBorder(
                //
                borderRadius: BorderRadius.circular(12.0),
              ), //
              child: Container(
                //
                padding: const EdgeInsets.symmetric(
                  vertical: 32.0,
                  horizontal: 10.0,
                ), //
                child:
                    _isLoading //
                    ? const Center(child: CircularProgressIndicator()) //
                    : (_errorMessage != null) //
                    ? Text(
                        //
                        _errorMessage!,
                        textAlign: TextAlign.center, //
                        style: const TextStyle(color: Colors.red), //
                      )
                    : (_kecamatan == null && _kota == null) //
                    ? const Text(
                        //
                        'Tekan tombol untuk menampilkan lokasi.', //
                        textAlign: TextAlign.center, //
                      )
                    : Column(
                        //
                        crossAxisAlignment: CrossAxisAlignment.start, //
                        children: [
                          Text(
                            //
                            'Kelurahan/Kecamatan: $_kecamatan', //
                            style: const TextStyle(
                              //
                              fontSize: 16, //
                              fontWeight: FontWeight.bold, //
                            ),
                          ),
                          const SizedBox(height: 10), //
                          Text(
                            //
                            'Kota: $_kota', //
                            style: const TextStyle(
                              //
                              fontSize: 16, //
                              fontWeight: FontWeight.bold, //
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 40), //
            ElevatedButton(
              //
              onPressed: _isLoading ? null : _getLocation, //
              style: ElevatedButton.styleFrom(
                //
                backgroundColor: const Color(0xFF1A237E), //
                padding: const EdgeInsets.symmetric(vertical: 16.0), //
                shape: RoundedRectangleBorder(
                  //
                  borderRadius: BorderRadius.circular(12.0), //
                ),
                elevation: 5.0, //
              ),
              child: const Text(
                //
                'TAMPILKAN LOKASI SAAT INI', //
                style: TextStyle(
                  //
                  fontSize: 16, //
                  color: Colors.white, //
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
