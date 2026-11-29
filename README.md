# 💡 Ideen-Arena

Swipe-Plattform für Projektideen: Menschen reichen ihre Idee mit Bild und Text ein. Die Community bewertet sie eine Woche lang mit **Like**, **Dislike** oder **Flexlike**. Die Idee mit den meisten Punkten bekommt das Zertifikat **„Tollste Idee der Woche“**.

## Was die App kann
- **Swipen im Bumble-Stil**: ein großes Titelbild, nach unten scrollen für Beschreibung, weitere Bilder, Link, Autor und Kommentare. Am Computer geht es auch mit den Pfeiltasten (← Dislike, → Like, ↑ Flexlike)
- **Bewertung**: 👍 Like (+1), ⭐ Flexlike (+3, nur 3 pro Woche), 👎 Dislike (−0,5). Eine Stimme pro Person und Idee, eigene Ideen kann man nicht bewerten
- **Kommentare**: optional direkt beim Abstimmen oder in der Detailansicht („Was gefällt dir?“)
- **Kategorien**: KI-Projekte, Bücher, Werkstatt, Sonstiges. Jede Idee ist als „KI-gestützt“, „Teils KI“ oder „Ohne KI“ gekennzeichnet
- **Wochenrhythmus**: Montag 00:00 bis zum nächsten Montag. Jede Idee tritt in der Woche an, in der sie eingereicht wurde
- **Rangliste** pro Woche. Gewertet wird erst ab **5 Stimmen** (Mindestzahl)
- **Gleichstand-Regel**: bei gleicher Punktzahl gewinnt die Idee mit mehr Flexlikes, danach die früher eingereichte
- **Zertifikat** für den Sieger abgeschlossener Wochen
- **Melden & Moderation**: Jede Idee kann gemeldet werden (Grund auswählen). Ab 3 Meldungen wird sie automatisch ausgeblendet, bis die Moderation sie prüft. Moderatoren sehen unter „Meine“ alle gemeldeten Ideen und können freigeben, ausblenden oder löschen
- **Teilen**: Link zu einer einzelnen Idee (`…#idee-<id>`), damit Autoren Freunde einladen können
- **Rechte-Bestätigung** beim Einreichen, Spitznamen statt echter Namen möglich

Alle Werte (Punkte, Mindeststimmen, Meldegrenze, Anzahl Bilder) stehen oben in `index.html` unter `CFG`.

## Drei Betriebsarten (automatisch erkannt)
| Betriebsart | Wann | Für wen |
|---|---|---|
| **Demo** | `config.js` ist leer und die Seite läuft normal im Browser | Ausprobieren. Daten nur im eigenen Browser, mit Beispiel-Ideen |
| **Claude** | Die Seite läuft als Claude-Artefakt | Test mit Freunden: gemeinsame Datenbank in Claude, keine Einrichtung nötig |
| **Supabase** | `config.js` ist ausgefüllt | Echter Betrieb mit Konten (Anmeldung per E-Mail-Link), Bildern und Moderation |

## Test mit Freunden (Claude-Version)
Die App ist als privates Claude-Artefakt veröffentlicht. So lädst du Freunde ein:
1. Artefakt öffnen → **Teilen**.
2. Freunde per E-Mail einladen. Damit sie abstimmen und einreichen können, brauchen sie Schreibrechte (Rolle **Bearbeiter**, bzw. **Contributor** in Team-Konten). Mit „Ansehen“ können sie nur lesen.
3. Freunde brauchen ein (kostenloses) Claude-Konto.

Jede Person schreibt nur ihre eigenen Einträge. Nur du als Besitzer kannst moderieren.

## Echter Betrieb mit Supabase (kostenlos für den Start)
1. Auf [supabase.com](https://supabase.com) ein Projekt anlegen (Region: Frankfurt).
2. **SQL Editor → New query**: Inhalt von `supabase/schema.sql` einfügen und ausführen. Das legt Tabellen, Sicherheitsregeln, Flexlike-Limit, automatisches Ausblenden und den Bilder-Speicher an.
3. **Project Settings → API**: `Project URL` und `anon public` Schlüssel in `config.js` eintragen. Der Schlüssel darf öffentlich sein, die Datenbank schützt sich selbst.
4. Die App online stellen. Weil das Repo privat ist, geht das kostenlos z. B. mit **Netlify** oder **Cloudflare Pages** („Import from GitHub“, kein Build-Befehl, Ordner `/`).
5. In Supabase unter **Authentication → URL Configuration** die Adresse der App als *Site URL* eintragen.
6. In der App mit deiner E-Mail anmelden, dann im SQL Editor die letzte Zeile aus `schema.sql` mit deiner E-Mail ausführen. Damit bist du Moderator.

Was die Datenbank selbst durchsetzt: nur angemeldete Personen schreiben, eine Stimme pro Idee, keine Stimme für eigene Ideen, abstimmen nur in der laufenden Woche, höchstens 3 Flexlikes pro Woche, Meldungen sieht nur die Moderation, ausgeblendete Ideen sieht nur Autor und Moderation.

## Noch offen
1. **Datenschutz & Impressum** vor dem öffentlichen Start (DSGVO), Konto und eigene Daten löschen auf Knopfdruck
2. **Kommentare moderieren** (löschen ist in der Datenbank schon erlaubt, in der App fehlt noch der Knopf)
3. **Benachrichtigung** per E-Mail an den Wochensieger, „Hall of Fame“-Seite
4. **Handwerkstatt** ausbauen: Materialliste, Schritt-für-Schritt-Anleitung, „Ich baue mit“
5. Zertifikat als Bild zum Teilen

## Dateien
- `index.html`: die ganze App (HTML, CSS, JavaScript in einer Datei)
- `config.js`: Supabase-Zugang (leer = Demo)
- `supabase/schema.sql`: Datenbank für den echten Betrieb
