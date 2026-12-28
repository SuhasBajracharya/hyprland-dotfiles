"""Generate user-local theme files from the installed Kvantum and Papirus assets."""
from pathlib import Path
import re, shutil, sys, subprocess, json

stage = Path(sys.argv[1])
home = Path.home()
cfg = stage/'.config'
share = stage/'.local/share'
src = Path('/usr/share')
local = home/'.local/opt/gruvbox/usr/share'
if not (src/'Kvantum/KvGnomeDark').exists():
    src = local
kv = cfg/'Kvantum/Gruvbox'
kv.mkdir(parents=True)
colors = {
    '353535':'2c2a24','2d2d2d':'1d2021','303030':'242422','323232':'302e29',
    '333333':'3a372f','15539e':'96552f','1b1b1b':'1d2021','eeeeec':'ebdbb2',
    'ffffff':'ebdbb2','555555':'665c54','5a5a5a':'7c6f64','464646':'504945',
    '2eb8e6':'83a598','ff6666':'d3869b','b74aff':'d3869b','a0a0a0':'a89984',
    '373737':'3a372f','393939':'3a372f','3c3c3c':'504945','171717':'191b1c',
}
for ext in ('svg','kvconfig'):
    text = (src/f'Kvantum/KvGnomeDark/KvGnomeDark.{ext}').read_text()
    text = re.sub(r'#([0-9A-Fa-f]{6})', lambda m:'#'+colors.get(m[1].lower(),m[1]),text)
    text = text.replace('=white','=#ebdbb2').replace('respect_DE=true','respect_DE=false')
    text = text.replace('highlight.text.color=#ebdbb2','highlight.text.color=#fff4d4')
    (kv/f'Gruvbox.{ext}').write_text(text)

papirus = Path('/usr/share/icons/Papirus-Dark')
if not papirus.exists():
    papirus = home/'.local/share/icons/Papirus-Dark'
if not papirus.exists():
    sys.exit('Papirus-Dark is missing. Install papirus-icon-theme first.')
icons = share/'icons/Gruvbox-Papirus'
dirs = []
for size in (16,22,24,32,48,64):
    name = f'{size}x{size}/places'
    for icon in (papirus/name).glob('folder-orange*.svg'):
        if name not in dirs:
            dirs.append(name)
            (icons/name).mkdir(parents=True)
        shutil.copyfile(icon,icons/name/icon.name.replace('folder-orange','folder'))
index = '[Icon Theme]\nName=Gruvbox-Papirus\nInherits=Papirus-Dark,Adwaita,hicolor\nDirectories='+','.join(dirs)+'\n'
for d in dirs:
    index += f'\n[{d}]\nSize={d.split("x")[0]}\nType=Fixed\nContext=Places\n'
(icons/'index.theme').write_text(index)

def merge(name,entries):
    out = cfg/name
    if (home/'.config'/name).is_file():
        shutil.copyfile(home/'.config'/name,out)
    for group,key,value in entries:
        subprocess.run(['kwriteconfig6','--file',str(out),'--group',group,'--key',key,value],check=True)

kde = [('Icons','Theme','Gruvbox-Papirus'),('General','ColorScheme','Gruvbox'),
       ('General','TerminalApplication','kitty'),('General','TerminalService','kitty.desktop'),
       ('KDE','widgetStyle','kvantum'),('Toolbar style','ToolButtonStyle','IconOnly')]
scheme = ''
for area,bg in {'View':'29,32,33','Window':'44,42,36','Button':'58,55,47',
                'Tooltip':'44,42,36','Selection':'150,85,47','Header':'44,42,36'}.items():
    group = 'Colors:'+area
    scheme += f'[{group}]\n'
    for key,value in {'BackgroundNormal':bg,'BackgroundAlternate':'50,47,41',
        'ForegroundNormal':'235,219,178','ForegroundInactive':'168,153,132',
        'DecorationFocus':'208,139,87','DecorationHover':'191,170,128',
        'ForegroundLink':'131,165,152','ForegroundVisited':'211,134,155',
        'ForegroundNegative':'251,73,52','ForegroundPositive':'184,187,38',
        'ForegroundNeutral':'250,189,47','ForegroundActive':'250,189,47'}.items():
        kde.append((group,key,value))
        scheme += f'{key}={value}\n'
(share/'color-schemes').mkdir(parents=True)
(share/'color-schemes/Gruvbox.colors').write_text(scheme+'[General]\nName=Gruvbox\nColorScheme=Gruvbox\n')
merge('kdeglobals',kde)
# Dolphin's automatic palette can use light-mode text on Kvantum's dark views.
merge('dolphinrc',[('UiSettings','ColorScheme','Gruvbox'),
    ('MainWindow','MenuBar','Disabled'),('IconsMode','PreviewSize','80'),
    ('IconsMode','IconSize','64'),('KFileDialog Settings','Places Icons Auto-resize','false'),
    ('KFileDialog Settings','Places Icons Static Size','20')])
p = cfg/'swaync/config.json'
data = json.loads(p.read_text())
devices = sorted(Path('/sys/class/backlight').glob('*'))
if devices:
    data['widget-config']['backlight']['device'] = devices[0].name
else:
    data['widgets'].remove('backlight')
p.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n')
