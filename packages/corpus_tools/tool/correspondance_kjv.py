"""Génère data/source/openbible/correspondance_kjv.tsv (LUM-025).

Compare, chapitre par chapitre, le nombre de versets de la Segond 1910
(data/source/versification_reference.txt) au plus grand verset que cite
OpenBible.info (data/source/openbible/cross_references.txt, versification
de la KJV), puis écrit la table de correspondance. Méthode : voir
data/source/openbible/LICENCE.md.

Usage, depuis la racine du dépôt :  python packages/corpus_tools/tool/correspondance_kjv.py
"""
import collections
import pathlib

R = pathlib.Path(__file__).resolve().parents[3]
lines = (R / 'data/source/openbible/cross_references.txt').read_text(encoding='utf-8').splitlines()
mx = collections.defaultdict(int)
for l in lines[1:]:
    if not l.strip():
        continue
    a, b, v = l.split('\t')
    for r in [a] + b.split('-'):
        bk, c, vs = r.split('.')
        mx[(bk, int(c))] = max(mx[(bk, int(c))], int(vs))
ref = {}
ordre = []
for l in open(R / 'data/source/versification_reference.txt', encoding='utf-8'):
    if l.startswith('#') or not l.strip(): continue
    p = l.split(); ref[p[0]] = list(map(int, p[1:])); ordre.append(p[0])
corresp = []      # (kjv, segond, raison)
non_aligne = []
for b in ordre:
    seg = ref[b]
    kjv = [mx.get((b, c), 0) for c in range(1, len(seg) + 1)]
    if b == 'Ps':
        for c, (s, k) in enumerate(zip(seg, kjv), 1):
            d = s - k
            if d:
                assert d in (1, 2), (c, s, k)
                for v in range(1, k + 1):
                    corresp.append((f'Ps.{c}.{v}', f'Ps.{c}.{v + d}', f'titre du psaume compté comme verset{"s 1-2" if d == 2 else " 1"}'))
        continue
    # segments de chapitres dont les totaux se rejoignent
    c = 0
    while c < len(seg):
        if seg[c] == kjv[c]:
            c += 1; continue
        debut = c; S = K = 0; j = c
        while j < len(seg) and seg[j] != kjv[j]:
            S += seg[j]; K += kjv[j]; j += 1
            if S == K: break
        if S != K:
            # division de verset différente à l'intérieur du chapitre : on
            # garde les mêmes identifiants pour ce chapitre.
            non_aligne.append((b, debut + 1, seg[debut], kjv[debut]))
            # versets KJV en trop en fin de chapitre : rattachés au dernier
            # verset Segond, pour ne pas perdre leurs votes.
            for v in range(seg[debut] + 1, kjv[debut] + 1):
                corresp.append((f'{b}.{debut + 1}.{v}', f'{b}.{debut + 1}.{seg[debut]}', 'division de verset différente : rattaché au dernier verset du chapitre'))
            c = debut + 1; continue
        c = j
        chs = list(range(debut + 1, c + 1))
        kv = [(ch, v) for ch in chs for v in range(1, kjv[ch - 1] + 1)]
        sv = [(ch, v) for ch in chs for v in range(1, seg[ch - 1] + 1)]
        for (kc, kvv), (sc, svv) in zip(kv, sv):
            if (kc, kvv) != (sc, svv):
                corresp.append((f'{b}.{kc}.{kvv}', f'{b}.{sc}.{svv}', f'limite de chapitre différente ({b} {chs[0]}-{chs[-1]})'))
print(len(corresp), 'correspondances')
print('chapitres à division de verset différente :', non_aligne)
out = ['# Correspondance entre la versification d’OpenBible.info (KJV) et celle de la Segond 1910 (LUM-025).',
       '#',
       '# Une ligne par verset dont l’identifiant diffère : identifiant KJV, identifiant Segond, raison.',
       '# Tout verset absent de cette table a le même identifiant dans les deux versifications.',
       '# Construite le 4 décembre 2026 en comparant le nombre de versets de chaque chapitre (table',
       '# data/source/versification_reference.txt) au plus grand verset cité par OpenBible.info :',
       '# - Psaumes : la Segond compte le titre comme verset 1 (parfois 1 et 2) ; le verset KJV n',
       '#   devient le verset n+1 (ou n+2).',
       '# - Ailleurs : quand une limite de chapitre diffère (Exode 7-8, Lévitique 5-6…), les versets',
       '#   des chapitres concernés sont mis en correspondance dans l’ordre.',
       '# - Division de verset différente à l’intérieur d’un chapitre (1 Samuel 20, Marc 9…) : les',
       '#   identifiants restent les mêmes ; un verset KJV en trop en fin de chapitre est rattaché',
       '#   au dernier verset Segond. Liste dans LICENCE.md. LUM-015 complétera cette table en J2.',
       '']
out += [f'{k}\t{s}\t{r}' for k, s, r in corresp]
open(R / 'data/source/openbible/correspondance_kjv.tsv', 'w', encoding='utf-8', newline='\n').write('\n'.join(out) + '\n')
