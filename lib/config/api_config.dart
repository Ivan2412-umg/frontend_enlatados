// URL para emulador Android (redirige al localhost del PC)
const String _urlEmulador = 'http://10.0.2.2:8080';

// URL para celular físico (IP local del PC en la red Wi-Fi)
const String _urlCelular = 'http://localhost:8080';

// Cambia a false para usar el emulador Android
const bool usarCelularFisico = true;

const String baseUrl = usarCelularFisico ? _urlCelular : _urlEmulador;
