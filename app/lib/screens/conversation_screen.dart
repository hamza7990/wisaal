import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../data/mock.dart';
import '../data/models.dart';
import '../theme/colors.dart';
import '../widgets/app_scope.dart';
import '../widgets/conversation/composers.dart';
import '../widgets/conversation/deck.dart';
import '../widgets/conversation/message_list.dart';
import '../widgets/conversation/popovers.dart';
import '../widgets/conversation/sheets.dart';
import '../widgets/conversation/top_bar.dart';
import 'contexts_screen.dart';
import 'quick_statements_screen.dart';
import 'settings_screen.dart';

const double _floatingPreviewSize = 124;

/// The main screen: the conversation, the composer and every menu that opens
/// over it. The permission callbacks stand in for the platform prompts.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({
    super.key,
    this.requestMicrophone = mockRequestAccess,
    this.requestCamera = mockRequestAccess,
    this.initialMicrophone = MediaAccess.idle,
    this.initialCamera = MediaAccess.idle,
  });

  final Future<MediaAccess> Function() requestMicrophone;
  final Future<MediaAccess> Function() requestCamera;
  final MediaAccess initialMicrophone;
  final MediaAccess initialCamera;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final List<Message> _messages = List<Message>.of(mockConversation);
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final LayerLink _menuLink = LayerLink();
  final LayerLink _modalityLink = LayerLink();
  final LayerLink _contextLink = LayerLink();
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _messagesKey = GlobalKey();

  Turn _turn = Turn.you;
  Modality _modality = Modality.text;
  bool _setupOpen = false;
  bool _modalityOpen = false;
  bool _qrOpen = false;
  bool _quickOpen = false;
  bool _endOpen = false;
  bool _suggestionsOpen = false;
  bool _contextOpen = false;
  List<String> _quickPath = const [];
  List<String> _contextOptions = const [];
  String? _activeContext;
  bool _voicePaused = false;
  bool _signExpanded = true;
  Offset _signPosition = const Offset(16, 130);
  late MediaAccess _microphone = widget.initialMicrophone;
  late MediaAccess _camera = widget.initialCamera;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---- Turn and modality ----

  void _setTurn(Turn next) {
    _turn = next;
    if (next != Turn.you) {
      _suggestionsOpen = false;
      _contextOpen = false;
      _quickOpen = false;
    }
  }

  void _changeTurn() => _setTurn(_turn == Turn.you ? Turn.they : Turn.you);

  void _selectModality(Modality next) {
    final previous = _modality;
    setState(() {
      _modality = next;
      _modalityOpen = false;
      if (previous == Modality.speech && next != Modality.speech) {
        _releaseMicrophoneState();
      }
      if (previous == Modality.sign && next != Modality.sign) {
        _releaseCameraState();
      }
      if (next != Modality.text) {
        _suggestionsOpen = false;
        _quickOpen = false;
        _contextOpen = false;
      }
    });
  }

  void _toggleModality() {
    setState(() {
      _suggestionsOpen = false;
      _contextOpen = false;
      _modalityOpen = !_modalityOpen;
    });
  }

  // ---- Messages ----

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(Message(side: _turn, text: text));
      _controller.clear();
      _changeTurn();
    });
    _scrollToEnd();
  }

  void _addStatement(String text) {
    setState(() {
      _messages.add(Message(side: _turn, text: text));
      _changeTurn();
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _openEndConversation() {
    setState(() {
      _suggestionsOpen = false;
      _quickOpen = false;
      _contextOpen = false;
      _endOpen = true;
    });
  }

  void _endConversation() {
    setState(() {
      _releaseMicrophoneState();
      _releaseCameraState();
      _messages.clear();
      _controller.clear();
      _turn = Turn.you;
      _suggestionsOpen = false;
      _quickOpen = false;
      _contextOpen = false;
      _endOpen = false;
    });
  }

  // ---- suggestions, context and quick statements ----

  void _openSuggestions() {
    final store = AppScope.of(context);
    final options = <String>{
      for (final entry in store.contexts.allEntries) entry.text,
    }.toList();
    setState(() {
      _quickOpen = false;
      _modalityOpen = false;
      _contextOptions = options;
      if (_activeContext != null && !options.contains(_activeContext)) {
        _activeContext = null;
      }
      _contextOpen = false;
      _suggestionsOpen = true;
    });
  }

  void _openQuickStatements() {
    setState(() {
      _suggestionsOpen = false;
      _contextOpen = false;
      _quickPath = const [];
      _quickOpen = true;
    });
  }

  void _pickQuickStatement(String text) {
    setState(() {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      _quickOpen = false;
    });
  }

  // ---- Permissions ----

  void _releaseMicrophoneState() {
    if (_microphone == MediaAccess.granted) _microphone = MediaAccess.idle;
    _voicePaused = false;
  }

  void _releaseCameraState() {
    if (_camera == MediaAccess.granted) _camera = MediaAccess.idle;
    _signExpanded = true;
  }

  Future<void> _requestMicrophone() async {
    if (_microphone == MediaAccess.requesting) return;
    setState(() => _microphone = MediaAccess.requesting);
    final result = await widget.requestMicrophone();
    if (!mounted) return;
    setState(() {
      _microphone = result;
      if (result == MediaAccess.granted) _voicePaused = false;
    });
  }

  Future<void> _requestCamera() async {
    if (_camera == MediaAccess.requesting) return;
    setState(() => _camera = MediaAccess.requesting);
    final result = await widget.requestCamera();
    if (!mounted) return;
    setState(() => _camera = result);
  }

  void _releaseMicrophone() => setState(_releaseMicrophoneState);

  void _releaseCamera() => setState(_releaseCameraState);

  // ---- Floating camera preview ----

  Rect? _messagesRect() {
    final box = _messagesKey.currentContext?.findRenderObject() as RenderBox?;
    final stack = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || stack == null || !box.hasSize) return null;
    final origin = box.localToGlobal(Offset.zero, ancestor: stack);
    return origin & box.size;
  }

  void _toggleSignPreview() {
    setState(() {
      if (_signExpanded) {
        final rect = _messagesRect();
        if (rect != null) {
          _signPosition = Offset(
            _maxDouble(rect.left, rect.right - _floatingPreviewSize),
            rect.top + 8,
          );
        }
      }
      _signExpanded = !_signExpanded;
    });
  }

  void _dragSignPreview(DragUpdateDetails details) {
    final rect = _messagesRect();
    if (rect == null) return;
    final minX = rect.left;
    final maxX = _maxDouble(minX, rect.right - _floatingPreviewSize);
    final minY = rect.top + 8;
    final maxY = _maxDouble(minY, rect.bottom - _floatingPreviewSize - 8);
    setState(() {
      _signPosition = Offset(
        _clampDouble(_signPosition.dx + details.delta.dx, minX, maxX),
        _clampDouble(_signPosition.dy + details.delta.dy, minY, maxY),
      );
    });
  }

  static double _maxDouble(double a, double b) => a > b ? a : b;

  static double _clampDouble(double value, double low, double high) {
    if (value < low) return low;
    if (value > high) return high;
    return value;
  }

  // ---- Navigation ----

  void _closeSetupMenuThen(VoidCallback action) {
    setState(() => _setupOpen = false);
    action();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
    );
  }

  Future<void> _openQuickManager() async {
    final sent = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const QuickStatementsScreen()),
    );
    if (!mounted || sent == null) return;
    _addStatement(sent);
  }

  Future<void> _openContextsManager() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ContextsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isYourText = _turn == Turn.you && _modality == Modality.text;
    final showSuggestions = store.suggestionsEnabled && isYourText;
    final suggestionsVisible = showSuggestions && _suggestionsOpen;
    final showQuick = store.quickEnabled && isYourText;
    final quickVisible = showQuick && _quickOpen;
    final floatingPreview =
        _modality == Modality.sign &&
        !_signExpanded &&
        _camera == MediaAccess.granted;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          key: _stackKey,
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  ConversationTopBar(
                    menuLink: _menuLink,
                    menuOpen: _setupOpen,
                    onQrTap: () => setState(() => _qrOpen = true),
                    onSettingsTap: _openSettings,
                    onMenuTap: () => setState(() => _setupOpen = !_setupOpen),
                  ),
                  Expanded(
                    child: Container(
                      key: _messagesKey,
                      padding: const EdgeInsets.only(top: 10),
                      child: MessageList(
                        messages: _messages,
                        controller: _scroll,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (suggestionsVisible)
                          AiSuggestionsMenu(
                            suggestions: mockSuggestions,
                            onClose: () => setState(() {
                              _suggestionsOpen = false;
                              _contextOpen = false;
                            }),
                            onPick: (suggestion) => setState(() {
                              _controller.value = TextEditingValue(
                                text: suggestion,
                                selection: TextSelection.collapsed(
                                  offset: suggestion.length,
                                ),
                              );
                              _suggestionsOpen = false;
                              _contextOpen = false;
                            }),
                          ),
                        DeckControls(
                          turn: _turn,
                          modality: _modality,
                          modalityLink: _modalityLink,
                          onModalityTap: _toggleModality,
                          showSuggestions: showSuggestions,
                          aiOpen: _suggestionsOpen,
                          onAiTap: _openSuggestions,
                          contextLink: _contextLink,
                          activeContext: _activeContext,
                          contextMenuOpen: _contextOpen,
                          onContextTap: () =>
                              setState(() => _contextOpen = !_contextOpen),
                        ),
                        _composer(
                          store,
                          showQuick: showQuick,
                          quickOpen: quickVisible,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_setupOpen) ...[
              ScrimLayer(
                color: WisaalColors.scrimModality,
                label: 'Close setup menu',
                onTap: () => setState(() => _setupOpen = false),
              ),
              Positioned(
                left: 0,
                top: 0,
                child: CompositedTransformFollower(
                  link: _menuLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.bottomRight,
                  followerAnchor: Alignment.topRight,
                  offset: const Offset(0, 8),
                  child: SetupMenu(
                    width: _minDouble(280, screenWidth - 48),
                    quickEnabled: store.quickEnabled,
                    suggestionsEnabled: store.suggestionsEnabled,
                    onQuickStatements: () =>
                        _closeSetupMenuThen(_openQuickManager),
                    onContexts: () => _closeSetupMenuThen(_openContextsManager),
                  ),
                ),
              ),
            ],
            if (_modalityOpen) ...[
              ScrimLayer(
                color: WisaalColors.scrimModality,
                label: 'Close modality menu',
                onTap: () => setState(() => _modalityOpen = false),
              ),
              Positioned(
                left: 0,
                top: 0,
                child: CompositedTransformFollower(
                  link: _modalityLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.bottomLeft,
                  followerAnchor: Alignment.bottomLeft,
                  child: ModalityMenu(
                    width: screenWidth - 148,
                    selected: _modality,
                    onSelect: _selectModality,
                  ),
                ),
              ),
            ],
            if (suggestionsVisible && _contextOpen) ...[
              ScrimLayer(
                color: WisaalColors.scrimLight,
                label: 'Close context menu',
                onTap: () => setState(() => _contextOpen = false),
              ),
              Positioned(
                left: 0,
                top: 0,
                child: CompositedTransformFollower(
                  link: _contextLink,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.bottomRight,
                  followerAnchor: Alignment.bottomRight,
                  child: ContextMenu(
                    width: screenWidth - 148,
                    options: _contextOptions,
                    active: _activeContext,
                    onPick: (option) => setState(() {
                      _activeContext = option;
                      _contextOpen = false;
                    }),
                  ),
                ),
              ),
            ],
            if (quickVisible)
              QuickStatementsSheet(
                tree: store.quick,
                path: _quickPath,
                onOpenGroup: (group) =>
                    setState(() => _quickPath = [..._quickPath, group]),
                onBack: () => setState(() {
                  _quickPath = _quickPath.sublist(0, _quickPath.length - 1);
                }),
                onClose: () => setState(() => _quickOpen = false),
                onPickStatement: _pickQuickStatement,
              ),
            if (_endOpen)
              EndConversationSheet(
                onCancel: () => setState(() => _endOpen = false),
                onEnd: _endConversation,
              ),
            if (_qrOpen)
              QrSheet(onClose: () => setState(() => _qrOpen = false)),
            if (floatingPreview)
              Positioned(
                left: _signPosition.dx,
                top: _signPosition.dy,
                child: GestureDetector(
                  onPanUpdate: _dragSignPreview,
                  child: CameraPreview(
                    access: _camera,
                    expanded: false,
                    onRequest: _requestCamera,
                    onRelease: _releaseCamera,
                    onToggleSize: _toggleSignPreview,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _composer(
    AppStore store, {
    required bool showQuick,
    required bool quickOpen,
  }) {
    switch (_modality) {
      case Modality.text:
        return TextComposer(
          controller: _controller,
          showQuickButton: showQuick,
          quickOpen: quickOpen,
          onQuickTap: () {
            if (_quickOpen) {
              setState(() => _quickOpen = false);
            } else {
              _openQuickStatements();
            }
          },
          onSubmit: _send,
          onSend: _send,
          onHold: _openEndConversation,
        );
      case Modality.speech:
        return VoiceComposer(
          access: _microphone,
          paused: _voicePaused,
          controller: _controller,
          onRequest: _requestMicrophone,
          onPauseToggle: () => setState(() => _voicePaused = !_voicePaused),
          onDiscard: _controller.clear,
          onRelease: _releaseMicrophone,
          onSend: _send,
          onHold: _openEndConversation,
        );
      case Modality.sign:
        return SignComposer(
          access: _camera,
          expanded: _signExpanded,
          controller: _controller,
          onRequest: _requestCamera,
          onRelease: _releaseCamera,
          onToggleSize: _toggleSignPreview,
          onSend: _send,
          onHold: _openEndConversation,
        );
    }
  }

  static double _minDouble(double a, double b) => a < b ? a : b;
}
