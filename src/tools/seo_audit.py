import re,os,sys,glob,json,collections
R=sys.argv[1]; os.chdir(R)
pages=[p for p in glob.glob('**/*.html',recursive=True) if not p.startswith(('media/','moving-systems/'))]
sm=open('sitemap.xml').read() if os.path.exists('sitemap.xml') else ''
issues=collections.defaultdict(list); titles=collections.defaultdict(list); descs=collections.defaultdict(list)
def url(p):
    u='/'+p[:-5]; return '/' if u=='/index' else u
exist=set(url(p) for p in pages)|set('/'+p for p in glob.glob('**/*',recursive=True) if os.path.isfile(p))
red=set()
for l in open('_redirects'):
    l=l.strip()
    if l and not l.startswith('#'): red.add(l.split()[0])
inlinks=collections.Counter()
for p in pages:
    h=open(p,encoding='utf-8',errors='ignore').read(); u=url(p)
    t=re.search(r'<title>(.*?)</title>',h,re.S); t=t.group(1).strip() if t else ''
    d=re.search(r'<meta name="description" content="([^"]*)"',h); d=d.group(1) if d else ''
    noidx='noindex' in (re.search(r'<meta name="robots"[^>]*>',h) or [''])[0] if re.search(r'<meta name="robots"[^>]*>',h) else False
    if not t: issues['no title'].append(u)
    elif len(t)>65: issues['title >65'].append(f'{u} ({len(t)})')
    elif len(t)<25: issues['title <25'].append(f'{u} ({len(t)})')
    if not d: issues['no description'].append(u)
    elif len(d)>165: issues['desc >165'].append(f'{u} ({len(d)})')
    elif len(d)<70: issues['desc <70'].append(f'{u} ({len(d)})')
    titles[t].append(u); descs[d].append(u)
    c=re.search(r'<link rel="canonical" href="([^"]*)"',h)
    if not c: issues['no canonical'].append(u)
    elif c.group(1).rstrip('/')!=('https://www.solvinglifellc.com'+u).rstrip('/'): issues['canonical mismatch'].append(f'{u} -> {c.group(1)}')
    n=len(re.findall(r'<h1[\s>]',h))
    if n!=1: issues[f'h1 count != 1'].append(f'{u} ({n})')
    for k in ['og:title','og:description','og:image','og:url','twitter:card']:
        if k not in h: issues['missing '+k].append(u)
    if 'application/ld+json' not in h: issues['no JSON-LD'].append(u)
    imgs=re.findall(r'<img\b[^>]*>',h)
    na=[i for i in imgs if not re.search(r'\balt=',i)]
    if na: issues['img without alt'].append(f'{u} ({len(na)})')
    nw=[i for i in imgs if not re.search(r'\bwidth=',i)]
    if nw: issues['img without width/height'].append(f'{u} ({len(nw)}/{len(imgs)})')
    if noidx: issues['noindex'].append(u)
    if not noidx and u not in ('/404',) and ('https://www.solvinglifellc.com'+u).rstrip('/') not in [x.rstrip('/') for x in re.findall(r'<loc>([^<]+)</loc>',sm)]: issues['not in sitemap'].append(u)
    for a in set(re.findall(r'href="(/[^"#?]*)',h)):
        a2=a.rstrip('/') or '/'
        a2=re.sub(r'\.html$','',a2)
        inlinks[a2]+=1
        if a2 not in exist and a2 not in red and not a2.startswith(('/api','/media','/img','/fonts','/f/','/moving-systems','/cdn-cgi')) :
            ok=any(r.endswith('*') and a2.startswith(r[:-1]) for r in red)
            if not ok: issues['broken internal link'].append(f'{u} -> {a}')
for t,us in titles.items():
    if t and len(us)>1: issues['duplicate title'].append(f'{t[:50]}: {us}')
for d,us in descs.items():
    if d and len(us)>1: issues['duplicate description'].append(f'{len(us)} pages: {us[:4]}')
for p in pages:
    u=url(p)
    if inlinks[u]==0 and u!='/' : issues['orphan (no internal links)'].append(u)
for l in re.findall(r'<loc>([^<]+)</loc>',sm):
    u=l.replace('https://www.solvinglifellc.com','') or '/'
    if u not in exist: issues['sitemap url missing page'].append(u)
print('pages',len(pages))
for k,v in sorted(issues.items(),key=lambda x:-len(x[1])):
    print(f'\n## {k}: {len(v)}'); print('\n'.join('  '+str(x)[:170] for x in v[:9]))
