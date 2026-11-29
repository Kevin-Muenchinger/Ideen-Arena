# 💡 Ideen-Arena

Swipe-Plattform für Projektideen: Menschen reichen ihre Idee mit Bild und Text ein, die Community bewertet eine Woche lang mit **Like**, **Dislike** oder **Flexlike**. Die Idee mit den meisten Punkten bekommt das Zertifikat **„Tollste Idee der Woche“**.

## Was der Prototyp (`index.html`) schon kann
- **Swipen im Bumble-Stil**: ein großes Titelbild, nach unten scrollen für Beschreibung, weitere Bilder, Link und Autor
- **Bewertung**: 👍 Like (+1), ⭐ Flexlike (+3, nur 3 pro Woche), 👎 Dislike (−0,5). Werte stehen oben in `CFG` und lassen sich leicht ändern
- **Kategorien**: KI-Projekte, Bücher, Werkstatt, Sonstiges (Filter oben)
- **Kennzeichnung**: jede Idee ist „KI-gestützt“, „Teils KI“ oder „Ohne KI“ (vom Einreichenden gewählt)
- **Wochenrhythmus**: jede Woche läuft von Montag 00:00 bis zum nächsten Montag. Jede Idee tritt in der Woche an, in der sie eingereicht wurde
- **Rangliste** pro Woche, **Zertifikat** für den Sieger abgeschlossener Wochen (druckbar / als PDF)
- **Einreichen per Formular** mit Titel, Kurzbeschreibung, Text, Link und bis zu 4 Bildern (werden automatisch verkleinert)
- Eigene Ideen können nicht selbst bewertet werden, pro Idee gibt es nur eine Stimme

**Wichtig:** Das ist ein Prototyp. Alle Daten liegen nur im Browser (`localStorage`). Mit mehreren Personen abstimmen geht erst mit Backend (siehe unten).

## Ergänzungen, an die du vielleicht noch nicht gedacht hast
1. **Konten & Fairness**: Login (E-Mail oder Google), sonst kann jeder beliebig oft abstimmen. Eine Stimme pro Konto und Idee, neue Konten zählen erst nach Verifizierung
2. **Meldefunktion & Moderation**: „Melden“-Button, Prüfung vor Veröffentlichung, Regeln gegen Beleidigung, Spam und rechtswidrige Inhalte
3. **Bilder & Rechte**: Nutzer bestätigen, dass sie die Rechte an Bildern und Texten haben. Dateigröße und Format begrenzen
4. **Datenschutz (DSGVO)**: Datenschutzerklärung, Impressum, Löschen des eigenen Kontos und der Ideen auf Knopfdruck
5. **Handwerkstatt**: Idee dazu: Hier zeigen Leute, was sie *von Hand* bauen. Ergänzbar um Schritt-für-Schritt-Anleitungen, Materialliste und „Ich helfe mit / ich möchte mitbauen“
6. **Feedback statt nur Daumen**: optionaler Kommentar („Was gefällt dir?“) und eine kurze Rückmeldung an den Autor nach der Woche
7. **Wochenabschluss**: automatische Auswertung am Montag, Gewinner-Seite, Archiv („Hall of Fame“), Benachrichtigung per E-Mail
8. **Gleichstand-Regel**: bei gleicher Punktzahl entscheidet zuerst die Zahl der Flexlikes, dann der frühere Einreichzeitpunkt
9. **Mindestanzahl Stimmen**: Zertifikat erst ab z. B. 10 Stimmen, damit nicht eine Idee mit 2 Likes gewinnt
10. **Teilen**: Link zur eigenen Idee, damit Autoren Freunde zum Abstimmen einladen können (mit Schutz gegen „Stimmenkauf“)
11. **Anonymität**: Autor kann unter Spitznamen veröffentlichen
12. **Barrierefreiheit**: Alt-Texte für Bilder, Tastatur-Bedienung, Kontraste

## Weg zum echten Produkt (Vorschlag)
| Schritt | Inhalt |
|---|---|
| 1 | Prototyp mit Freunden testen (so wie er ist, lokal) |
| 2 | Backend anbinden (z. B. Supabase oder Firebase): Konten, Ideen, Bilder, Stimmen |
| 3 | Wochenabschluss automatisieren (geplanter Job jeden Montag) |
| 4 | Moderation, Datenschutz, Impressum |
| 5 | Öffentlicher Start, später Zertifikat als Bild/PDF zum Teilen |

## Starten
Datei `index.html` im Browser öffnen. Es wird nichts installiert.
