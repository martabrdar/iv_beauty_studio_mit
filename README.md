# IV beauty studio – mobilna aplikacija

Flutter aplikacija za kozmetički salon **IV beauty studio** (manikir, pedikir, spray tan;
tehničarke Ivana i Olga). Mobilna verzija veb aplikacije.

## Funkcionalnosti

**Gost**
- početna strana, pregled svih usluga sa filterom po kategorijama, detalji usluge i recenzije

**Registrovani korisnik**
- registracija (validacija i provera složenosti lozinke) i prijava
- zakazivanje termina u 5 koraka: usluga → tehničar → datum i vreme → napomena → plaćanje
  (PayPal ili uživo); zauzeti termini ne mogu da se izaberu
- istorija termina (predstojeći / prošli), izmena i otkazivanje termina
- izmena profila, recenzije (dodavanje i brisanje svoje recenzije)

**Administrator**
- dashboard sa statistikom (ukupno termina, danas, aktivne rezervacije, prihod)
- pregled svih termina i promena statusa (zakazan, potvrđen, završen, otkazan)
- upravljanje uslugama (dodavanje, izmena, brisanje) i korisničkim nalozima

## Tehnologije

- Flutter / Dart, razvojno okruženje Visual Studio Code
- `provider` – upravljanje stanjem
- `http` – komunikacija sa REST API-jem (Node.js + Express + MongoDB)
- `shared_preferences` – čuvanje sesije prijavljenog korisnika
- `google_fonts` – Cormorant Garamond i Montserrat (isti fontovi kao na vebu)

## Struktura `lib/`

```
lib/
├── main.dart                 # ulazna tačka, registracija providera
├── data/                     # sloj podataka
│   ├── api_config.dart       # adresa servera, endpointi, prekidač useMockData
│   ├── api_client.dart       # HTTP klijent sa JWT tokenom
│   ├── mock_database.dart    # privremeni podaci dok se ne poveže backend
│   └── repositories/         # auth, usluge, termini, korisnici
├── models/                   # SalonService, Technician, Booking, Review, AppUser
├── providers/                # AuthProvider, ServicesProvider, BookingProvider, ...
├── navigation/app_routes.dart
├── screens/                  # ekrani (+ admin/)
├── theme/                    # boje i tema
├── utils/                    # formateri i validacija
└── widgets/                  # custom widgeti (+ booking/, admin/)
```

## Pokretanje

```bash
flutter pub get
flutter run
```

## Test nalozi (privremeni podaci)

| Uloga | Email | Lozinka |
|---|---|---|
| Korisnik | marija@gmail.com | Marija123! |
| Administrator | admin@ivbeauty.rs | Admin123! |

## Povezivanje sa backend-om

Frontend je pripremljen za backend: svaki repozitorijum već ima i API poziv.

