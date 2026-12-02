part of 'main.dart';

/// The only global overlay. Keeps the Assistant available on every routed page.
class MTAlchemyRouteShell extends StatelessWidget {
  final Widget child;
  const MTAlchemyRouteShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.of(context).size.width < 600;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        Positioned(
          right: compact ? 14 : 24,
          bottom: compact ? 14 : 22,
          child: const FloatingAssistantButton(),
        ),
      ],
    );
  }
}

class FloatingAssistantButton extends StatelessWidget {
  const FloatingAssistantButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Open MT Alchemy assistant',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showVirtualAssistant(context),
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.deepBlue,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.yellow, width: 2),
              boxShadow: [BoxShadow(
                color: AppColors.deepBlue.withOpacity(0.22),
                blurRadius: 17,
                offset: const Offset(0, 7),
              )],
            ),
            child: const Icon(Icons.chat_bubble_outline_rounded,
                color: AppColors.yellow, size: 26),
          ),
        ),
      ),
    );
  }
}

class _MTChatMessage {
  final String message;
  final bool fromVisitor;
  const _MTChatMessage(this.message, {this.fromVisitor = false});
}

/// Working FAQ chat preview. Not advertised as AI before a secure API is connected.
class MTAlchemyAssistantChatDialog extends StatefulWidget {
  final ValueChanged<String> onNavigate;
  const MTAlchemyAssistantChatDialog({super.key, required this.onNavigate});

  @override
  State<MTAlchemyAssistantChatDialog> createState() => _MTAlchemyAssistantChatDialogState();
}

