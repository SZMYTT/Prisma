from jinja2 import Environment, select_autoescape
from .models import BrandKit

HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{{ name }} Brand Guidelines</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&family=Outfit:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        :root {
            --bg-color: #0b0b0f;
            --card-bg: #14141d;
            --card-border: #232333;
            --accent-primary: #8a2be2;
            --accent-secondary: #4b0082;
            --text-main: #f3f3f6;
            --text-muted: #9e9eb0;
            --text-do: #10b981;
            --text-dont: #ef4444;
            --bg-do: rgba(16, 185, 129, 0.08);
            --bg-dont: rgba(239, 68, 68, 0.08);
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--bg-color);
            color: var(--text-main);
            line-height: 1.6;
            overflow-x: hidden;
        }

        /* Layout Structure */
        .wrapper {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar Navigation */
        aside {
            width: 280px;
            background-color: #0e0e14;
            border-right: 1px solid var(--card-border);
            padding: 40px 24px;
            position: fixed;
            height: 100vh;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .logo-area h2 {
            font-family: 'Outfit', sans-serif;
            font-weight: 800;
            font-size: 24px;
            background: linear-gradient(135deg, #a855f7 0%, #3b82f6 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 30px;
        }

        .nav-links {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 12px;
        }

        .nav-links a {
            color: var(--text-muted);
            text-decoration: none;
            font-size: 15px;
            font-weight: 500;
            display: flex;
            align-items: center;
            padding: 10px 16px;
            border-radius: 8px;
            transition: all 0.2s ease;
        }

        .nav-links a:hover {
            color: var(--text-main);
            background-color: var(--card-bg);
            transform: translateX(4px);
        }

        /* Main Content */
        main {
            margin-left: 280px;
            flex: 1;
            padding: 80px 60px;
            max-width: 1200px;
        }

        /* Hero Banner Section */
        .hero {
            position: relative;
            background: radial-gradient(circle at 80% 20%, rgba(138, 43, 226, 0.15) 0%, transparent 60%),
                        radial-gradient(circle at 10% 80%, rgba(59, 130, 246, 0.1) 0%, transparent 50%);
            border: 1px solid var(--card-border);
            border-radius: 20px;
            padding: 60px;
            margin-bottom: 60px;
            overflow: hidden;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.5);
        }

        .hero::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background: linear-gradient(to bottom, #a855f7, #3b82f6);
        }

        .hero-badge {
            display: inline-block;
            padding: 6px 12px;
            background: rgba(168, 85, 247, 0.1);
            border: 1px solid rgba(168, 85, 247, 0.2);
            color: #d8b4fe;
            border-radius: 30px;
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            margin-bottom: 20px;
        }

        .hero h1 {
            font-family: 'Outfit', sans-serif;
            font-weight: 800;
            font-size: 48px;
            margin-bottom: 12px;
            letter-spacing: -1px;
            background: linear-gradient(135deg, var(--text-main) 30%, var(--text-muted) 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .hero-desc {
            font-size: 18px;
            color: var(--text-muted);
            max-width: 650px;
            margin-bottom: 30px;
        }

        /* Section Headings */
        section {
            margin-bottom: 80px;
            scroll-margin-top: 80px;
        }

        .section-header {
            margin-bottom: 32px;
            border-bottom: 1px solid var(--card-border);
            padding-bottom: 16px;
        }

        .section-header h2 {
            font-family: 'Outfit', sans-serif;
            font-size: 28px;
            font-weight: 700;
            color: var(--text-main);
            letter-spacing: -0.5px;
        }

        .section-header p {
            color: var(--text-muted);
            font-size: 14px;
            margin-top: 4px;
        }

        /* Cards and Grids */
        .grid-2 {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
        }

        .grid-3 {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 24px;
        }

        /* Colors Grid */
        .color-card {
            background-color: var(--card-bg);
            border: 1px solid var(--card-border);
            border-radius: 12px;
            overflow: hidden;
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }

        .color-card:hover {
            transform: translateY(-4px);
            box-shadow: 0 10px 20px rgba(0, 0, 0, 0.3);
        }

        .color-preview {
            height: 140px;
            width: 100%;
            position: relative;
        }

        .color-hex {
            position: absolute;
            bottom: 12px;
            right: 12px;
            background-color: rgba(0, 0, 0, 0.6);
            padding: 4px 8px;
            border-radius: 4px;
            font-family: monospace;
            font-size: 12px;
            color: #fff;
            letter-spacing: 0.5px;
        }

        .color-info {
            padding: 20px;
        }

        .color-name {
            font-family: 'Outfit', sans-serif;
            font-weight: 600;
            font-size: 18px;
            margin-bottom: 8px;
        }

        .color-usage {
            color: var(--text-muted);
            font-size: 13px;
        }

        /* Typography Previews */
        .typo-card {
            background-color: var(--card-bg);
            border: 1px solid var(--card-border);
            border-radius: 12px;
            padding: 30px;
            margin-bottom: 24px;
        }

        .typo-role {
            font-size: 12px;
            text-transform: uppercase;
            color: var(--accent-primary);
            font-weight: 700;
            letter-spacing: 1.5px;
            margin-bottom: 12px;
        }

        .typo-display {
            font-size: 32px;
            font-weight: 600;
            margin-bottom: 16px;
            border-bottom: 1px dashed var(--card-border);
            padding-bottom: 16px;
        }

        .typo-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
            font-size: 13px;
            color: var(--text-muted);
        }

        .typo-meta span strong {
            color: var(--text-main);
        }

        /* Voice Dos and Donts Grid */
        .voice-card {
            background-color: var(--card-bg);
            border: 1px solid var(--card-border);
            border-radius: 12px;
            padding: 24px;
            display: flex;
            flex-direction: column;
            gap: 16px;
        }

        .voice-dimension {
            font-family: 'Outfit', sans-serif;
            font-size: 18px;
            font-weight: 600;
            color: var(--text-main);
            border-bottom: 1px solid var(--card-border);
            padding-bottom: 8px;
        }

        .voice-box {
            padding: 16px;
            border-radius: 8px;
            font-size: 14px;
        }

        .voice-box.do {
            background-color: var(--bg-do);
            border-left: 3px solid var(--text-do);
        }

        .voice-box.dont {
            background-color: var(--bg-dont);
            border-left: 3px solid var(--text-dont);
        }

        .voice-label {
            font-weight: 700;
            text-transform: uppercase;
            font-size: 11px;
            letter-spacing: 1px;
            margin-bottom: 6px;
            display: block;
        }

        .voice-label.do { color: var(--text-do); }
        .voice-label.dont { color: var(--text-dont); }

        .voice-example {
            margin-top: 10px;
            font-style: italic;
            color: var(--text-muted);
            border-top: 1px dashed rgba(255, 255, 255, 0.1);
            padding-top: 8px;
            font-size: 13px;
        }

        /* Simple Lists (Taglines & Logo Concepts) */
        .plain-card {
            background-color: var(--card-bg);
            border: 1px solid var(--card-border);
            border-radius: 12px;
            padding: 30px;
        }

        .plain-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 16px;
        }

        .plain-list li {
            position: relative;
            padding-left: 24px;
            font-size: 15px;
        }

        .plain-list li::before {
            content: "✦";
            position: absolute;
            left: 0;
            color: var(--accent-primary);
        }

        /* Premium Buttons */
        .btn-download {
            background: linear-gradient(135deg, #a855f7 0%, #3b82f6 100%);
            color: white;
            text-decoration: none;
            padding: 14px 28px;
            border-radius: 30px;
            font-weight: 600;
            font-size: 15px;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            border: none;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(168, 85, 247, 0.3);
        }

        .btn-download:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(168, 85, 247, 0.4);
        }

        /* Footer */
        footer {
            margin-top: 100px;
            border-top: 1px solid var(--card-border);
            padding-top: 30px;
            text-align: center;
            color: var(--text-muted);
            font-size: 12px;
        }

        @media (max-width: 900px) {
            aside {
                display: none;
            }
            main {
                margin-left: 0;
                padding: 40px 20px;
            }
            .grid-2 {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="wrapper">
        <aside>
            <div class="logo-area">
                <h2>BrandOS</h2>
                <ul class="nav-links">
                    <li><a href="#overview">Overview</a></li>
                    <li><a href="#colors">Colors</a></li>
                    <li><a href="#typography">Typography</a></li>
                    <li><a href="#voice">Voice & Tone</a></li>
                    <li><a href="#taglines">Taglines</a></li>
                    <li><a href="#logo">Logo Concepts</a></li>
                </ul>
            </div>
            <a href="data:text/json;charset=utf-8,{{ raw_json_uri }}" download="{{ name|lower }}_brand_kit.json" class="btn-download" style="padding: 10px 18px; font-size: 13px;">
                Download JSON
            </a>
        </aside>

        <main>
            <!-- Hero Section -->
            <section id="overview" class="hero">
                <span class="hero-badge">{{ brief.industry }} Identity</span>
                <h1>{{ name }}</h1>
                <p class="hero-desc">
                    Comprehensive, high-fidelity brand identity guidelines generated for {{ name }}.
                    Crafted around the core values of <strong>{{ brief['values']|join(', ') }}</strong>, targeting <strong>{{ brief.target_audience }}</strong> with a <strong>{{ brief.tone }}</strong> delivery.
                </p>
                <a href="data:text/json;charset=utf-8,{{ raw_json_uri }}" download="{{ name|lower }}_brand_kit.json" class="btn-download">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
                    Download Identity Kit
                </a>
            </section>

            <!-- Colors Section -->
            <section id="colors">
                <div class="section-header">
                    <h2>Color Tokens</h2>
                    <p>Primary, secondary, and accent palettes with usage rules.</p>
                </div>
                <div class="grid-3">
                    {% for color in colors %}
                    <div class="color-card">
                        <div class="color-preview" style="background-color: {{ color.hex }};">
                            <span class="color-hex">{{ color.hex }}</span>
                        </div>
                        <div class="color-info">
                            <h3 class="color-name">{{ color.name }}</h3>
                            <p class="color-usage">{{ color.usage_rule }}</p>
                        </div>
                    </div>
                    {% endfor %}
                </div>
            </section>

            <!-- Typography Section -->
            <section id="typography">
                <div class="section-header">
                    <h2>Typography Stack</h2>
                    <p>Curated font stacks and typographic hierarchy specifications.</p>
                </div>
                {% for typo in typography %}
                <div class="typo-card">
                    <div class="typo-role">{{ typo.role }}</div>
                    <div class="typo-display" style="font-family: '{{ typo.family }}', sans-serif;">
                        {{ typo.family }}
                    </div>
                    <div class="typo-meta">
                        <span><strong>Fallbacks:</strong> {{ typo.fallbacks|join(', ') }}</span>
                        <span><strong>Usage:</strong> {{ typo.usage_note }}</span>
                    </div>
                </div>
                {% endfor %}
            </section>

            <!-- Voice & Tone Section -->
            <section id="voice">
                <div class="section-header">
                    <h2>Voice & Tone Guidelines</h2>
                    <p>Pragmatic rules and concrete writing examples mapping to target voice dimensions.</p>
                </div>
                <div class="grid-2">
                    {% for rule in voice %}
                    <div class="voice-card">
                        <div class="voice-dimension">Guideline #{{ loop.index }}</div>
                        <div class="voice-box do">
                            <span class="voice-label do">Do</span>
                            <p>{{ rule.do }}</p>
                        </div>
                        <div class="voice-box dont">
                            <span class="voice-label dont">Don't</span>
                            <p>{{ rule.dont }}</p>
                        </div>
                        <div class="voice-example">
                            <strong>Example in Action:</strong> "{{ rule.example }}"
                        </div>
                    </div>
                    {% endfor %}
                </div>
            </section>

            <!-- Taglines Section -->
            <section id="taglines">
                <div class="section-header">
                    <h2>Brand Taglines</h2>
                    <p>Curated variants reflecting core positioning and messaging framework.</p>
                </div>
                <div class="plain-card">
                    <ul class="plain-list">
                        {% for tagline in taglines %}
                        <li>{{ tagline }}</li>
                        {% endfor %}
                    </ul>
                </div>
            </section>

            <!-- Logo Concepts Section -->
            <section id="logo">
                <div class="section-header">
                    <h2>Logo & Visual Concepts</h2>
                    <p>Conceptual directions representing visual metaphor and geometry options.</p>
                </div>
                <div class="plain-card">
                    <ul class="plain-list">
                        {% for concept in logo_concepts %}
                        <li>{{ concept }}</li>
                        {% endfor %}
                    </ul>
                </div>
            </section>

            <footer>
                <p>&copy; 2026 BrandOS Service. Powered by Google DeepMind Gemma 4 & systemOS. All rights reserved.</p>
            </footer>
        </main>
    </div>
</body>
</html>
"""

class BrandExporter:
    def export_brand_kit(self, kit: BrandKit) -> str:
        """Renders the BrandKit into a self-contained premium dark-mode HTML guidelines page."""
        env = Environment(autoescape=select_autoescape(["html", "xml"]))
        template = env.from_string(HTML_TEMPLATE)
        
        # Convert Pydantic model to dictionary for Jinja rendering
        kit_dict = kit.model_dump()
        
        # URL-encode / safely escape the JSON data to embed in a data-URI for raw download
        import urllib.parse
        raw_json_str = kit.model_dump_json(indent=2)
        raw_json_uri = urllib.parse.quote(raw_json_str)
        
        # Render the template
        return template.render(
            name=kit_dict["name"],
            brief=kit_dict["brief"],
            colors=kit_dict["colors"],
            typography=kit_dict["typography"],
            voice=kit_dict["voice"],
            taglines=kit_dict["taglines"],
            logo_concepts=kit_dict["logo_concepts"],
            raw_json_uri=raw_json_uri
        )