# elkalk2

A small, dependency-free web app that connects to your [Home Assistant](https://www.home-assistant.io/) over its WebSocket API and shows the current electricity price from the **Tibber** integration, plus a chart of today's and tomorrow's prices (cheapest and most expensive slots highlighted).

It is a single static file: `index.html`. No build step, no external requests except to your Home Assistant.

## What it does

- Connects to Home Assistant (`/api/websocket`) with a long-lived access token
- Auto-detects the Tibber price sensor (e.g. `sensor.electricity_price_<home>`); you can pick another one
- Shows the live price and updates instantly when the sensor changes
- Fetches the price forecast through the `tibber.get_prices` service and draws today + tomorrow
- Shows min / average / max for today and the cheapest coming slot

## Setup

1. In Home Assistant, create a token: **Profile → Security → Long-lived access tokens**.
2. Make sure the [Tibber integration](https://www.home-assistant.io/integrations/tibber/) is set up.
3. Open the app and enter your Home Assistant URL (e.g. `http://homeassistant.local:8123`) and the token.

### Where to run it

- **Easiest / recommended:** copy `index.html` to `/config/www/elkalk2/` on your Home Assistant. Then open `http://<ha-address>:8123/local/elkalk2/index.html`. It is served from the same origin as Home Assistant, so the URL is pre-filled and nothing else needs configuring.
- **Locally:** just open `index.html` in a browser (or serve the folder with any static server over plain HTTP).
- **GitHub Pages / other HTTPS hosting:** works only if your Home Assistant is also reachable over HTTPS (browsers block `https` pages from talking to plain `http`/`ws` servers).

### Update button

Copy `home-assistant/update_webapp.sh` to `/config/update_webapp.sh` and add to `configuration.yaml`:

```yaml
shell_command:
  update_webapp: "sh /config/update_webapp.sh {{ repo }}"
```

Call `shell_command.update_webapp` with `repo: elkalk2`. It downloads the latest commit directly, so there is no wait for GitHub's cache. An open page notices the new version within about 5 seconds and reloads itself.

## Security notes

- The URL, token and chosen sensor are stored only in your browser's `localStorage`. They are never written to this repository.
- Use a dedicated token for this app so you can revoke it independently. A token grants full API access, so do not host a copy with a token baked in.

## Troubleshooting

- *"Invalid token"* – create a new long-lived token and paste it again.
- *No forecast / chart empty* – the `tibber.get_prices` service must exist (recent Home Assistant versions with the Tibber integration). The live price still works without it.
- *Tomorrow's prices missing* – Tibber publishes them in the afternoon (around 13:00 CET).