class _MTAlchemyAssistantChatDialogState extends State<MTAlchemyAssistantChatDialog> {
  final input = TextEditingController();
  final scrollController = ScrollController();
  final messages = <_MTChatMessage>[
    const _MTChatMessage('Hi! Welcome to MT Alchemy. I can help you find courses, services and products. What would you like to explore?'),
  ];
  String? _saveWarning;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  /// Load up to 30 recent exchanges for the signed-in account.
  Future<void> _loadHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return; // Guest chats remain local; do not enable public Firestore writes.
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('assistantChats')
          .doc(user.uid)
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .limit(30)
          .get();
      if (!mounted) return;
      final history = <_MTChatMessage>[];
      for (final doc in snapshot.docs.reversed) {
        final data = doc.data();
        final question = data['question'];
        final answer = data['answer'];
        if (question is String && answer is String) {
          history.add(_MTChatMessage(question, fromVisitor: true));
          history.add(_MTChatMessage(answer));
        }
      }
      if (history.isNotEmpty) {
        setState(() => messages.insertAll(1, history));
        _scrollToLatest();
      }
    } on FirebaseException {
      if (mounted) {
        setState(() => _saveWarning = 'Chat history could not be loaded.');
      }
    }
  }

  /// Save one question/answer exchange and an admin-visible chat summary.
  Future<void> _saveExchange(String question, String answer) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final chat = FirebaseFirestore.instance.collection('assistantChats').doc(user.uid);
      final message = chat.collection('messages').doc();
      final batch = FirebaseFirestore.instance.batch();
      batch.set(chat, {
        'userId': user.uid,
        'email': user.email ?? '',
        'lastQuestion': question,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      batch.set(message, {
        'userId': user.uid,
        'question': question,
        'answer': answer,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
      if (mounted && _saveWarning != null) {
        setState(() => _saveWarning = null);
      }
    } on FirebaseException {
      if (mounted) {
        setState(() => _saveWarning = 'This message was not saved. Check your Firestore rules or connection.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saveWarning = 'This message was not saved. Please try again.');
      }
    }
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    input.dispose();
    scrollController.dispose();
    super.dispose();
  }

  String _answerFor(String value) {
    final q = value.toLowerCase();
    if (q.contains('course') || q.contains('learn') || q.contains('training') || q.contains('study')) {
      return 'Visit Learning Hub to explore Emotional Intelligence, Mindfulness and Leadership courses. You can filter courses by topic.';
    }
    if (q.contains('certificate') || q.contains('quiz') || q.contains('test')) {
      return 'Your learning progress is saved to your account in Firebase. Complete the EQ course modules, take the final quiz and download your certificate after meeting the course requirements.';
    }
    if (q.contains('company') || q.contains('business') || q.contains('team') || q.contains('corporate') || q.contains('employer')) {
      return 'MT Alchemy offers corporate solutions in emotional intelligence, leadership, communication, team development and well-being. Visit For Organizations to enquire.';
    }
    if (q.contains('store') || q.contains('buy') || q.contains('product') || q.contains('workbook') || q.contains('price')) {
      return 'Browse digital and physical learning products in Store. You can add items to your cart, use our demo checkout and view saved orders. No real payment is charged.';
    }
    if (q.contains('contact') || q.contains('enquiry') || q.contains('help')) {
      return 'You can send an enquiry from our Contact page. Choose the service you are interested in and leave your message.';
    }
    if (q.contains('hello') || q.contains('hi') || q.contains('hey')) {
      return 'Hello! Try asking about courses, corporate services, certificates or the store.';
    }
    return 'I can help with courses, corporate programmes, learning certificates and the store. For a specific enquiry, please use our Contact page.';
  }

  void _send([String? suggested]) {
    final text = (suggested ?? input.text).trim();
    if (text.isEmpty) return;
    if (text.length > 500) {
      setState(() => _saveWarning = 'Please keep your question under 500 characters.');
      return;
    }
    final answer = _answerFor(text);
    setState(() {
      messages.add(_MTChatMessage(text, fromVisitor: true));
      messages.add(_MTChatMessage(answer));
      input.clear();
    });
    _scrollToLatest();
    _saveExchange(text, answer);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final narrow = size.width < 480;
    return Dialog(
      alignment: Alignment.bottomRight,
      insetPadding: EdgeInsets.fromLTRB(narrow ? 12 : 20, 12, narrow ? 12 : 23, 88),
      elevation: 12,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      child: SizedBox(
        width: narrow ? size.width - 24 : 380,
        height: size.height < 700 ? size.height * 0.65 : 520,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 14),
              decoration: const BoxDecoration(
                color: AppColors.deepBlue,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Row(children: [
                const Icon(Icons.auto_awesome_rounded, color: AppColors.yellow),
                const SizedBox(width: 10),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('MT Alchemy Virtual Assistant',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                    Text('Course & website FAQ',
                        style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ],
                )),
                IconButton(
                  tooltip: 'Close assistant',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                FirebaseAuth.instance.currentUser == null
                    ? 'Sign in to save your chat history.'
                    : 'Messages are saved to Firebase. Please avoid sharing sensitive information.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ),
            if (_saveWarning != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 5, 14, 0),
                child: Text(
                  _saveWarning!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Colors.redAccent),
                ),
              ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final item = messages[index];
                  return Align(
                    alignment: item.fromVisitor ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 305),
                      decoration: BoxDecoration(
                        color: item.fromVisitor ? AppColors.iceBlue : AppColors.background,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(item.message, style: const TextStyle(fontSize: 13, height: 1.45)),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(spacing: 5, runSpacing: 5, children: [
                ActionChip(label: const Text('Courses'), onPressed: () => _send('Courses')),
                ActionChip(label: const Text('Corporate'), onPressed: () => _send('Corporate training')),
                ActionChip(label: const Text('Store'), onPressed: () => _send('Store products')),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
              child: Row(children: [
                Expanded(child: TextField(
                  controller: input,
                  onSubmitted: (_) => _send(),
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: 'Ask a question...',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                )),
                IconButton(
                  tooltip: 'Send message',
                  onPressed: () => _send(),
                  icon: const Icon(Icons.send_rounded, color: AppColors.blue),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 9),
              child: TextButton(
                onPressed: () => widget.onNavigate('/contact'),
                child: const Text('Need more help? Contact us'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
