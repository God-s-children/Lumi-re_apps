import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../livre/catalogue.dart';
import '../../partie/session_partie.dart';
import '../../providers/livre.dart';
import '../question/vue_question.dart';

/// Partie entre 2, 3 ou 4 joueurs, sur cet appareil (LUM-151 à LUM-155).
///
/// Chacun joue à son tour. La bonne réponse n'apparaît que lorsque tout
/// le monde a répondu. La discussion écrite et le micro sont fermés
/// pendant la question.
class EcranPartie extends ConsumerWidget {
  const EcranPartie({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final etat = ref.watch(sessionPartieProvider);
    final session = ref.read(sessionPartieProvider.notifier);
    if (!etat.prete) {
      return const Scaffold(
        body: Center(child: Text('Préparation de la partie…')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Jouer ensemble')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (etat.erreur != null) ...[
            Text(etat.erreur!),
            const SizedBox(height: 12),
          ],
          if (etat.prenom.isEmpty)
            _Prenom(onValider: session.definirPrenom)
          else if (etat.annulee)
            _Annonce(
              texte: 'La partie a été annulée.',
              action: 'Retour aux livres',
              onAction: () {
                session.quitterBilan();
                context.go('/livres');
              },
            )
          else if (etat.bilan != null)
            _Bilan(
              etat: etat,
              session: session,
              onRetour: () {
                session.quitterBilan();
                context.go('/livres');
              },
            )
          else if (etat.correction != null)
            _Correction(
              etat: etat,
              session: session,
              onSuivante: session.questionSuivante,
            )
          else if (etat.question != null)
            _Tour(etat: etat, onReponse: session.repondre)
          else if (etat.code.isEmpty)
            _Accueil(session: session, chargement: etat.chargement)
          else
            _Attente(etat: etat, session: session),
        ],
      ),
    );
  }
}

class _Prenom extends StatefulWidget {
  const _Prenom({required this.onValider});

  final Future<void> Function(String prenom) onValider;

  @override
  State<_Prenom> createState() => _PrenomState();
}

class _PrenomState extends State<_Prenom> {
  final _champ = TextEditingController();

  @override
  void dispose() {
    _champ.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Indiquez votre prénom. Il sera visible des autres joueurs. Votre adresse électronique ne l\'est pas.',
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _champ,
          decoration: const InputDecoration(labelText: 'Prénom'),
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => widget.onValider(_champ.text),
          child: const Text('Continuer'),
        ),
      ],
    );
  }
}

class _Accueil extends ConsumerStatefulWidget {
  const _Accueil({required this.session, required this.chargement});

  final SessionPartie session;
  final bool chargement;

  @override
  ConsumerState<_Accueil> createState() => _AccueilState();
}

class _AccueilState extends ConsumerState<_Accueil> {
  int _places = 2;
  int _niveau = 1;
  String? _livreId;
  String _nomLivre = '';
  final _code = TextEditingController();
  final _prenom = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _prenom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogue = ref.watch(catalogueProvider);
    final livres = [
      for (final groupe in catalogue.asData?.value ?? const <GroupeCatalogue>[])
        for (final ligne in groupe.livres) ligne.livre,
    ];
    _livreId ??= livres.isEmpty ? null : livres.first.id;
    final livre = livres.where((livre) => livre.id == _livreId).firstOrNull;
    if (livre != null) _nomLivre = livre.shortName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Sur cet appareil, les joueurs jouent à tour de rôle. Choisissez 2, 3 ou 4 places.',
        ),
        const SizedBox(height: 12),
        if (livres.isEmpty)
          const Text('Lecture des livres…')
        else
          DropdownButton<String>(
            isExpanded: true,
            value: _livreId,
            items: [
              for (final livre in livres)
                DropdownMenuItem(value: livre.id, child: Text(livre.shortName)),
            ],
            onChanged: (id) => setState(() {
              _livreId = id;
              _niveau = 1;
            }),
          ),
        const SizedBox(height: 8),
        DropdownButton<int>(
          isExpanded: true,
          value: _niveau,
          items: [
            for (var n = 1; n <= (livre?.levelCount ?? 1); n++)
              DropdownMenuItem(value: n, child: Text('Niveau $n')),
          ],
          onChanged: (n) => setState(() => _niveau = n ?? 1),
        ),
        const SizedBox(height: 8),
        ChoixPlaces(
          places: _places,
          onChoisir: (places) => setState(() => _places = places),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: widget.chargement || _livreId == null
              ? null
              : () => widget.session.creer(
                  livreId: _livreId!,
                  nomLivre: _nomLivre,
                  niveau: _niveau,
                  places: _places,
                ),
          child: Text(widget.chargement ? 'Préparation…' : 'Créer la partie'),
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _code,
          decoration: const InputDecoration(labelText: 'Code'),
          textCapitalization: TextCapitalization.characters,
          maxLength: 6,
        ),
        TextField(
          controller: _prenom,
          decoration: const InputDecoration(labelText: 'Prénom'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => widget.session.rejoindre(_code.text, _prenom.text),
          child: const Text('Rejoindre'),
        ),
      ],
    );
  }
}

