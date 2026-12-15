import 'package:flutter_test/flutter_test.dart';

// ignore: avoid_relative_lib_imports
import '../lib/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('prihvata ispravnu adresu', () {
      expect(Validators.email('marija@gmail.com'), isNull);
    });

    test('odbija neispravnu adresu', () {
      expect(Validators.email('marija.gmail.com'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });
  });

  group('Validators.password', () {
    test('prihvata složenu lozinku', () {
      expect(Validators.password('Marija123!'), isNull);
    });

    test('odbija kratku ili jednostavnu lozinku', () {
      expect(Validators.password('abc'), isNotNull);
      expect(Validators.password('marija123!'), isNotNull); // nema veliko slovo
      expect(Validators.password('Marijaaaa!'), isNotNull); // nema broj
      expect(Validators.password('Marija1234'), isNotNull); // nema specijalni znak
    });
  });

  test('potvrda lozinke mora da se podudara', () {
    expect(Validators.confirmPassword('Marija123!', 'Marija123!'), isNull);
    expect(Validators.confirmPassword('Marija123', 'Marija123!'), isNotNull);
  });

  test('jačina lozinke', () {
    expect(Validators.passwordStrength(''), 0);
    expect(Validators.passwordStrength('Marija123!'), 4);
  });
}
