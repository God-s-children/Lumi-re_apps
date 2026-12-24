/// Une vidéo de la chaîne YouTube « BibleProject - Français », jouée depuis
/// YouTube et jamais copiée : leurs conditions le permettent à une
/// application gratuite qui les cite à côté de la vidéo.
class VideoBible {
  const VideoBible(this.id, this.titre, [this.premier, this.dernier]);

  /// L'identifiant YouTube.
  final String id;
  final String titre;

  /// Les chapitres racontés ; `null` si la vidéo couvre tout le livre.
  final int? premier;
  final int? dernier;

  bool raconte(int chapitre) =>
      premier == null || (chapitre >= premier! && chapitre <= dernier!);
}

const videoBible = [VideoBible('gWJaxlYRSc0', "L'histoire de la Bible")];
const videoAncienTestament = [VideoBible('rUSQ1uS-yI0', 'Ancien Testament')];
const videoNouveauTestament = [VideoBible('52AO0zKCnA4', 'Nouveau Testament')];

/// Les résumés animés de chaque livre, par code OSIS. Vérifiés le
/// 24 décembre 2026 : tous en ligne et autorisés à l'intégration.
const videosDesLivres = <String, List<VideoBible>>{
  'Gen': [
    VideoBible('3m24IHVZ0XM', 'Genèse 1–11', 1, 11),
    VideoBible('NylJU42gNnU', 'Genèse 12–50', 12, 50),
  ],
  'Exod': [
    VideoBible('6gAkIXm4ZN8', 'Exode 1–18', 1, 18),
    VideoBible('GIdz46OiA5s', 'Exode 19–40', 19, 40),
  ],
  'Lev': [VideoBible('Bule8U5Hfu4', 'Lévitique')],
  'Num': [VideoBible('VxrSqvkN-BY', 'Nombres')],
  'Deut': [VideoBible('j8FrGTdho14', 'Deutéronome')],
  'Josh': [VideoBible('3r38RWz3k4c', 'Josué')],
  'Judg': [VideoBible('CJhCzmboXSQ', 'Juges')],
  'Ruth': [VideoBible('vwh7UOJYCGw', 'Ruth')],
  '1Sam': [VideoBible('IfyG_XDWZBU', '1 Samuel')],
  '2Sam': [VideoBible('a8yoTzGxOTU', '2 Samuel')],
  '1Kgs': [VideoBible('uNfWBrrMn4Y', '1–2 Rois')],
  '2Kgs': [VideoBible('uNfWBrrMn4Y', '1–2 Rois')],
  '1Chr': [VideoBible('zlz7aB9Zmhc', '1–2 Chroniques')],
  '2Chr': [VideoBible('zlz7aB9Zmhc', '1–2 Chroniques')],
  'Ezra': [VideoBible('twgdre6_vdE', 'Esdras-Néhémie')],
  'Neh': [VideoBible('twgdre6_vdE', 'Esdras-Néhémie')],
  'Esth': [VideoBible('wB1_ziugZB8', 'Esther')],
  'Job': [VideoBible('xRQ5ctHjhBs', 'Job')],
  'Ps': [VideoBible('T-DvRiiLS1Y', 'Psaumes')],
  'Prov': [VideoBible('aY3R8FpE92Q', 'Proverbes')],
  'Eccl': [VideoBible('VURWsXy1nww', 'Ecclésiaste')],
  'Song': [VideoBible('YE-TO4LMbtQ', 'Cantique des cantiques')],
  'Isa': [
    VideoBible('eOmd1d-6Whw', 'Ésaïe 1–39', 1, 39),
    VideoBible('ztaPgwQ5j8k', 'Ésaïe 40–66', 40, 66),
  ],
  'Jer': [VideoBible('qTz_5zFBDsc', 'Jérémie')],
  'Lam': [VideoBible('nY4dZgLRzSg', 'Lamentations')],
  'Ezek': [
    VideoBible('4Yr9DEYJ9IU', 'Ézéchiel 1–33', 1, 33),
    VideoBible('MyFcRxLzW6g', 'Ézéchiel 34–48', 34, 48),
  ],
  'Dan': [VideoBible('5RyZ2lceuPA', 'Daniel')],
  'Hos': [VideoBible('cFUsMnQe1Ts', 'Osée')],
  'Joel': [VideoBible('KyfKz8DrhVk', 'Joël')],
  'Amos': [VideoBible('8sRTnbX_TJY', 'Amos')],
  'Obad': [VideoBible('RgTE--fi8m0', 'Abdias')],
  'Jonah': [VideoBible('DNjuAr9c7VU', 'Jonas')],
  'Mic': [VideoBible('dmS-4-0cx5g', 'Michée')],
  'Nah': [VideoBible('7rBdJ1JZo9A', 'Nahum')],
  'Hab': [VideoBible('lBQbCKsvwCI', 'Habacuc')],
  'Zeph': [VideoBible('oiTxzjDvjgk', 'Sophonie')],
  'Hag': [VideoBible('DOoPKFpFZZE', 'Aggée')],
  'Zech': [VideoBible('vyQme1-Libg', 'Zacharie')],
  'Mal': [VideoBible('2ENSIn3OOyE', 'Malachie')],
  'Matt': [
    VideoBible('wOJY7gRBkNU', 'Matthieu 1–13', 1, 13),
    VideoBible('mq0vO1vNVfY', 'Matthieu 14–28', 14, 28),
  ],
  'Mark': [VideoBible('9NhjIuy6_oo', 'Marc')],
  'Luke': [
    VideoBible('Bo46uU2IF9w', 'Luc 1–9', 1, 9),
    VideoBible('O-Za0jggT8Q', 'Luc 10–24', 10, 24),
  ],
  'John': [
    VideoBible('QReuhS_R8Kk', 'Jean 1–12', 1, 12),
    VideoBible('isJCKKCZx5A', 'Jean 13–21', 13, 21),
  ],
  'Acts': [
    VideoBible('YLnUYCSWD9k', 'Actes 1–12', 1, 12),
    VideoBible('M7Xgd_7bfpA', 'Actes 13–28', 13, 28),
  ],
  'Rom': [
    VideoBible('8EJmsrA0H4M', 'Romains 1–4', 1, 4),
    VideoBible('TYxbJrDgZRg', 'Romains 5–16', 5, 16),
  ],
  '1Cor': [VideoBible('q99CrlpKBrw', '1 Corinthiens')],
  '2Cor': [VideoBible('e0ivaY94HjA', '2 Corinthiens')],
  'Gal': [VideoBible('3elnA_n3nWc', 'Galates')],
  'Eph': [VideoBible('7pUE5wvhbBI', 'Éphésiens')],
  'Phil': [VideoBible('ei_5jKbrUJM', 'Philippiens')],
  'Col': [VideoBible('d9lcTLTNSF4', 'Colossiens')],
  '1Thess': [VideoBible('lTz0CuviQPE', '1 Thessaloniciens')],
  '2Thess': [VideoBible('CSLk-ULxAik', '2 Thessaloniciens')],
  '1Tim': [VideoBible('2diOsOpbZU4', '1 Timothée')],
  '2Tim': [VideoBible('ybNEUUSEfoI', '2 Timothée')],
  'Titus': [VideoBible('2aNe6TsB64w', 'Tite')],
  'Phlm': [VideoBible('6FHGUa1Usfc', 'Philémon')],
  'Heb': [VideoBible('scvkhZ5DyhQ', 'Hébreux')],
  'Jas': [VideoBible('_hXVE65I2tw', 'Jacques')],
  '1Pet': [VideoBible('Pd_6DiSLRAI', '1 Pierre')],
  '2Pet': [VideoBible('w6JiduuSdnQ', '2 Pierre')],
  '1John': [VideoBible('N-q8TaM8opA', '1–3 Jean')],
  '2John': [VideoBible('N-q8TaM8opA', '1–3 Jean')],
  '3John': [VideoBible('N-q8TaM8opA', '1–3 Jean')],
  'Jude': [VideoBible('whrJ5C45tgU', 'Jude')],
  'Rev': [
    VideoBible('cAOAPSfpbR4', 'Apocalypse 1–11', 1, 11),
    VideoBible('HIfJZA9fwbM', 'Apocalypse 12–22', 12, 22),
  ],
};
