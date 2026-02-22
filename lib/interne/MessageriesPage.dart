// ═══════════════════════════════════════════════════════════════════════════
// FICHIER : MessageriesPage.dart
// Contient :
//   1. MessageriesPage   — liste de toutes les conversations
//   2. ChatPage          — écran de chat entre deux utilisateurs
// ═══════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ─────────────────────────────────────────────────────────────────────────────
// 1. LISTE DES CONVERSATIONS
// ─────────────────────────────────────────────────────────────────────────────

class MessageriesPage extends StatefulWidget {
  const MessageriesPage({Key? key}) : super(key: key);

  @override
  State<MessageriesPage> createState() => _MessageriesPageState();
}

class _MessageriesPageState extends State<MessageriesPage> {
  static const Color navy = Color(0xFF1B3A4B);
  static const Color cream = Color(0xFFF9F3EF);

  final String _currentUid =
      FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        title: const Text('Messagerie',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20)),
        automaticallyImplyLeading: false,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Toutes les conversations où l'utilisateur est participant
        stream: FirebaseFirestore.instance
            .collection('conversations')
            .where('participants', arrayContains: _currentUid)
            .orderBy('lastMessageTime', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: navy));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: docs.length,
            separatorBuilder: (_, __) => Divider(
                height: 1, indent: 80, color: Colors.grey.shade200),
            itemBuilder: (ctx, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              return _ConversationTile(
                convId: docs[i].id,
                data: data,
                currentUid: _currentUid,
              );
            },
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline_rounded,
              size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('Aucune conversation',
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('Vos messages apparaîtront ici',
              style: TextStyle(
                  fontSize: 14, color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tuile d'une conversation
// ─────────────────────────────────────────────────────────────────────────────

class _ConversationTile extends StatelessWidget {
  final String convId;
  final Map<String, dynamic> data;
  final String currentUid;

  static const Color navy = Color(0xFF1B3A4B);

  const _ConversationTile({
    required this.convId,
    required this.data,
    required this.currentUid,
  });

  @override
  Widget build(BuildContext context) {
    // Récupérer l'interlocuteur (l'autre participant)
    final List participants = data['participants'] ?? [];
    final String otherUid = participants
        .firstWhere((uid) => uid != currentUid, orElse: () => '');

    final String otherNom = data['nom_$otherUid'] ?? 'Utilisateur';
    final String otherType =
        data['type_$otherUid'] ?? 'personnel'; // "entreprise" ou "personnel"
    final String lastMessage = data['lastMessage'] ?? '';
    final int unread = data['unread_$currentUid'] ?? 0;
    final dynamic lastTime = data['lastMessageTime'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          // Marquer comme lu
          FirebaseFirestore.instance
              .collection('conversations')
              .doc(convId)
              .update({'unread_$currentUid': 0});

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatPage(
                convId: convId,
                otherUid: otherUid,
                otherNom: otherNom,
                otherType: otherType,
              ),
            ),
          );
        },
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        leading: _avatar(otherNom, otherType),
        title: Row(
          children: [
            Expanded(
              child: Text(otherNom,
                  style: TextStyle(
                      fontWeight: unread > 0
                          ? FontWeight.bold
                          : FontWeight.w600,
                      fontSize: 15,
                      color: Colors.black87)),
            ),
            Text(_formatTime(lastTime),
                style: TextStyle(
                    fontSize: 11,
                    color: unread > 0 ? navy : Colors.grey.shade500)),
          ],
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                lastMessage.isEmpty ? 'Aucun message' : lastMessage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: unread > 0
                      ? Colors.black87
                      : Colors.grey.shade500,
                  fontWeight: unread > 0
                      ? FontWeight.w500
                      : FontWeight.normal,
                ),
              ),
            ),
            if (unread > 0)
              Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('$unread',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String nom, String type) {
    final initiale =
        nom.isNotEmpty ? nom[0].toUpperCase() : '?';
    final bool isEntreprise = type == 'entreprise';
    return CircleAvatar(
      radius: 28,
      backgroundColor:
          isEntreprise ? navy : const Color(0xFFD4956A),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isEntreprise ? Icons.business : Icons.person,
            color: Colors.white,
            size: 14,
          ),
          Text(initiale,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
        ],
      ),
    );
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null) return '';
    try {
      final dt = (timestamp as dynamic).toDate() as DateTime;
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'maintenant';
      if (diff.inHours < 1) return '${diff.inMinutes} min';
      if (diff.inDays < 1) return '${dt.hour}h${dt.minute.toString().padLeft(2, '0')}';
      if (diff.inDays == 1) return 'Hier';
      if (diff.inDays < 7) return '${diff.inDays}j';
      return '${dt.day}/${dt.month}';
    } catch (_) {
      return '';
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. PAGE DE CHAT
// ─────────────────────────────────────────────────────────────────────────────

class ChatPage extends StatefulWidget {
  final String convId;
  final String otherUid;
  final String otherNom;
  final String otherType;

  const ChatPage({
    Key? key,
    required this.convId,
    required this.otherUid,
    required this.otherNom,
    required this.otherType,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final String _currentUid =
      FirebaseAuth.instance.currentUser?.uid ?? '';
  String _currentNom = '';
  String _currentType = 'personnel';
  bool _isSending = false;

  static const Color navy = Color(0xFF1B3A4B);
  static const Color cream = Color(0xFFF9F3EF);
  static const Color bubbleSent = Color(0xFF1B3A4B);
  static const Color bubbleReceived = Color(0xFFEFEFEF);

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _markAsRead();
  }

  Future<void> _loadCurrentUser() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(_currentUid)
        .get();
    if (mounted && doc.exists) {
      final data = doc.data()!;
      setState(() {
        _currentNom =
            '${data['prenom'] ?? ''} ${data['nom'] ?? ''}'.trim();
        _currentType =
            (data['entrepriseOuPersonnel'] ?? 'Personnel')
                    .toLowerCase() ==
                'entreprise'
            ? 'entreprise'
            : 'personnel';
      });
    }
  }

  Future<void> _markAsRead() async {
    await FirebaseFirestore.instance
        .collection('conversations')
        .doc(widget.convId)
        .update({'unread_$_currentUid': 0});
  }

  // ── Envoyer un message ────────────────────────────────────────────────────

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() => _isSending = true);
    _msgCtrl.clear();

    final now = FieldValue.serverTimestamp();

    try {
      final batch = FirebaseFirestore.instance.batch();
      final convRef = FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.convId);
      final msgRef = convRef.collection('messages').doc();

      // Ajouter le message
      batch.set(msgRef, {
        'senderId': _currentUid,
        'senderNom': _currentNom,
        'content': text,
        'timestamp': now,
        'isRead': false,
      });

      // Mettre à jour la conversation (lastMessage + compteur non lus)
      batch.update(convRef, {
        'lastMessage': text,
        'lastMessageTime': now,
        // Incrémenter les non-lus de l'autre utilisateur
        'unread_${widget.otherUid}':
            FieldValue.increment(1),
        'unread_$_currentUid': 0,
      });

      await batch.commit();

      // Scroll vers le bas
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: navy,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: widget.otherType == 'entreprise'
                  ? Colors.white.withOpacity(0.2)
                  : const Color(0xFFD4956A),
              child: Icon(
                widget.otherType == 'entreprise'
                    ? Icons.business
                    : Icons.person,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.otherNom,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                  Text(
                    widget.otherType == 'entreprise'
                        ? 'Entreprise'
                        : 'Candidat',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Messages ────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('conversations')
                  .doc(widget.convId)
                  .collection('messages')
                  .orderBy('timestamp', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: navy));
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(Icons.waving_hand_outlined,
                            size: 48,
                            color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text('Dites bonjour à ${widget.otherNom} !',
                            style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 14)),
                      ],
                    ),
                  );
                }

                final docs = snapshot.data!.docs;

                // Auto-scroll vers le bas à chaque nouveau message
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollCtrl.hasClients) {
                    _scrollCtrl.jumpTo(
                        _scrollCtrl.position.maxScrollExtent);
                  }
                });

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  itemCount: docs.length,
                  itemBuilder: (ctx, i) {
                    final msg = docs[i].data()
                        as Map<String, dynamic>;
                    final bool isMe =
                        msg['senderId'] == _currentUid;

                    // Afficher la date si premier message ou
                    // si plus de 5 min d'écart
                    bool showDate = i == 0;
                    if (i > 0) {
                      final prev = docs[i - 1].data()
                          as Map<String, dynamic>;
                      final prevTime = prev['timestamp'];
                      final currTime = msg['timestamp'];
                      if (prevTime != null && currTime != null) {
                        try {
                          final p =
                              (prevTime as dynamic).toDate()
                                  as DateTime;
                          final c =
                              (currTime as dynamic).toDate()
                                  as DateTime;
                          if (c.difference(p).inMinutes > 5) {
                            showDate = true;
                          }
                        } catch (_) {}
                      }
                    }

                    return Column(
                      children: [
                        if (showDate)
                          _DateSeparator(
                              timestamp: msg['timestamp']),
                        _MessageBubble(
                          content: msg['content'] ?? '',
                          isMe: isMe,
                          timestamp: msg['timestamp'],
                          senderNom: msg['senderNom'] ?? '',
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          // ── Saisie ──────────────────────────────────────────────────
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom + 10,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: Colors.grey.shade200, width: 1.5),
                ),
                child: TextField(
                  controller: _msgCtrl,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Écrire un message...',
                    hintStyle: TextStyle(
                        color: Colors.grey.shade400, fontSize: 14),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Bouton envoyer
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: GestureDetector(
                onTap: _isSending ? null : _sendMessage,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    color: navy,
                    shape: BoxShape.circle,
                  ),
                  child: _isSending
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bulle de message
// ─────────────────────────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final String content;
  final bool isMe;
  final dynamic timestamp;
  final String senderNom;

  static const Color navy = Color(0xFF1B3A4B);

  const _MessageBubble({
    required this.content,
    required this.isMe,
    required this.timestamp,
    required this.senderNom,
  });

  String _formatHour(dynamic ts) {
    if (ts == null) return '';
    try {
      final dt = (ts as dynamic).toDate() as DateTime;
      return '${dt.hour}h${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            CircleAvatar(
              radius: 14,
              backgroundColor: const Color(0xFFD4956A),
              child: Text(
                senderNom.isNotEmpty
                    ? senderNom[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
            ),
          if (!isMe) const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: isMe
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth:
                        MediaQuery.of(context).size.width * 0.72,
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMe ? navy : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isMe ? 18 : 4),
                      bottomRight: Radius.circular(isMe ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Text(
                    content,
                    style: TextStyle(
                        color: isMe ? Colors.white : Colors.black87,
                        fontSize: 14,
                        height: 1.4),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatHour(timestamp),
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
          if (isMe) const SizedBox(width: 6),
          if (isMe)
            CircleAvatar(
              radius: 14,
              backgroundColor: navy,
              child: const Icon(Icons.person,
                  color: Colors.white, size: 14),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Séparateur de date
// ─────────────────────────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  final dynamic timestamp;

  const _DateSeparator({required this.timestamp});

  String _formatDate(dynamic ts) {
    if (ts == null) return '';
    try {
      final dt = (ts as dynamic).toDate() as DateTime;
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inDays == 0) return 'Aujourd\'hui';
      if (diff.inDays == 1) return 'Hier';
      const mois = [
        '',
        'Jan',
        'Fév',
        'Mar',
        'Avr',
        'Mai',
        'Jun',
        'Jul',
        'Aoû',
        'Sep',
        'Oct',
        'Nov',
        'Déc'
      ];
      return '${dt.day} ${mois[dt.month]} ${dt.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = _formatDate(timestamp);
    if (label.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
              child: Divider(color: Colors.grey.shade300)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
              child: Divider(color: Colors.grey.shade300)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HELPER GLOBAL : créer ou ouvrir une conversation entre deux users
// ─────────────────────────────────────────────────────────────────────────────
//
// Appelez cette fonction depuis n'importe où dans l'app :
//
//   await ouvrirConversation(
//     context: context,
//     currentUid: myUid,
//     currentNom: 'Abba Ndiaye',
//     currentType: 'personnel',
//     otherUid: entrepriseUid,
//     otherNom: 'Senafel',
//     otherType: 'entreprise',
//   );
//
// ─────────────────────────────────────────────────────────────────────────────

Future<void> ouvrirConversation({
  required BuildContext context,
  required String currentUid,
  required String currentNom,
  required String currentType,
  required String otherUid,
  required String otherNom,
  required String otherType,
}) async {
  // ID unique = uids triés alphabétiquement (évite les doublons)
  final List<String> sorted = [currentUid, otherUid]..sort();
  final String convId = '${sorted[0]}_${sorted[1]}';

  final convRef = FirebaseFirestore.instance
      .collection('conversations')
      .doc(convId);

  final convDoc = await convRef.get();

  if (!convDoc.exists) {
    // Créer la conversation
    await convRef.set({
      'participants': [currentUid, otherUid],
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unread_$currentUid': 0,
      'unread_$otherUid': 0,
      // Noms et types pour affichage sans requête supplémentaire
      'nom_$currentUid': currentNom,
      'type_$currentUid': currentType,
      'nom_$otherUid': otherNom,
      'type_$otherUid': otherType,
    });
  }

  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatPage(
          convId: convId,
          otherUid: otherUid,
          otherNom: otherNom,
          otherType: otherType,
        ),
      ),
    );
  }
}