import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:outwarr/interne/ChatPage.dart';

class MessageriesPage extends StatefulWidget {
  const MessageriesPage({super.key});

  @override
  State<MessageriesPage> createState() => _MessageriesPageState();
}

class _MessageriesPageState extends State<MessageriesPage> {
  static const Color navy = Color(0xFF1B3A4B);
  static const Color cream = Color(0xFFF9F3EF);

  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';
  bool _isLoadingUser = true;
  String _userType = 'personnel';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      if (_currentUid.isEmpty) return;
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUid)
          .get();
      final data = userDoc.data() ?? {};
      if (!mounted) return;
      setState(() {
        _userType =
            (data['type'] ?? data['entrepriseOuPersonnel'] ?? 'personnel')
                .toString()
                .toLowerCase();
      });
    } catch (_) {
      // Keep default values.
    } finally {
      if (mounted) {
        setState(() => _isLoadingUser = false);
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
        elevation: 0,
        title: const Text(
          'Messagerie',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoadingUser
          ? const Center(child: CircularProgressIndicator(color: navy))
          : Column(
              children: [
                if (_userType == 'personnel') _personnelHeader(),
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('conversations')
                        .where('participants', arrayContains: _currentUid)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: navy),
                        );
                      }
                      if (snapshot.hasError) {
                        return _emptyState(
                          Icons.wifi_off_rounded,
                          'Erreur de chargement',
                          '${snapshot.error}',
                        );
                      }

                      final docs = (snapshot.data?.docs ?? []).toList();
                      if (docs.isEmpty) {
                        return _emptyState(
                          Icons.chat_bubble_outline_rounded,
                          'Aucune conversation',
                          _userType == 'personnel'
                              ? 'Les entreprises vous contacteront ici.'
                              : 'Vos conversations apparaîtront ici.',
                        );
                      }

                      docs.sort((a, b) {
                        final ad =
                            (a.data()
                                as Map<String, dynamic>)['lastMessageTime'];
                        final bd =
                            (b.data()
                                as Map<String, dynamic>)['lastMessageTime'];
                        return _readDate(bd).compareTo(_readDate(ad));
                      });

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data =
                              docs[index].data() as Map<String, dynamic>;
                          final participants = List<String>.from(
                            data['participants'] ?? const [],
                          );
                          final otherUid = participants.firstWhere(
                            (id) => id != _currentUid,
                            orElse: () => '',
                          );
                          if (otherUid.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          final otherName =
                              (data['nom_$otherUid'] ?? 'Utilisateur')
                                  .toString();
                          final unread =
                              ((data['unread_$_currentUid'] ?? 0) as num)
                                  .toInt();
                          final lastMessage =
                              (data['lastMessage'] ?? 'Aucun message')
                                  .toString();

                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            title: Text(
                              otherName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: navy.withValues(alpha: 0.1),
                              child: Text(
                                otherName.isNotEmpty
                                    ? otherName[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            trailing: unread > 0
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      unread > 99 ? '99+' : '$unread',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                : null,
                            onTap: () async {
                              try {
                                await FirebaseFirestore.instance
                                    .collection('conversations')
                                    .doc(docs[index].id)
                                    .set({
                                      'unread_$_currentUid': 0,
                                    }, SetOptions(merge: true));
                              } catch (_) {}

                              if (!context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatPage(
                                    conversationId: docs[index].id,
                                    otherUid: otherUid,
                                    otherName: otherName,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _personnelHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: navy.withValues(alpha: 0.15)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Boite de reception',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Les entreprises vous contacteront ici apres votre candidature.',
            style: TextStyle(color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 72, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
