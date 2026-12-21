"""Première passe de relecture du lexique des noms propres (LUM-022), livre par
livre : applique les décisions d'un fichier JSON à data/lexiques/noms_propres.yaml
en gardant la mise en forme du fichier.

Décisions, pour les entrées « a_verifier » du livre donné :
  {"type": {"Babel": "lieu", ...}, "rejeter": {"O": "interjection", ...}}
Toute autre entrée a_verifier du livre est confirmée telle quelle.
Une entrée confirmée ou corrigée perd « a_verifier: true » et sa note ;
une entrée rejetée passe dans « rejetes », à sa place alphabétique.

Usage : python relire_lexique.py <Livre> <decisions.json>
"""
import json
import re
import sys

livre, chemin_decisions = sys.argv[1], sys.argv[2]
dec = json.load(open(chemin_decisions, encoding='utf-8'))
types, rejets = dec.get('type', {}), dec.get('rejeter', {})
p = 'data/lexiques/noms_propres.yaml'
lignes = open(p, encoding='utf-8').read().split('\n')

i_noms = lignes.index('noms:')
i_rej = lignes.index('rejetes:')
i_tr = lignes.index('a_trancher:')

# Découpe la section noms en blocs « - canonique: … ».
tete, blocs, courant = lignes[: i_noms + 1], [], None  # tete : jusqu'à « noms: »
for l in lignes[i_noms + 1 : i_rej]:
    if l.startswith('  - canonique:'):
        courant = [l]
        blocs.append(courant)
    elif l.strip() == '' or l.lstrip().startswith('#'):
        # Commentaire ou ligne vide : bloc à part, jamais supprimé.
        courant = None
        blocs.append([l])
    else:
        courant.append(l)

def champ(bloc, cle):
    for l in bloc:
        m = re.match(r'\s+(?:- )?' + cle + r': "?(.*?)"?$', l)
        if m:
            return m.group(1)
    return None

nouveaux, rejetes_ajoutes, vus = [], [], set()
for b in blocs:
    if not b[0].startswith('  - canonique:') or champ(b, 'livre') != livre \
            or champ(b, 'a_verifier') != 'true':
        nouveaux.append(b)
        continue
    nom = champ(b, 'canonique')
    vus.add(nom)
    if nom in rejets:
        rejetes_ajoutes.append((nom, rejets[nom]))
        if champ(b, 'variantes') not in ('[]', None):
            sys.exit(f'{nom} a des variantes : à traiter à la main')
        continue
    b = [l for l in b if not re.match(r'\s+(a_verifier|note):', l)]
    if nom in types:
        b = [re.sub(r'^(\s+type: ).*$', r'\g<1>' + types[nom], l) for l in b]
    nouveaux.append(b)

inconnus = (set(types) | set(rejets)) - vus
if inconnus:
    sys.exit(f'décisions sans entrée à vérifier dans {livre} : {sorted(inconnus)}')

# Section rejetes : paires de lignes « - forme » / « raison », triées.
rej = []
k = i_rej + 1
while k < i_tr:
    if lignes[k].startswith('  - forme:'):
        rej.append((lignes[k], lignes[k + 1]))
        k += 2
    else:
        k += 1
cle = lambda r: re.search(r'"(.*)"', r[0]).group(1)
for nom, raison in rejetes_ajoutes:
    nouveau = (f'  - forme: "{nom}"', f'    raison: "{raison}"')
    # Inséré à sa place alphabétique, sans retrier l'existant.
    pos = next((j for j, r in enumerate(rej) if cle(r) > nom), len(rej))
    rej.insert(pos, nouveau)

sortie = tete + [l for b in nouveaux for l in b] + ['rejetes:']
sortie += [l for r in rej for l in r]
sortie += lignes[i_tr:]
open(p, 'w', encoding='utf-8', newline='\n').write('\n'.join(sortie))
print(f'{livre} : {len(vus)} entrées relues, {len(types)} types corrigés, '
      f'{len(rejetes_ajoutes)} rejetées')
