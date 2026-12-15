/// Validacija unosa u forme. Svaka funkcija vraća poruku greške ili `null`.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]{2,}$');

  static String? required(String? value, [String field = 'Polje']) {
    if (value == null || value.trim().isEmpty) return '$field je obavezno.';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Unesite ime i prezime.';
    if (value.trim().length < 3) return 'Ime mora imati bar 3 karaktera.';
    if (RegExp(r'[0-9]').hasMatch(value)) return 'Ime ne sme sadržati brojeve.';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Unesite email adresu.';
    if (!_emailRegex.hasMatch(value.trim())) return 'Email adresa nije ispravna.';
    return null;
  }

  /// Za prijavu je dovoljno da lozinka nije prazna.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Unesite lozinku.';
    return null;
  }

  /// Za registraciju: bar 8 karaktera, veliko slovo, broj i specijalni znak.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Unesite lozinku.';
    if (value.length < 8) return 'Lozinka mora imati bar 8 karaktera.';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Lozinka mora sadržati veliko slovo.';
    if (!RegExp(r'[a-z]').hasMatch(value)) return 'Lozinka mora sadržati malo slovo.';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'Lozinka mora sadržati broj.';
    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\]').hasMatch(value)) {
      return 'Lozinka mora sadržati specijalni znak.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Potvrdite lozinku.';
    if (value != original) return 'Lozinke se ne podudaraju.';
    return null;
  }

  /// Jačina lozinke od 0 do 4 (za indikator ispod polja).
  static int passwordStrength(String value) {
    var score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) score++;
    if (RegExp(r'[0-9]').hasMatch(value)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) score++;
    return score;
  }

  static String? positiveNumber(String? value, String field) {
    if (value == null || value.trim().isEmpty) return '$field je obavezno.';
    final number = int.tryParse(value.trim());
    if (number == null || number <= 0) return '$field mora biti pozitivan broj.';
    return null;
  }
}
