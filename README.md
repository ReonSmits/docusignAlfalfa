# docusignalfalfa

Een eigen versie van [DocuSeal](https://github.com/docusealco/docuseal), het open source programma om documenten digitaal te laten ondertekenen, met het logo en de naam van Alfalfa. De dienst draait op **https://sign.reonsmits.nl**.

Dit is geen volledige kopie van de DocuSeal broncode. Het image bouwt verder op het officiële image `docuseal/docuseal` en vervangt alleen het logo, de favicons en de naam. Daardoor blijft bijwerken naar een nieuwe DocuSeal versie eenvoudig.

## Wat er is aangepast

* Het logo linksboven, op de ondertekenpagina's en op de laadschermen komt uit `branding/logo.svg`. Dat is het beeldmerk met de twee bladeren, nagetekend uit het volledige logo in `branding/alfalfa-logo-volledig.png`. De naam staat er als tekst naast.
* De favicons, het Apple touch icon en de preview afbeelding voor gedeelde links worden tijdens het bouwen uit hetzelfde logo gemaakt.
* De naam naast het logo en in de paginatitel is **Alfalfa**. Je kunt die zonder opnieuw te bouwen wijzigen met de omgevingsvariabele `BRAND_NAME`.
* De regel "Powered by DocuSeal" onder formulieren en in e-mails blijft staan. Dat is verplicht volgens de aanvullende licentievoorwaarden van DocuSeal (zie hieronder).

## Hoe het in elkaar zit

```
docusignalfalfa/
├── branding/
│   ├── logo.svg                  beeldmerk dat in DocuSeal wordt gebruikt
│   ├── icon.png                  icoon voor het Docker overzicht van Unraid
│   └── alfalfa-logo-volledig.png volledig logo, ter referentie
├── overrides/
│   ├── app/views/                aangepaste DocuSeal schermdelen (logo en naam)
│   └── upstream.sha256           controle of DocuSeal deze schermdelen heeft gewijzigd
├── scripts/patch-meta.sh         zet de naam in de paginatitel en og:site_name
├── Dockerfile                    bouwt favicons en zet de aanpassingen in het DocuSeal image
├── docker-compose.yml            stack voor Unraid: DocuSeal, PostgreSQL en Watchtower
├── .env.example                  instellingen voor de stack
└── .github/workflows/docker.yml  bouwt het image en zet het op ghcr.io
```

## Logo vervangen

1. Zet het Alfalfa logo als SVG in `branding/logo.svg`. Een vierkant of bijna vierkant beeldmerk werkt het best, omdat het naast de naam en als favicon wordt gebruikt. Een breed logo past ook, het wordt dan kleiner weergegeven.
2. Commit en push naar `main`. GitHub Actions bouwt een nieuw image.
3. Watchtower zet de nieuwe versie de volgende nacht op Unraid. Wil je niet wachten, klik dan in Compose Manager op **Update Stack**.

Staat de naam al in het logo, zet dan `BRAND_NAME` op een korte tekst of laat hem zoals hij is.

## Installeren op Unraid

De stack draait via de plugin **Docker Compose Manager**. Daarmee staan de containers gewoon in het Docker overzicht van Unraid, met icoon en WebUI link, en beheer je de compose file en het ENV bestand vanuit de webinterface.

1. Installeer **Docker Compose Manager** via Apps (Community Applications).
2. Ga naar **Docker**, scrol naar Compose en klik op **Add New Stack**. Noem hem `docusignalfalfa`.
3. Klik bij de stack op het tandwiel en kies **Edit Stack > Compose File**. Plak de inhoud van `docker-compose.yml` en sla op.
4. Kies **Edit Stack > ENV File**. Plak de inhoud van `.env.example` en zet bij `POSTGRES_PASSWORD` een eigen, lang wachtwoord. Pas eventueel de poort of de appdata map aan.
5. Klik op **Compose Up**. Unraid haalt de images op en start drie containers: `docusignalfalfa`, `docusignalfalfa-db` en `docusignalfalfa-watchtower`.
6. Stuur `sign.reonsmits.nl` via je reverse proxy (bijvoorbeeld Nginx Proxy Manager of SWAG) door naar poort `3000` van de Unraid server, met een Let's Encrypt certificaat en websockets aan.
7. Open https://sign.reonsmits.nl en vul het eerste scherm in. Gebruik als App URL `https://sign.reonsmits.nl`.
8. Stel onder **Settings > Email** de SMTP gegevens in, zodat ondertekenaars uitnodigingen krijgen.

Zet bij de stack **Autostart** aan, zodat hij na een herstart van de server weer opkomt.

Het image op `ghcr.io/reonsmits/docusignalfalfa` is openbaar, inloggen op de server is niet nodig.

### Instellingen

Alles staat in het ENV bestand van de stack. Na een wijziging klik je op **Compose Up**.

| Variabele | Standaard | Betekenis |
|---|---|---|
| `POSTGRES_PASSWORD` | geen, verplicht | wachtwoord van de database |
| `APP_HOST` | `sign.reonsmits.nl` | domein van de dienst |
| `APP_PORT` | `3000` | poort op de Unraid server |
| `APPDATA` | `/mnt/user/appdata/docusignalfalfa` | map voor documenten en database |
| `BRAND_NAME` | `Alfalfa` | naam naast het logo |
| `TZ` | `Europe/Amsterdam` | tijdzone |
| `UPDATE_SCHEDULE` | `0 0 4 * * *` | wanneer Watchtower op updates controleert |

Verander `POSTGRES_PASSWORD` niet meer nadat de database is aangemaakt. Het wachtwoord wordt alleen bij de eerste start ingesteld.

## Automatisch bijwerken

Bijwerken gaat in twee stappen, allebei automatisch.

1. **GitHub bouwt een nieuw image.** Elke nacht om 02:17 (UTC) kijkt GitHub Actions of er een nieuwe DocuSeal versie op Docker Hub staat. Is dat zo, dan bouwt het een nieuw Alfalfa image en zet het op ghcr.io als `latest`. Dat gebeurt ook bij elke push naar `main`.
2. **Watchtower zet het op Unraid.** De Watchtower container controleert elke nacht om 04:00 of er een nieuw `latest` image is, vervangt de DocuSeal container en ruimt het oude image op.

De database (PostgreSQL) wordt bewust niet automatisch bijgewerkt. Een nieuwe hoofdversie van PostgreSQL vraagt een migratie van de gegevens.

### Veiligheid bij updates

* Als DocuSeal in een nieuwe versie de schermdelen wijzigt die hier worden vervangen, stopt de build met een foutmelding. Er komt dan geen nieuw image en Unraid blijft op de werkende versie. GitHub stuurt je een mail over de mislukte build. Werk dan de bestanden in `overrides/` en `overrides/upstream.sha256` bij.
* Hetzelfde geldt voor de teksten die `scripts/patch-meta.sh` vervangt.
* Een nieuwe DocuSeal versie kan de database bijwerken. Maak daarom regelmatig een backup van de appdata map, bijvoorbeeld met de plugin **Appdata Backup**. Stop de stack tijdens de backup, of laat de plugin dat doen.

### Een versie vastzetten of teruggaan

Wil je een bepaalde DocuSeal versie houden, zet dan op GitHub onder **Settings > Secrets and variables > Actions > Variables** een variabele `DOCUSEAL_VERSION`, bijvoorbeeld `3.4.2`, en start de workflow **Docker image** met de hand. Haal de variabele weg om weer automatisch de nieuwste versie te volgen.

Elke build krijgt ook een vaste tag, zoals `3.4.2` en `3.4.2-abc1234`. Wil je op Unraid tijdelijk een oudere build draaien, zet die tag dan in de compose file in plaats van `latest`. Watchtower werkt hem dan niet meer bij tot je weer `latest` gebruikt.

## Licentie

DocuSeal valt onder de GNU Affero General Public License v3 (AGPL-3.0) met aanvullende voorwaarden. Daaruit volgt voor deze versie:

* De DocuSeal vermelding ("Powered by DocuSeal") moet zichtbaar blijven in de schermen. Die is daarom niet aangepast.
* Wie de dienst via het netwerk gebruikt, moet de broncode van deze aangepaste versie kunnen krijgen. Daarom is deze repository openbaar. Houd hem openbaar zolang de dienst draait.
* Het DocuSeal logo en de naam DocuSeal als merk zijn vervangen door die van Alfalfa, zodat niet de indruk ontstaat dat dit de officiële DocuSeal dienst is.

De aanpassingen in deze repository vallen onder dezelfde licentie, AGPL-3.0.
