import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../../../core/theme/blob_painter.dart';
import '../../../core/ai/models/chat_message.dart';
import '../providers/ai_chat_provider.dart';
import '../widgets/diff_approval_modal.dart';
import '../../settings/screens/settings_screen.dart';

class AIHubScreen extends ConsumerStatefulWidget {
  const AIHubScreen({super.key});

  @override
  ConsumerState<AIHubScreen> createState() => _AIHubScreenState();
}

class _AIHubScreenState extends ConsumerState<AIHubScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(aiChatProvider);
    final chatNotifier = ref.read(aiChatProvider.notifier);

    _scrollToBottom();

    return Scaffold(
      backgroundColor: AppColors.deepVoid,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceContainerLowest,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
        title: Row(
          children: [
            const NeoStar8(size: 20, color: AppColors.magentaPink),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NEXUS AI // HUB AGÉNTICO', style: AppTypography.headlineSm.copyWith(fontSize: 16)),
                Text(
                  'MOTOR: ${chatState.activeProvider.toUpperCase()} (${chatState.activeModel})',
                  style: AppTypography.labelCaps.copyWith(fontSize: 9, color: AppColors.electricBlueTint),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Indicador de conexión / Ping
          GestureDetector(
            onTap: () async {
              final ok = await chatNotifier.testConnection();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok ? '¡Conexión exitosa con el motor de IA!' : 'Fallo al conectar con el motor.'),
                    backgroundColor: ok ? AppColors.gradeSafe : AppColors.gradeDanger,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: chatState.isProviderOnline
                    ? AppColors.gradeSafe.withOpacity(0.2)
                    : AppColors.gradeDanger.withOpacity(0.2),
                border: Border.all(
                  color: chatState.isProviderOnline ? AppColors.gradeSafe : AppColors.gradeDanger,
                  width: 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: chatState.isProviderOnline ? AppColors.gradeSafe : AppColors.gradeDanger,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    chatState.isProviderOnline ? 'ONLINE' : 'OFFLINE',
                    style: AppTypography.labelCaps.copyWith(
                      fontSize: 9,
                      color: chatState.isProviderOnline ? AppColors.gradeSafe : AppColors.gradeDanger,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.tune, color: AppColors.onSurface, size: 20),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: RetroGridBackground(
        child: Column(
          children: [
            // Lista de Mensajes
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16.0),
                itemCount: chatState.messages.length,
                itemBuilder: (context, index) {
                  final msg = chatState.messages[index];
                  return _buildMessageBubble(msg);
                },
              ),
            ),

            if (chatState.isLoading)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                color: AppColors.surfaceContainerLowest,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.magentaPink),
                    ),
                    const SizedBox(width: 10),
                    Text('NEXUS AI ESTÁ RAZONANDO Y EVALUANDO TOOLS...', style: AppTypography.labelCaps),
                  ],
                ),
              ),

            // Chips de Sugerencia Rápida
            _buildQuickChips(chatNotifier),

            // Barra Inferior de Entrada
            _buildInputBar(chatNotifier),
          ],
        ),
      ),
      bottomSheet: chatState.pendingDiffActions != null
          ? DiffApprovalModal(
              actions: chatState.pendingDiffActions!,
              onApprove: (approved) {
                chatNotifier.executeApprovedActions(approved);
              },
              onDismiss: () {
                chatNotifier.dismissPendingDiff();
              },
            )
          : null,
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.role == MessageRole.user;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            const NeoStar8(size: 20, color: AppColors.magentaPink),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: NeoCard(
              shadowColor: isUser ? AppColors.electricBlue : AppColors.magentaPink,
              backgroundColor: isUser ? AppColors.surfaceContainerLow : AppColors.surfaceContainerHigh,
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isUser ? 'ESTUDIANTE' : 'NEXUS AGENT',
                        style: AppTypography.labelCaps.copyWith(
                          fontSize: 9,
                          color: isUser ? AppColors.electricBlueTint : AppColors.magentaPink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    msg.content,
                    style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
                  ),
                ],
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildQuickChips(AIChatNotifier notifier) {
    final chips = [
      '📋 Importar mi horario',
      '⚡ Reorganizar tareas por urgencia',
      '🎯 ¿Qué necesito para pasar?',
      '📊 Resumen de mi semana',
    ];

    return Container(
      height: 38,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: chips.length,
        itemBuilder: (context, index) {
          final text = chips[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () {
                _inputController.text = text.substring(2).trim();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  border: Border.all(color: AppColors.borderSubtle, width: 1.0),
                ),
                child: Text(
                  text,
                  style: AppTypography.labelCaps.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputBar(AIChatNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(10.0),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(top: BorderSide(color: Colors.black, width: 2.0)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _inputController,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Escribe una orden o pega tu horario...',
                  hintStyle: AppTypography.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                  filled: true,
                  fillColor: AppColors.surfaceContainerHigh,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.black, width: 1.5),
                  ),
                ),
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty) {
                    notifier.sendMessage(val.trim());
                    _inputController.clear();
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            NeoButton(
              label: 'ENVIAR',
              icon: Icons.send,
              height: 44,
              onPressed: () {
                final text = _inputController.text.trim();
                if (text.isNotEmpty) {
                  notifier.sendMessage(text);
                  _inputController.clear();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
