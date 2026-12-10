import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:reception_workforce_scheduler/core/theme/app_theme.dart';
import 'package:reception_workforce_scheduler/core/widgets/ui_kit.dart';
import 'package:reception_workforce_scheduler/features/help/help_content.dart';

const _purposeLabel = LText('ما فائدة هذه الصفحة؟', 'What is this page for?');
const _stepsLabel = LText('كيف تستخدمها', 'How to use it');
const _tipsLabel = LText('مفيد أن تعرف', 'Good to know');
const _openGuide = LText('افتح مركز الشرح الكامل', 'Open the full guide');
const _noTopic = LText('لا يوجد شرح لهذه الصفحة بعد.',
    'There is no explanation for this page yet.');

/// "?" button for page app bars. Explains the page the user is looking at.
class PageHelpButton extends StatelessWidget {
  const PageHelpButton({super.key});

  @override
  Widget build(BuildContext context) {
    final label =
        const LText('اشرح لي هذه الصفحة', 'Explain this page').of(context);
    return IconButton(
      tooltip: label,
      icon: const Icon(Icons.help_outline),
      onPressed: () => showPageHelp(context),
    );
  }
}

/// Opens the help sheet for the current route.
void showPageHelp(BuildContext context) {
  final path = GoRouterState.of(context).uri.path;
  final topic = helpTopicForPath(path);
  final isEmployee = path.startsWith('/employee');
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      builder: (ctx, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
        children: [
          if (topic == null)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(_noTopic.of(ctx)),
            )
          else
            _TopicBody(topic: topic, showTitle: true),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(_openGuide.of(ctx)),
            onPressed: () {
              Navigator.pop(ctx);
              context.go(isEmployee ? '/employee/help' : '/admin/help');
            },
          ),
        ],
      ),
    ),
  );
}

class _TopicBody extends StatelessWidget {
  final HelpTopic topic;
  final bool showTitle;
  const _TopicBody({required this.topic, this.showTitle = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget heading(LText t) => Padding(
          padding:
              const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
          child: Text(t.of(context),
              style: theme.textTheme.titleSmall
                  ?.copyWith(color: theme.colorScheme.primary)),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle)
          Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(topic.icon,
                    color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(topic.title.of(context),
                    style: theme.textTheme.titleLarge),
              ),
            ],
          ),
        heading(_purposeLabel),
        Text(topic.purpose.of(context), style: theme.textTheme.bodyLarge),
        if (topic.steps.isNotEmpty) ...[
          heading(_stepsLabel),
          for (var i = 0; i < topic.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text('${i + 1}',
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(topic.steps[i].of(context),
                        style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
        ],
        if (topic.tips.isNotEmpty) ...[
          heading(_tipsLabel),
          for (final tip in topic.tips)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InfoBanner(
                tone: Tone.info,
                icon: Icons.lightbulb_outline,
                message: tip.of(context),
              ),
            ),
        ],
      ],
    );
  }
}

/// Full guide: quick start, every page explained, and a glossary.
class HelpPage extends StatelessWidget {
  final HelpAudience audience;
  const HelpPage({super.key, required this.audience});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAdmin = audience == HelpAudience.admin;
    final topics = kHelpTopics.where((t) => t.audience == audience).toList();
    final title = const LText('مركز الشرح', 'Help & guide').of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PageContainer(
        maxWidth: 860,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              (isAdmin
                      ? const LText(
                          'هنا شرح كل جزء في التطبيق. إن كنت جديداً ابدأ بالخطوات الست.',
                          'Every part of the app explained. If you are new, start with the six steps.')
                      : const LText('هنا شرح كل صفحة في التطبيق وكيف تستخدمها.',
                          'Every page of the app explained, and how to use it.'))
                  .of(context),
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (isAdmin) ...[
              SectionCard(
                title: const LText(
                        'الطريقة الأسرع للبدء', 'The quickest way to start')
                    .of(context),
                icon: Icons.flag_outlined,
                child: Column(
                  children: [
                    for (var i = 0; i < kAdminQuickStart.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: theme.colorScheme.primary,
                              child: Text('${i + 1}',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.onPrimary,
                                      fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(kAdminQuickStart[i].of(context),
                                  style: theme.textTheme.bodyLarge),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(const LText('شرح كل صفحة', 'Every page explained').of(context),
                style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final t in topics)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    shape: const Border(),
                    collapsedShape: const Border(),
                    leading: Icon(t.icon, color: theme.colorScheme.primary),
                    title: Text(t.title.of(context),
                        style: theme.textTheme.titleSmall),
                    subtitle: Text(t.purpose.of(context),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                    childrenPadding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopicBody(topic: t),
                      const SizedBox(height: AppSpacing.sm),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: Text(
                              const LText('افتح الصفحة', 'Open the page')
                                  .of(context)),
                          onPressed: () => context.go(t.route),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (isAdmin) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(const LText('مصطلحات', 'Terms').of(context),
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              SectionCard(
                child: Column(
                  children: [
                    for (final g in kGlossary)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 120,
                              child: Text(g.term.of(context),
                                  style: theme.textTheme.titleSmall),
                            ),
                            Expanded(
                              child: Text(g.meaning.of(context),
                                  style: theme.textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
