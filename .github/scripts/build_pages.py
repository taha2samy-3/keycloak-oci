#!/usr/bin/env python3
"""Generate a clean static GitHub Pages site from GitHub Releases."""

import html
import json
import os
import re
import subprocess
from pathlib import Path


def fetch_releases(repo: str) -> list[dict]:
    out = subprocess.check_output(
        ["gh", "api", f"repos/{repo}/releases?per_page=50"],
        text=True,
    )
    return json.loads(out)


def md_to_html_simple(text: str) -> str:
    lines = []
    in_list = False
    for raw in (text or "").splitlines():
        line = raw.strip()
        if not line:
            if in_list:
                lines.append("</ul>")
                in_list = False
            continue
        if line.startswith("## "):
            if in_list:
                lines.append("</ul>")
                in_list = False
            lines.append(f"<h4>{html.escape(line[3:])}</h4>")
        elif line.startswith("### "):
            if in_list:
                lines.append("</ul>")
                in_list = False
            lines.append(f"<h4>{html.escape(line[4:])}</h4>")
        elif line.startswith("- "):
            if not in_list:
                lines.append("<ul>")
                in_list = True
            item = html.escape(line[2:])
            item = re.sub(r"`([^`]+)`", r"<code>\1</code>", item)
            item = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", item)
            lines.append(f"<li>{item}</li>")
        else:
            if in_list:
                lines.append("</ul>")
                in_list = False
            p = html.escape(line)
            p = re.sub(r"`([^`]+)`", r"<code>\1</code>", p)
            p = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", p)
            lines.append(f"<p>{p}</p>")
    if in_list:
        lines.append("</ul>")
    return "\n".join(lines)


def main() -> None:
    repo = os.environ["GITHUB_REPOSITORY"]
    releases = fetch_releases(repo)
    latest = releases[0] if releases else None
    latest_tag = html.escape(latest["tag_name"]) if latest else "N/A"
    latest_date = html.escape((latest.get("published_at") or "")[:10]) if latest else "-"

    cards = []
    for rel in releases:
        tag = html.escape(rel["tag_name"])
        name = html.escape(rel.get("name") or rel["tag_name"])
        date = html.escape((rel.get("published_at") or "")[:10])
        url = html.escape(rel["html_url"])
        body_html = md_to_html_simple(rel.get("body") or "")
        cards.append(
            f"""
            <article class="card">
              <div class="card-head">
                <a class="tag" href="{url}" target="_blank" rel="noopener">{name}</a>
                <span class="date">{date}</span>
              </div>
              <div class="card-body">{body_html}</div>
            </article>
            """
        )

    cards_html = "\n".join(cards) if cards else "<p>No releases published yet.</p>"

    page = f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Keycloak OCI — Releases & Security Updates</title>
  <style>
    :root {{
      --bg: #0b1020;
      --surface: #121a2f;
      --border: #23304f;
      --text: #e6ecf8;
      --muted: #93a4c7;
      --accent: #4ea1ff;
      --code-bg: #0c1427;
    }}
    * {{ box-sizing: border-box; }}
    body {{
      margin: 0;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.6;
    }}
    .wrap {{ max-width: 920px; margin: 0 auto; padding: 36px 20px 64px; }}
    header {{
      border: 1px solid var(--border);
      background: var(--surface);
      border-radius: 12px;
      padding: 24px;
      margin-bottom: 28px;
    }}
    h1 {{ margin: 0 0 8px; font-size: 1.75rem; }}
    .subtitle {{ color: var(--muted); margin: 0 0 16px; }}
    .badges {{ display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }}
    .badge {{
      background: var(--code-bg);
      border: 1px solid var(--border);
      border-radius: 999px;
      padding: 4px 12px;
      font-size: 0.85rem;
      color: var(--text);
    }}
    pre {{
      margin: 0;
      background: var(--code-bg);
      border: 1px solid var(--border);
      border-radius: 8px;
      padding: 12px 14px;
      overflow-x: auto;
      font-size: 0.9rem;
    }}
    h2 {{ font-size: 1.25rem; margin: 0 0 14px; }}
    .card {{
      border: 1px solid var(--border);
      background: var(--surface);
      border-radius: 12px;
      padding: 18px 20px;
      margin-bottom: 16px;
    }}
    .card-head {{
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 12px;
      margin-bottom: 10px;
      border-bottom: 1px solid var(--border);
      padding-bottom: 10px;
    }}
    .tag {{ color: var(--accent); font-weight: 600; text-decoration: none; font-size: 1.05rem; }}
    .tag:hover {{ text-decoration: underline; }}
    .date {{ color: var(--muted); font-size: 0.88rem; }}
    .card-body h4 {{ margin: 12px 0 6px; font-size: 0.95rem; color: #c7d5f0; }}
    .card-body ul {{ margin: 4px 0 8px 18px; padding: 0; }}
    .card-body li {{ margin: 4px 0; }}
    code {{
      background: var(--code-bg);
      border: 1px solid var(--border);
      border-radius: 4px;
      padding: 1px 5px;
      font-size: 0.86em;
    }}
  </style>
</head>
<body>
  <div class="wrap">
    <header>
      <h1>Keycloak OCI 1.1 Releases</h1>
      <p class="subtitle">Wolfi OS + Eclipse Temurin 21 JRE + Official Keycloak (Postgres, Health, K8s Cache, OpenTelemetry)</p>
      <div class="badges">
        <span class="badge">Latest: {latest_tag}</span>
        <span class="badge">Updated: {latest_date}</span>
        <span class="badge">Format: OCI 1.1</span>
      </div>
      <pre>docker pull ghcr.io/{html.escape(repo.lower())}:latest</pre>
    </header>
    <main>
      <h2>Release History</h2>
      {cards_html}
    </main>
  </div>
</body>
</html>
"""
    out_dir = Path("site")
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "index.html").write_text(page, encoding="utf-8")
    print(f"Generated site/index.html with {len(releases)} release(s).")


if __name__ == "__main__":
    main()
