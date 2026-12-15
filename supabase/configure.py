"""Inject only a public Supabase URL and publishable client key before packaging."""
import os
from pathlib import Path
import re

url = os.getenv('GJ_SUPABASE_URL', '').rstrip('/')
key = os.getenv('GJ_SUPABASE_PUBLISHABLE_KEY', '')
if url or key:
    if not (re.fullmatch(r'https://[a-z0-9]+\.supabase\.co', url)
            and re.fullmatch(r'sb_publishable_[a-zA-Z0-9_-]+', key)):
        raise SystemExit('Expected public Supabase project URL and sb_publishable_ client key.')
    target = Path(__file__).resolve().parents[1] / 'cloud-config.js'
    target.write_text(f"window.GJ_PUBLIC = {{url:'{url}',key:'{key}'}};\n")
    print('Configured public game client')
