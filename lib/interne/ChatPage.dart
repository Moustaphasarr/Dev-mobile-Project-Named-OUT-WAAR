import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatPage extends StatefulWidget {
  final String conversationId;
  final String otherUid;
  final String otherName;

  const ChatPage({
    super.key,
    required this.conversationId,
    required this.otherUid,
    required this.otherName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const Color navy = Color(0xFF1B3A4B);
  static const Color cream = Color(0xFFF9F3EF);

  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
  final TextEditingController _messageCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  bool _isSending = false;
  bool _isMarkingRead = false;
  String _currentName = 'Utilisateur';
  String _currentType = 'personnel';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
    _markAllAsRead();
  }

  @override
  void dispose() {
    _messageCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentUser() async {
    try {
      if (_currentUid.isEmpty) return;
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUid)
          .get();
      final data = userDoc.data() ?? {};
      final prenom = (data['prenom'] ?? '').toString().trim();
      final nom = (data['nom'] ?? '').toString().trim();
      final mergedName = '$prenom $nom'.trim();
      if (!mounted) return;
      setState(() {
        _currentType =
            (data['type'] ?? data['entrepriseOuPersonnel'] ?? 'personnel')
                .toString()
                .toLowerCase();
        _currentName = mergedName.isEmpty ? 'Utilisateur' : mergedName;
      });
    } catch (_) {
      // Keep default values.
    }
  }

  Future<void> _markAllAsRead() async {
    if (_isMarkingRead || _currentUid.isEmpty) return;
    _isMarkingRead = true;
    try {
      final convRef = FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.conversationId);
      final snap = await convRef.collection('messages').get();
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snap.docs) {
        final data = doc.data();
        final fromOther = (data['senderId'] ?? '') != _currentUid;
        final unread = data['isRead'] != true;
        if (fromOther && unread) {
          batch.update(doc.reference, {'isRead': true});
        }
      }
      batch.set(convRef, {'unread_$_currentUid': 0}, SetOptions(merge: true));
      await batch.commit();
    } catch (_) {
      // Ignore read-sync failures.
    } finally {
      _isMarkingRead = false;
    }
  }

  void _scrollToBottom() {
    if (!_scrollCtrl.hasClients) return;
    _scrollCtrl.animateTo(
      _scrollCtrl.position.maxScrollExtent,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  Future<void> _sendMessage() async {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty || _isSending || _currentUid.isEmpty) return;

    setState(() => _isSending = true);
    try {
      final convRef = FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.conversationId);
      final msgRef = convRef.collection('messages').doc();
      final batch = FirebaseFirestore.instance.batch();

      batch.set(msgRef, {
        'senderId': _currentUid,
        'senderNom': _currentName,
        'content': text,
        'timestamp': FieldValue.serverTimestamp(),
        'isRead': false,
      });

      batch.set(convRef, {
        'participants': [_currentUid, widget.otherUid],
        'lastMessage': text,
        'lastMessageTime': FieldValue.serverTimestamp(),
        'unread_${widget.otherUid}': FieldValue.increment(1),
        'unread_$_currentUid': 0,
        'nom_$_currentUid': _currentName,
        'nom_${widget.otherUid}': widget.otherName,
        'type_$_currentUid': _currentType,
      }, SetOptions(merge: true));

      await batch.commit();
      _messageCtrl.clear();
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur envoi message: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  DateTime _readDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: navy,
        title: Text(
          widget.otherName,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('conversations')
                  .doc(widget.conversationId)
                  .collection('messages')
                  .orderBy('timestamp')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: navy),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Erreur: ${snapshot.error}'));
                }

                final docs = snapshot.data?.docs ?? const [];
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _markAllAsRead();
                  _scrollToBottom();
                });

                if (docs.isEmpty) {
                  return const Center(
                    child: Text('Aucun message pour le moment'),
                  );
                }

                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final mine = data['senderId'] == _currentUid;
                    final content = (data['content'] ?? '').toString();
                    final dt = _readDate(data['timestamp']);
                    final hh = dt.hour.toString().padLeft(2, '0');
                    final mm = dt.minute.toString().padLeft(2, '0');

                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: mine ? navy : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: mine
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              content,
                              style: TextStyle(
                                color: mine ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$hh:$mm',
                              style: TextStyle(
                                fontSize: 11,
                                color: mine
                                    ? Colors.white70
                                    : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageCtrl,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Ecrire un message...',
                      fillColor: cream,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isSending ? null : _sendMessage,
                  icon: _isSending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