/// Choix exclusif : 2, 3 ou 4 joueurs.
class ChoixPlaces extends StatelessWidget {
  const ChoixPlaces({required this.places, required this.onChoisir, super.key});

  final int places;
  final ValueChanged<int> onChoisir;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final nombre in const [2, 3, 4])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: places == nombre
                  ? FilledButton(
                      onPressed: () => onChoisir(nombre),
                      child: Text('$nombre'),
                    )
                  : OutlinedButton(
                      onPressed: () => onChoisir(nombre),
                      child: Text('$nombre'),
                    ),
            ),
          ),
      ],
    );
  }
}

class _Attente extends StatefulWidget {
  const _Attente({required this.etat, required this.session});

  final EtatPartie etat;
  final SessionPartie session;

  @override
  State<_Attente> createState() => _AttenteState();
}

class _AttenteState extends State<_Attente> {
  final _prenom = TextEditingController();

  @override
  void dispose() {
    _prenom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final etat = widget.etat;
    final assez = etat.joueurs.length >= 2 && etat.joueurs.length < etat.places;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          etat.code,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 8),
        Text('${etat.joueurs.length} sur ${etat.places}'),
        for (final joueur in etat.joueurs) Text(joueur.nom),
        const SizedBox(height: 12),
        TextField(
          controller: _prenom,
          decoration: const InputDecoration(
            labelText: 'Prénom d\'un autre joueur',
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () {
            widget.session.ajouterJoueur(_prenom.text);
            _prenom.clear();
          },
          child: const Text('Ajouter'),
        ),
        if (etat.hote && assez) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: widget.session.commencerAuNombrePresent,
            child: const Text('Commencer à ce nombre'),
          ),
        ],
        if (etat.hote) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: widget.session.annuler,
            child: const Text('Annuler'),
          ),
        ],
        const SizedBox(height: 16),
        FilDiscussion(etat: etat, onEnvoyer: widget.session.envoyer),
        BoutonParler(etat: etat, session: widget.session),
      ],
    );
  }
}

class _Tour extends StatelessWidget {
  const _Tour({required this.etat, required this.onReponse});

  final EtatPartie etat;
  final ValueChanged<UserAnswer> onReponse;

  @override
  Widget build(BuildContext context) {
    final question = etat.question!;
    final nom = etat.joueurs
        .where((joueur) => joueur.compteId == etat.tourDe)
        .map((joueur) => joueur.nom)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Au tour de ${nom ?? '…'}'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final joueur in etat.joueurs)
              Text('${joueur.nom} : ${etat.scores[joueur.compteId] ?? 0}'),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 420,
          child: VueQuestion(
            key: ValueKey('${question.fingerprint}-${etat.tourDe}'),
            question: question,
            position: etat.position,
            total: 10,
            verses: etat.versets,
            bookName: etat.nomLivre,
            onValidate: onReponse,
          ),
        ),
        const Text('La discussion reprend après la correction.'),
      ],
    );
  }
}

class _Correction extends StatelessWidget {
  const _Correction({
    required this.etat,
    required this.session,
    required this.onSuivante,
  });

