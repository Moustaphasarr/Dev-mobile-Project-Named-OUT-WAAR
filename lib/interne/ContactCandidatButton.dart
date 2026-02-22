import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:outwarr/interne/ChatPage.dart';

class ContactCandidatButton extends StatefulWidget {
  final Map<String, dynamic> candidatureData;

  const ContactCandidatButton({super.key, required this.candidatureData});

  @override
  State<ContactCandidatButton> createState() => _ContactCandidatButtonState();
}

class _ContactCandidatButtonState extends State<ContactCandidatButton> {
  static const Color navy = Color(0xFF1B3A4B);
  bool _isLoading = false;

  bool get _canContact {
    final status = (widget.candidatureData['statut'] ?? '')
        .toString()
        .toLowerCase();
    return status == 'en attente' || status == 'accepté' || status == 'accepte';
  }

  Future<void> _ouvrirConversation() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final entrepriseUid = FirebaseAuth.instance.currentUser?.uid;
      if (entrepriseUid == null) {
        throw Exception('Utilisateur non connecté');
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(entrepriseUid)
          .get();
      final userType =
          (userDoc.data()?['type'] ??
                  userDoc.data()?['entrepriseOuPersonnel'] ??
                  '')
              .toString()
              .toLowerCase();
      if (userType != 'entreprise') {
        throw Exception('Seule une entreprise peut initier une conversation');
      }

      final candidatUid = (widget.candidatureData['candidatId'] ?? '')
          .toString();
      final candidatNom = (widget.candidatureData['candidatNom'] ?? 'Candidat')
          .toString();
      final offreTitre = (widget.candidatureData['offreTitre'] ?? 'ce poste')
          .toString();
      if (candidatUid.isEmpty) {
        throw Exception('Candidat introuvable');
      }

      final uids = [entrepriseUid, candidatUid]..sort();
      final convId = '${uids[0]}_${uids[1]}';
      final convRef = FirebaseFirestore.instance
          .collection('conversations')
          .doc(convId);

      final prenom = (userDoc.data()?['prenom'] ?? '').toString().trim();
      final nom = (userDoc.data()?['nom'] ?? '').toString().trim();
      final entrepriseNom = '$prenom $nom'.trim().isEmpty
          ? (widget.candidatureData['entrepriseNom'] ?? 'Entreprise').toString()
          : '$prenom $nom'.trim();
      final firstMessage =
          'Bonjour $candidatNom, nous avons bien reçu votre candidature pour le poste $offreTitre.';

      final convSnap = await convRef.get();
      if (!convSnap.exists) {
        final batch = FirebaseFirestore.instance.batch();
        batch.set(convRef, {
          'participants': uids,
          'lastMessage': firstMessage,
          'lastMessageTime': FieldValue.serverTimestamp(),
          'unread_$entrepriseUid': 0,
          'unread_$candidatUid': 1,
          'nom_$entrepriseUid': entrepriseNom,
          'nom_$candidatUid': candidatNom,
          'type_$entrepriseUid': 'entreprise',
          'type_$candidatUid': 'personnel',
        });
        batch.set(convRef.collection('messages').doc(), {
          'senderId': entrepriseUid,
          'senderNom': entrepriseNom,
          'content': firstMessage,
          'timestamp': FieldValue.serverTimestamp(),
          'isRead': false,
        });
        await batch.commit();
      }

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatPage(
            conversationId: convId,
            otherUid: candidatUid,
            otherName: candidatNom,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_canContact) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 36,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: _isLoading ? null : _ouvrirConversation,
        icon: _isLoading
            ? const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.chat_bubble_outline, size: 16),
        label: const Text('Contacter'),
      ),
    );
  }
}
