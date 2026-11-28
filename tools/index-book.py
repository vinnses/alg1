from pathlib import Path
import argparse
import json
import re
import unicodedata
import pymupdf as pdf

parser = argparse.ArgumentParser(description="Extrai os quadros de código da Parte II do PDF da disciplina.")
parser.add_argument("pdf", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
book = pdf.open(args.pdf)
flags = pdf.TEXTFLAGS_RAWDICT | pdf.TEXT_INHIBIT_SPACES
entries = []
current = ''
for page in list(book)[176:352]:
    printed = page.number + 1 - 11
    if printed < 169 or printed > 337: continue
    chapter = 9 if printed < 231 else 10 if printed < 271 else 11 if printed < 285 else 12 if printed < 315 else 13
    if printed in (169,231,271,285,315): current = str(chapter)
    events = []
    for block in page.get_text('dict')['blocks']:
        for line in block.get('lines', []):
            spans = line['spans']
            text = ' '.join(s['text'].strip() for s in spans)
            m = re.match(r'('+str(chapter)+r'\.\d+(?:\.\d+)?)$',text)
            if m and spans[0]['font'].startswith('SFBX') and spans[0]['size'] > 10 and line['bbox'][1]>30:
                events.append((line['bbox'][1], 'section', m[1], None))
    horizontal = [d['rect'] for d in page.get_drawings() if d['rect'].width > 430 and d['rect'].height < 0.1]
    for top, bottom in zip(horizontal[::2], horizontal[1::2]):
        if top.y0 >= bottom.y0 or abs(top.x0 - bottom.x0)>0.3: continue
        bounds=pdf.Rect(top.x0-1,top.y0+0.1,bottom.x1+1,bottom.y0-0.1)
        lines = []
        for block in page.get_text('rawdict', clip=bounds, flags=flags)['blocks']:
            for line in block.get('lines', []):
                fragments = []
                last_x = None
                for span in line['spans']:
                    for ch in span['chars']:
                        x=ch['bbox'][0]
                        if last_x is not None and x-last_x>1.8 and not ch['c'].isspace() and fragments and not fragments[-1].isspace():
                            fragments.append(' ')
                        fragments.append(ch['c'])
                        last_x=ch['bbox'][2]
                text=''.join(fragments)
                lines.append((line['bbox'][1],line['bbox'][0],text))
        y=bottom.y0
        if not lines: continue
        left=min(x for _,x,_ in lines)
        logical = []
        for ytext,x,t in sorted(lines):
            if logical and abs(ytext-logical[-1][0])<1:
                logical[-1][2] += ' ' + t.strip()
            else:
                logical.append([ytext,x,t.strip()])
        code='\n'.join(' '*round(max(x-left,0)/3)+t for _,x,t in logical)
        code=unicodedata.normalize('NFKC',code).replace('’',"'").replace('‘',"'").replace('∗','*').replace('−','-')
        code = re.sub(r'(?<!\w)i\s+f(?!\w)', 'if', code)
        code = re.sub(r'(?<=\.)\s+(?=\.)', '', code)
        labels = list(dict.fromkeys((kind.lower(), name) for kind,name in re.findall(r'^\s*(program|function|procedure)\s+([A-Za-z_]\w*)',code,re.I|re.M)))
        caption = page.get_text(clip=pdf.Rect(40,y+1,600,y+48)).strip()
        matched=re.search(r'Figura\s+('+str(chapter)+r'\.\d+):\s*([^\n]+)',caption)
        title=unicodedata.normalize('NFKC',matched[2].strip().removesuffix('.')) if matched else ''
        figure=matched[1] if matched else None
        events.append((top.y0,'source', {'pagina':printed,'paginaPdf':page.number+1, 'figura':figure,'titulo':title,'source':code+'\n', 'rotinas':labels},None))
    for _,typ,value,_ in sorted(events,key=lambda e:e[0]):
        if typ=='section':
            current=value
            continue
        if current.split('.')[:2] in [c.split('.') for c in ['9.10','9.11','10.6','11.4','12.3','13.3']]: continue
        value['secao']=current
        entries.append(value)
args.output.write_text(json.dumps(entries, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