  final EtatPartie etat;
  final SessionPartie session;
  final VoidCallback onSuivante;

  @override
  Widget build(BuildContext context) {
    final correction = etat.correction!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final joueur in etat.joueurs)
          Text(
            '${joueur.nom} : ${correction.justeParJoueur[joueur.compteId] == true ? 'Juste !' : 'Ce n\'est pas la bonne réponse.'}',
          ),
        const SizedBox(height: 8),
        Text('Réponse attendue : ${correction.attendue}'),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: onSuivante,
          child: Text(
            etat.position == 10 ? 'Voir le bilan' : 'Question suivante',
          ),
        ),
        const SizedBox(height: 16),
        FilDiscussion(etat: etat, onEnvoyer: session.envoyer),
        BoutonParler(etat: etat, session: session),
      ],
    );
  }
}

class _Bilan extends StatelessWidget {
  const _Bilan({
    required this.etat,
    required this.session,
    required this.onRetour,
  });

  final EtatPartie etat;
  final SessionPartie session;
  final VoidCallback onRetour;

  @override
  Widget build(BuildContext context) {
    final bilan = etat.bilan!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(bilan.phrase, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        for (final ligne in bilan.lignes)
          Text('${ligne.rang}. ${ligne.nom} : ${ligne.score} / 10'),
        const SizedBox(height: 16),
        for (final joueur in etat.joueurs)
          if (joueur.compteId != etat.compteId)
            OutlinedButton(
              onPressed:
                  session.carnet.sontCamarades(etat.compteId, joueur.compteId)
                  ? null
                  : () => session.devenirCamarade(joueur.compteId),
              child: Text(
                session.carnet.sontCamarades(etat.compteId, joueur.compteId)
                    ? 'Camarades : ${joueur.nom}'
                    : 'Devenir camarades : ${joueur.nom}',
              ),
            ),
        const SizedBox(height: 12),
        FilDiscussion(etat: etat, onEnvoyer: session.envoyer),
        BoutonParler(etat: etat, session: session),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: onRetour,
          child: const Text('Retour aux livres'),
        ),
      ],
    );
  }
}

class _Annonce extends StatelessWidget {
  const _Annonce({
    required this.texte,
    required this.action,
    required this.onAction,
  });

  final String texte;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(texte),
        const SizedBox(height: 12),
        FilledButton(onPressed: onAction, child: Text(action)),
      ],
    );
  }
}

/// Fil écrit. Le champ est inactif pendant une question ouverte.
class FilDiscussion extends StatefulWidget {
  const FilDiscussion({required this.etat, required this.onEnvoyer, super.key});

  final EtatPartie etat;
  final ValueChanged<String> onEnvoyer;

  @override
  State<FilDiscussion> createState() => _FilDiscussionState();
}

class _FilDiscussionState extends State<FilDiscussion> {
  final _champ = TextEditingController();

  @override
  void dispose() {
    _champ.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ouvert = widget.etat.discussionOuverte;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final message in widget.etat.messages)
          Text('${message.nom} : ${message.texte}'),
        if (!ouvert) const Text('La discussion reprend après la correction.'),
        TextField(
          controller: _champ,
          enabled: ouvert,
          decoration: const InputDecoration(labelText: 'Message'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: ouvert
              ? () {
                  widget.onEnvoyer(_champ.text);
                  _champ.clear();
                }
              : null,
          child: const Text('Envoyer'),
        ),
      ],
    );
  }
}

class BoutonParler extends StatelessWidget {
  const BoutonParler({required this.etat, required this.session, super.key});

  final EtatPartie etat;
  final SessionPartie session;

  @override
  Widget build(BuildContext context) {
    if (etat.voixRepli) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text(
          'Le micro est désactivé. La discussion écrite reste disponible.',
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Listener(
        onPointerDown: (_) => session.parler(),
        onPointerUp: (_) => session.relacher(),
        child: SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: etat.discussionOuverte ? () {} : null,
            child: Text(
              etat.voixOuverte
                  ? 'Vous pouvez parler. Rien n\'est enregistré.'
                  : 'Parler',
            ),
          ),
        ),
      ),
    );
  }
}
