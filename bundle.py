from pathlib import Path
import base64
base=Path(__file__).resolve().parent
out=base
html=(base/'index.html').read_text()
html=html.replace('<link rel="manifest" href="manifest.webmanifest">','')
html=html.replace('<link rel="stylesheet" href="style.css">','<style>\n'+(base/'style.css').read_text()+'\n</style>')
for script in ['cloud-config.js','vendor/auth.js','cloud.js','game.js']:
 code=(base/script).read_text().replace('</script',r'<\/script')
 html=html.replace(f'<script src="{script}"></script>','<script>\n'+code+'\n</script>')
html+='\n<!--\n'+(base/'vendor/LICENSE').read_text()+'\n-->'
for src in [*base.glob('art/*'),base/'font.ttf']:
 mime='font/ttf' if src.suffix=='.ttf' else 'image/webp'
 html=html.replace(str(src.relative_to(base)),'data:'+mime+';base64,'+base64.b64encode(src.read_bytes()).decode())
html+='\n<!--\n'+(base/'OFL.txt').read_text()+'\n-->'
(out/'GilehJa-Bazaar.html').write_text(html)
