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
├── branding/logo.svg          het logo, vervang dit door het echte Alfalfa logo
├── overrides/app/views/       aangepaste DocuSeal schermdelen (logo en naam)
├── scripts/patch-meta.sh      zet de naam in de paginatitel en og:site_name
├── Dockerfile                 bouwt favicons en zet de aanpassingen in het DocuSeal image
├── docker-compose.yml         DocuSeal plus PostgreSQL voor Unraid
├── .env.example               voorbeeld voor het databasewachtwoord
└── .github/workflows/docker.yml  bouwt het image en zet het op ghcr.io
```

## Logo vervangen

1. Zet het Alfalfa logo als SVG in `branding/logo.svg`. Een vierkant of bijna vierkant beeldmerk werkt het best, omdat het naast de naam en als favicon wordt gebruikt. Een breed logo past ook, het wordt dan kleiner weergegeven.
2. Commit en push naar `main`. GitHub Actions bouwt een nieuw image.
3. Haal op de server het nieuwe image op en herstart de container.

Staat de naam al in het logo, zet dan `BRAND_NAME` op een korte tekst of laat hem zoals hij is.

## Installeren op Unraid

1. Maak de map `/mnt/user/appdata/docusignalfalfa` aan.
2. Zet `docker-compose.yml` daarin en maak een `.env` op basis van `.env.example` met een eigen wachtwoord.
3. Start met Docker Compose (bijvoorbeeld via de Compose Manager plugin):

   ```bash
   docker compose up -d
   ```

4. Stuur `sign.reonsmits.nl` via je reverse proxy (bijvoorbeeld Nginx Proxy Manager of SWAG) door naar poort `3000` van de Unraid server, met een Let's Encrypt certificaat. Zet websockets aan.
5. Open https://sign.reonsmits.nl en vul het eerste scherm in. Gebruik als App URL `https://sign.reonsmits.nl`.

Daarna stel je onder Settings de e-mail (SMTP) in, zodat ondertekenaars uitnodigingen krijgen.

### Het image ophalen

Het image staat op `ghcr.io/reonsmits/docusignalfalfa:latest`. Is het package na de eerste build privé, zet het dan op GitHub onder Packages op public, of log op de server eenmalig in:

```bash
docker login ghcr.io -u reonsmits
```

Bijwerken:

```bash
docker compose pull && docker compose up -d
```

## DocuSeal bijwerken

De DocuSeal versie staat vast in de `Dockerfile` (`ARG DOCUSEAL_VERSION=3.4.2`). Voor een nieuwe versie:

1. Pas het versienummer aan.
2. Push naar `main`.
3. Controleer of de build in GitHub Actions slaagt. `scripts/patch-meta.sh` stopt de build als de teksten die het vervangt in de nieuwe versie zijn veranderd. Controleer dan ook of de bestanden in `overrides/` nog overeenkomen met dezelfde bestanden in de nieuwe DocuSeal versie.

Maak vooraf een backup van `/mnt/user/appdata/docusignalfalfa`, want een nieuwe versie kan de database bijwerken.

## Licentie

DocuSeal valt onder de GNU Affero General Public License v3 (AGPL-3.0) met aanvullende voorwaarden. Daaruit volgt voor deze versie:

* De DocuSeal vermelding ("Powered by DocuSeal") moet zichtbaar blijven in de schermen. Die is daarom niet aangepast.
* Wie de dienst via het netwerk gebruikt, moet de broncode van deze aangepaste versie kunnen krijgen. Daarom is deze repository openbaar. Houd hem openbaar zolang de dienst draait.
* Het DocuSeal logo en de naam DocuSeal als merk zijn vervangen door die van Alfalfa, zodat niet de indruk ontstaat dat dit de officiële DocuSeal dienst is.

De aanpassingen in deze repository vallen onder dezelfde licentie, AGPL-3.0.
