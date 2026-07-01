import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../models/exam.dart';
import '../../models/question.dart';
import '../../models/test_result.dart';
import '../../theme/app_colors.dart';
import '../../viewmodels/auth_view_model.dart';
import '../../viewmodels/dashboard_view_model.dart';

enum _DashboardSection { dashboard, examLibrary, analytics, payments, profile }

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  _DashboardSection _section = _DashboardSection.dashboard;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => mounted
          ? context.read<AuthViewModel>().ensureCurrentUserDocument()
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 980;
    return Scaffold(
      backgroundColor: AppColors.surface,
      drawer: isDesktop
          ? null
          : _SideNav(selected: _section, onSelected: _selectSection),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: AppColors.secondary,
        foregroundColor: AppColors.onPrimary,
        child: const Icon(Icons.chat_bubble_outline),
      ),
      body: Row(
        children: [
          if (isDesktop)
            SizedBox(
              width: 256,
              child: _SideNav(selected: _section, onSelected: _selectSection),
            ),
          Expanded(child: _DashboardContent(section: _section)),
        ],
      ),
    );
  }

  void _selectSection(_DashboardSection section) {
    setState(() => _section = section);
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.section});

  final _DashboardSection section;

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 980;
    final pagePadding = EdgeInsets.all(isDesktop ? 28 : 16);
    final libraryHeaderPadding = EdgeInsets.fromLTRB(
      isDesktop ? 28 : 16,
      isDesktop ? 44 : 28,
      isDesktop ? 28 : 16,
      isDesktop ? 28 : 20,
    );
    final libraryGridPadding = EdgeInsets.fromLTRB(
      isDesktop ? 28 : 16,
      isDesktop ? 28 : 16,
      isDesktop ? 28 : 16,
      isDesktop ? 44 : 28,
    );
    final isAnalytics = section == _DashboardSection.analytics;
    final isProfile = section == _DashboardSection.profile;
    final isPayment = section == _DashboardSection.payments;
    final isDashboard = section == _DashboardSection.dashboard;
    return CustomScrollView(
      key: PageStorageKey(section),
      slivers: [
        SliverAppBar(
          pinned: true,
          elevation: 1,
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.primary,
          leading: isDesktop
              ? null
              : Builder(
                  builder: (context) => IconButton(
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(Icons.menu),
                  ),
                ),
          title: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SearchBar(
              hintText: isAnalytics
                  ? 'Search analytics...'
                  : 'Search exams, subjects, or topics...',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: const WidgetStatePropertyAll(
                AppColors.surfaceContainer,
              ),
            ),
          ),
          actions: isDesktop
              ? [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.help_outline),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilledButton(
                      onPressed: () {},
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.secondaryContainer,
                        foregroundColor: AppColors.onSecondaryContainer,
                      ),
                      child: const Text('Upgrade Plan'),
                    ),
                  ),
                ]
              : [
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none),
                  ),
                ],
        ),
        if (isAnalytics) ...[
          SliverPadding(
            padding: pagePadding,
            sliver: SliverToBoxAdapter(child: _AnalyticsContent()),
          ),
        ] else if (isProfile) ...[
          SliverPadding(
            padding: pagePadding,
            sliver: SliverToBoxAdapter(child: _ProfileContent()),
          ),
        ] else if (isPayment) ...[
          SliverPadding(
            padding: pagePadding,
            sliver: SliverToBoxAdapter(child: _PaymentContent(exam: null)),
          ),
        ] else if (isDashboard) ...[
          SliverPadding(
            padding: pagePadding,
            sliver: SliverToBoxAdapter(child: _HomeDashboardContent()),
          ),
        ] else ...[
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surfaceContainerLowest,
              padding: libraryHeaderPadding,
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Exam Library',
                        style: Theme.of(context).textTheme.displayLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Access curated mock tests designed by experts to simulate the actual exam environment and boost your confidence.',
                        style: TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 18,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: libraryGridPadding,
            sliver: const SliverToBoxAdapter(child: _ExamGrid()),
          ),
        ],
      ],
    );
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({required this.selected, required this.onSelected});

  final _DashboardSection selected;
  final ValueChanged<_DashboardSection> onSelected;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    final uid = user?.uid;
    return Container(
      color: AppColors.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 20),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EduPrep Pro',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'ACADEMIC EXCELLENCE',
                    style: TextStyle(
                      color: AppColors.onPrimaryContainer,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _NavItem(
              icon: Icons.dashboard_outlined,
              label: 'Dashboard',
              selected: selected == _DashboardSection.dashboard,
              onTap: () => _select(context, _DashboardSection.dashboard),
            ),
            _NavItem(
              icon: Icons.menu_book_outlined,
              label: 'Exam Library',
              selected: selected == _DashboardSection.examLibrary,
              onTap: () => _select(context, _DashboardSection.examLibrary),
            ),
            _NavItem(
              icon: Icons.leaderboard_outlined,
              label: 'Analytics',
              selected: selected == _DashboardSection.analytics,
              onTap: () => _select(context, _DashboardSection.analytics),
            ),
            const Spacer(),
            if (uid == null)
              const Text(
                'Student',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              )
            else
              StreamBuilder<AppUser?>(
                stream: context.read<DashboardViewModel>().userProfile(uid),
                builder: (context, snapshot) {
                  final profile = snapshot.data;
                  return Text(
                    profile?.name.isNotEmpty == true
                        ? profile!.name
                        : user?.email ?? 'Student',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: context.read<AuthViewModel>().signOut,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }

  void _select(BuildContext context, _DashboardSection section) {
    onSelected(section);
    final scaffold = Scaffold.maybeOf(context);
    if (scaffold?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
    }
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? AppColors.surfaceContainerHigh : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          onTap: onTap,
          leading: Icon(
            icon,
            color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
          title: Text(
            label,
            style: TextStyle(
              color: selected ? AppColors.primary : AppColors.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          trailing: selected
              ? Container(width: 4, height: 32, color: AppColors.secondary)
              : null,
        ),
      ),
    );
  }
}

class _HomeDashboardContent extends StatelessWidget {
  const _HomeDashboardContent();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    final uid = user?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<AppUser?>(
      stream: context.read<DashboardViewModel>().userProfile(uid),
      builder: (context, profileSnapshot) {
        if (profileSnapshot.hasError) {
          return _FirebaseErrorState(
            title: 'User profile did not load',
            error: profileSnapshot.error,
          );
        }
        final profile = profileSnapshot.data;
        final name = profile?.name.isNotEmpty == true
            ? profile!.name
            : user?.displayName?.isNotEmpty == true
            ? user!.displayName!
            : 'Student';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FirebaseDebugPanel(uid: uid),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: .14),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  final heroText = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _StatusPill('Daily Practice Ready'),
                      const SizedBox(height: 16),
                      Text(
                        'Welcome back, $name',
                        style: const TextStyle(
                          color: AppColors.onPrimary,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Track your preparation, continue mock tests, and review your latest analytics from one place.',
                        style: TextStyle(
                          color: AppColors.primaryFixedDim,
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ],
                  );
                  if (!wide) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [heroText],
                    );
                  }
                  return Row(children: [Expanded(child: heroText)]);
                },
              ),
            ),
            const SizedBox(height: 24),
            StreamBuilder<List<Exam>>(
              stream: context.read<DashboardViewModel>().exams(),
              builder: (context, examsSnapshot) {
                if (examsSnapshot.hasError) {
                  return _FirebaseErrorState(
                    title: 'Published exams did not load',
                    error: examsSnapshot.error,
                  );
                }
                final exams = examsSnapshot.data ?? const <Exam>[];
                return StreamBuilder<List<TestResult>>(
                  stream: context.read<DashboardViewModel>().testResults(uid),
                  builder: (context, resultsSnapshot) {
                    if (resultsSnapshot.hasError) {
                      return _FirebaseErrorState(
                        title: 'Results did not load',
                        error: resultsSnapshot.error,
                      );
                    }
                    final results =
                        resultsSnapshot.data ?? const <TestResult>[];
                    final latest = results.isEmpty ? null : results.first;
                    return Wrap(
                      spacing: 18,
                      runSpacing: 18,
                      children: [
                        _DashboardStatCard(
                          icon: Icons.menu_book_outlined,
                          label: 'Published Exams',
                          value: '${exams.length}',
                          detail: exams.isEmpty
                              ? 'Waiting for admin upload'
                              : '${exams.first.title} available',
                        ),
                        _DashboardStatCard(
                          icon: Icons.leaderboard_outlined,
                          label: 'Latest Score',
                          value: latest == null ? '--' : '${latest.score}%',
                          detail: latest?.examTitle ?? 'Complete a mock test',
                        ),
                        _DashboardStatCard(
                          icon: Icons.payments_outlined,
                          label: 'Payment',
                          value: profile?.paymentStatus ?? 'none',
                          detail: 'Plan: ${profile?.plan ?? 'Free'}',
                        ),
                      ],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                final activeExam = _DashboardPanel(
                  title: 'Active Exams',
                  child: StreamBuilder<List<Exam>>(
                    stream: context.read<DashboardViewModel>().exams(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return _FirebaseErrorState(
                          title: 'Active exams did not load',
                          error: snapshot.error,
                        );
                      }
                      final exams = snapshot.data ?? const <Exam>[];
                      if (exams.isEmpty) {
                        return const Text(
                          'No published exams yet. They will appear here after admin publishes them.',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        );
                      }
                      return Column(
                        children: [
                          for (final exam in exams.take(3))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: exam.iconBackground,
                                foregroundColor: exam.iconColor,
                                child: Icon(exam.icon),
                              ),
                              title: Text(exam.title),
                              subtitle: Text(
                                '${exam.category} • ${exam.totalMcqs} MCQs',
                              ),
                              trailing: TextButton(
                                onPressed: () =>
                                    _handleStartExam(context, exam),
                                child: const Text('Start Test'),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                );
                final recentActivity = _DashboardPanel(
                  title: 'Recent Activity',
                  child: StreamBuilder<List<TestResult>>(
                    stream: context.read<DashboardViewModel>().testResults(uid),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return _FirebaseErrorState(
                          title: 'Recent activity did not load',
                          error: snapshot.error,
                        );
                      }
                      final results = snapshot.data ?? const <TestResult>[];
                      if (results.isEmpty) {
                        return const Text(
                          'Your completed mock tests will appear here.',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        );
                      }
                      return Column(
                        children: [
                          for (final result in results.take(4))
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(
                                Icons.quiz_outlined,
                                color: AppColors.primary,
                              ),
                              title: Text(result.examTitle),
                              subtitle: Text(
                                '${result.correct}/${result.total} correct',
                              ),
                              trailing: _StatusPill('${result.score}%'),
                            ),
                        ],
                      );
                    },
                  ),
                );
                if (!wide) {
                  return Column(
                    children: [
                      activeExam,
                      const SizedBox(height: 18),
                      recentActivity,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: activeExam),
                    const SizedBox(width: 18),
                    Expanded(child: recentActivity),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _DashboardStatCard extends StatelessWidget {
  const _DashboardStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: _AnalyticsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.secondary),
            const SizedBox(height: 14),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: AppColors.outline,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPanel extends StatelessWidget {
  const _DashboardPanel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _AnalyticsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_CardTitle(title), const SizedBox(height: 12), child],
      ),
    );
  }
}

class _AnalyticsContent extends StatelessWidget {
  const _AnalyticsContent();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<List<TestResult>>(
      stream: context.read<DashboardViewModel>().testResults(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _FirebaseErrorState(
            title: 'Analytics did not load',
            error: snapshot.error,
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            ),
          );
        }
        final results = snapshot.data ?? const <TestResult>[];
        if (results.isEmpty) {
          return const _EmptyState(
            icon: Icons.leaderboard_outlined,
            title: 'No Data found yet',
            message: 'Complete a mock test and analytics will appear here.',
          );
        }
        final latest = results.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const _StatusPill('Completed'),
                Text(
                  'Result ID: ${latest.id}',
                  style: const TextStyle(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              latest.examTitle,
              style: Theme.of(context).textTheme.displayLarge,
            ),
            const SizedBox(height: 4),
            Text(
              latest.createdAt == null
                  ? 'Review your latest test performance.'
                  : 'Review your performance from ${latest.createdAt!.day}/${latest.createdAt!.month}/${latest.createdAt!.year}.',
              style: const TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 920;
                return isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 360,
                            child: _MasteryCard(result: latest),
                          ),
                          const SizedBox(width: 24),
                          Expanded(child: _AnalyticsTopGrid(result: latest)),
                        ],
                      )
                    : Column(
                        children: [
                          _MasteryCard(result: latest),
                          const SizedBox(height: 20),
                          _AnalyticsTopGrid(result: latest),
                        ],
                      );
              },
            ),
            const SizedBox(height: 24),
            _SubjectBreakdownCard(result: latest),
            const SizedBox(height: 24),
            _RecentAnswersCard(results: results),
          ],
        );
      },
    );
  }
}

class _AnalyticsTopGrid extends StatelessWidget {
  const _AnalyticsTopGrid({required this.result});

  final TestResult result;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 620;
        return Column(
          children: [
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _ResponseBreakdownCard(result: result)),
                  const SizedBox(width: 20),
                  const Expanded(child: _AiFocusCard()),
                ],
              )
            else
              Column(
                children: [
                  _ResponseBreakdownCard(result: result),
                  const SizedBox(height: 20),
                  const _AiFocusCard(),
                ],
              ),
            const SizedBox(height: 20),
            const _TimeAnalysisCard(),
          ],
        );
      },
    );
  }
}

class _MasteryCard extends StatelessWidget {
  const _MasteryCard({required this.result});

  final TestResult result;

  @override
  Widget build(BuildContext context) {
    final score = result.score.clamp(0, 100);
    final grade = score >= 85
        ? 'A+'
        : score >= 70
        ? 'B'
        : 'C';
    return _AnalyticsCard(
      child: Column(
        children: [
          const Text(
            'Overall Mastery',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox.square(
            dimension: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 18,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.surfaceContainer,
                  valueColor: const AlwaysStoppedAnimation(AppColors.secondary),
                ),
                Container(
                  width: 138,
                  height: 138,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    shape: BoxShape.circle,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$score%',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'EXPERT',
                        style: TextStyle(
                          color: AppColors.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SmallStat(label: 'Correct', value: '${result.correct}'),
              _SmallStat(label: 'Grade', value: grade, accent: true),
              _SmallStat(
                label: 'Duration',
                value: '${result.durationMinutes}m',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResponseBreakdownCard extends StatelessWidget {
  const _ResponseBreakdownCard({required this.result});

  final TestResult result;

  @override
  Widget build(BuildContext context) {
    final total = result.total == 0 ? 1 : result.total;
    return _AnalyticsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardTitle('Response Breakdown'),
          const SizedBox(height: 18),
          _ProgressMetric(
            label: 'Correct Answers',
            value: '${result.correct}',
            percent: result.correct / total,
            color: AppColors.secondary,
          ),
          const SizedBox(height: 16),
          _ProgressMetric(
            label: 'Incorrect Answers',
            value: '${result.incorrect}',
            percent: result.incorrect / total,
            color: AppColors.error,
          ),
          const SizedBox(height: 16),
          _ProgressMetric(
            label: 'Skipped',
            value: '${result.skipped}',
            percent: result.skipped / total,
            color: AppColors.outline,
          ),
        ],
      ),
    );
  }
}

class _AiFocusCard extends StatelessWidget {
  const _AiFocusCard();

  @override
  Widget build(BuildContext context) {
    return _AnalyticsCard(
      color: AppColors.primaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.secondaryFixedDim),
              SizedBox(width: 8),
              Text(
                'AI Focus Areas',
                style: TextStyle(
                  color: AppColors.onPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const _InsightLine(
            text: 'Review Entropy Calculations. Your accuracy dipped to 65%.',
          ),
          const SizedBox(height: 14),
          const _InsightLine(
            text: 'Improve time management on multi-stage logic problems.',
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondaryFixedDim,
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Generate Study Plan'),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeAnalysisCard extends StatelessWidget {
  const _TimeAnalysisCard();

  static const _heights = [.40, .60, .30, .80, .50, .90, .40, .70, .35, .65];
  static const _inner = [.80, .95, .40, 1.0, .60, 1.0, .20, .85, .45, .90];

  @override
  Widget build(BuildContext context) {
    return _AnalyticsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(child: _CardTitle('Time Analysis')),
              _LegendDot(color: AppColors.secondary, label: 'Time Spent'),
              SizedBox(width: 14),
              _LegendDot(color: AppColors.outline, label: 'Class Avg.'),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < _heights.length; i++) ...[
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: _heights[i],
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: .16),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          heightFactor: _inner[i],
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (i != _heights.length - 1) const SizedBox(width: 5),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Question 1', style: TextStyle(color: AppColors.outline)),
              Text('Question 25', style: TextStyle(color: AppColors.outline)),
              Text('Question 50', style: TextStyle(color: AppColors.outline)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubjectBreakdownCard extends StatelessWidget {
  const _SubjectBreakdownCard({required this.result});

  final TestResult result;

  @override
  Widget build(BuildContext context) {
    final subjects = result.subjects.isEmpty
        ? const [SubjectBreakdown(subject: 'Overall', mcqs: 0)]
        : result.subjects;
    return _AnalyticsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardTitle('Subject Breakdown'),
          const SizedBox(height: 22),
          Wrap(
            spacing: 28,
            runSpacing: 24,
            children: [
              for (final subject in subjects)
                _SubjectMetric(
                  title: subject.subject,
                  percent: result.total == 0
                      ? 0
                      : ((subject.mcqs / result.total) * 100).round().clamp(
                          0,
                          100,
                        ),
                  correct: subject.mcqs,
                  wrong: 0,
                  weak: subject.mcqs < (result.total / 4),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentAnswersCard extends StatelessWidget {
  const _RecentAnswersCard({required this.results});

  final List<TestResult> results;

  @override
  Widget build(BuildContext context) {
    return _AnalyticsCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
            child: Row(
              children: [
                const Expanded(child: _CardTitle('Recent Answers')),
                TextButton.icon(
                  onPressed: () {},
                  label: const Text('View Full History'),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.outlineVariant),
          for (final result in results.take(3))
            _AnswerRow(
              id: result.id,
              title: result.examTitle,
              difficulty: '${result.score}%',
              time: '${result.durationMinutes}m',
              correct: result.score >= 50,
            ),
        ],
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.child,
    this.color = AppColors.surfaceContainerLowest,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: color == AppColors.surfaceContainerLowest
            ? Border.all(color: AppColors.surfaceContainer)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryContainer.withValues(alpha: .05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: AppColors.onSecondaryContainer,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.primary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: accent ? AppColors.secondary : AppColors.primary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({
    required this.label,
    required this.value,
    required this.percent,
    required this.color,
  });

  final String label;
  final String value;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(label)),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percent,
          minHeight: 8,
          borderRadius: BorderRadius.circular(99),
          backgroundColor: AppColors.surfaceContainer,
          valueColor: AlwaysStoppedAnimation(color),
        ),
      ],
    );
  }
}

class _InsightLine extends StatelessWidget {
  const _InsightLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.arrow_forward, color: AppColors.secondaryFixedDim),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.onPrimaryContainer,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _SubjectMetric extends StatelessWidget {
  const _SubjectMetric({
    required this.title,
    required this.percent,
    required this.correct,
    required this.wrong,
    this.weak = false,
  });

  final String title;
  final int percent;
  final int correct;
  final int wrong;
  final bool weak;

  @override
  Widget build(BuildContext context) {
    final color = weak ? AppColors.error : AppColors.secondary;
    return SizedBox(
      width: 300,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(color: color, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percent / 100,
            minHeight: 10,
            borderRadius: BorderRadius.circular(99),
            backgroundColor: AppColors.surfaceContainer,
            valueColor: AlwaysStoppedAnimation(color),
          ),
          const SizedBox(height: 8),
          Text(
            '$correct Correct    $wrong Wrong',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.time,
    required this.correct,
  });

  final String id;
  final String title;
  final String difficulty;
  final String time;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          SizedBox(width: 58, child: Text(id)),
          Expanded(
            flex: 3,
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _ChipLabel(difficulty),
          const SizedBox(width: 20),
          SizedBox(width: 48, child: Text(time)),
          Icon(
            correct ? Icons.check_circle : Icons.cancel,
            color: correct ? AppColors.secondary : AppColors.error,
          ),
        ],
      ),
    );
  }
}

class _PaymentContent extends StatefulWidget {
  const _PaymentContent({required this.exam});

  final Exam? exam;

  @override
  State<_PaymentContent> createState() => _PaymentContentState();
}

class _PaymentContentState extends State<_PaymentContent> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _transactionController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _transactionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final dashboard = context.watch<DashboardViewModel>();
    final uid = auth.currentUser?.uid;
    final user = auth.currentUser;
    final exam = widget.exam;

    if (exam == null) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: _EmptyState(
            icon: Icons.payments_outlined,
            title: 'Select an exam first',
            message:
                'Go to Exam Library and click Start Test on the exam you want to pay for.',
          ),
        ),
      );
    }

    if (uid == null) {
      return const _EmptyState(
        icon: Icons.lock_outline,
        title: 'Login required',
        message: 'Please sign in before submitting payment.',
      );
    }

    return StreamBuilder<AppUser?>(
      stream: context.read<DashboardViewModel>().userProfile(uid),
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final name = profile?.name.isNotEmpty == true
            ? profile!.name
            : user?.displayName?.isNotEmpty == true
            ? user!.displayName!
            : 'Student';
        final email = profile?.email.isNotEmpty == true
            ? profile!.email
            : user?.email ?? '';
        final phone = profile?.phone?.trim();
        if (_phoneController.text.trim().isEmpty &&
            phone != null &&
            phone.isNotEmpty) {
          _phoneController.text = phone;
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                const _SecureBadge(),
                const SizedBox(height: 18),
                _AnalyticsCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Complete Your Subscription',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.onPrimary,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${exam.title} • 100 PKR',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.primaryFixedDim,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _PaymentUserSummary(name: name, email: email),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(8),
                                  border: const Border(
                                    left: BorderSide(
                                      color: AppColors.secondary,
                                      width: 4,
                                    ),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'DEPOSIT TO:',
                                      style: TextStyle(
                                        color: AppColors.secondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Nayapay Account Number: 0312-9189268',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Transfer 100 PKR, then enter your mobile number and transaction ID for admin approval.',
                                      style: TextStyle(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'User phone number',
                                  hintText: 'e.g. 0300 1234567',
                                  prefixIcon: Icon(Icons.phone_outlined),
                                ),
                                validator: (value) =>
                                    (value?.trim().isEmpty ?? true)
                                    ? 'Phone number is required.'
                                    : null,
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _transactionController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: 'Transaction ID',
                                  hintText: 'Enter Nayapay transaction ID',
                                  prefixIcon: Icon(Icons.receipt_long_outlined),
                                ),
                                validator: (value) =>
                                    (value?.trim().isEmpty ?? true)
                                    ? 'Transaction ID is required.'
                                    : null,
                              ),
                              const SizedBox(height: 22),
                              FilledButton.icon(
                                onPressed: dashboard.isSubmittingPayment
                                    ? null
                                    : () => _submitPayment(
                                        context: context,
                                        uid: uid,
                                        exam: exam,
                                        userName: name,
                                        email: email,
                                      ),
                                icon: dashboard.isSubmittingPayment
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.check_circle_outline),
                                label: const Text('Submit Payment'),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Our team will verify your payment within 2-4 business hours.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submitPayment({
    required BuildContext context,
    required String uid,
    required Exam exam,
    required String userName,
    required String email,
  }) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      await context.read<DashboardViewModel>().submitPayment(
        uid: uid,
        userName: userName,
        email: email,
        exam: exam,
        phone: _phoneController.text,
        transactionId: _transactionController.text,
      );
    } on FirebaseException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment submit failed: ${error.message ?? error.code}.',
          ),
        ),
      );
      return;
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment submit failed. Please try again.'),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Payment submitted. We will verify it soon.'),
      ),
    );
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }
}

class _PaymentUserSummary extends StatelessWidget {
  const _PaymentUserSummary({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  email,
                  style: const TextStyle(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<AppUser?>(
      stream: context.read<DashboardViewModel>().userProfile(user.uid),
      builder: (context, snapshot) {
        final profile = snapshot.data;
        final name = profile?.name.isNotEmpty == true
            ? profile!.name
            : user.displayName?.isNotEmpty == true
            ? user.displayName!
            : 'Student';
        final email = profile?.email.isNotEmpty == true
            ? profile!.email
            : user.email ?? '';
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: _AnalyticsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'User Profile',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    child: Icon(Icons.person_outline),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(email),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: context.read<AuthViewModel>().signOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SecureBadge extends StatelessWidget {
  const _SecureBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock, color: AppColors.secondary, size: 18),
          SizedBox(width: 8),
          Text(
            'SECURE 256-BIT ENCRYPTED PAYMENT',
            style: TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return _AnalyticsCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: AppColors.outline),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _FirebaseErrorState extends StatelessWidget {
  const _FirebaseErrorState({required this.title, required this.error});

  final String title;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    return _AnalyticsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline, color: AppColors.error),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$error',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _FirebaseDebugPanel extends StatelessWidget {
  const _FirebaseDebugPanel({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final app = Firebase.app();
    final projectId = app.options.projectId;
    return _AnalyticsCard(
      padding: const EdgeInsets.all(14),
      color: AppColors.surfaceContainerLow,
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        children: [
          _DebugValue(label: 'Project', value: projectId),
          _DebugValue(label: 'UID', value: uid),
          _DebugValue(label: 'User Doc', value: 'users/$uid'),
        ],
      ),
    );
  }
}

class _DebugValue extends StatelessWidget {
  const _DebugValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            TextSpan(text: value),
          ],
        ),
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.onSurfaceVariant),
      ),
    );
  }
}

class _FiltersPanel extends StatelessWidget {
  const _FiltersPanel({
    required this.subjects,
    required this.difficulties,
    required this.selectedSubject,
    required this.selectedDifficulty,
    required this.onSubjectSelected,
    required this.onDifficultySelected,
  });

  final List<String> subjects;
  final List<String> difficulties;
  final String? selectedSubject;
  final String? selectedDifficulty;
  final ValueChanged<String?> onSubjectSelected;
  final ValueChanged<String?> onDifficultySelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FilterGroup(
          title: 'Subject',
          children: [
            _FilterCheck(
              label: 'All Exams',
              checked: selectedSubject == null,
              onChanged: () => onSubjectSelected(null),
            ),
            ...subjects.map(
              (subject) => _FilterCheck(
                label: subject,
                checked: subject == selectedSubject,
                onChanged: () => onSubjectSelected(subject),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        _FilterGroup(
          title: 'Difficulty',
          children: [
            _FilterRadio(
              label: 'All',
              selected: selectedDifficulty == null,
              onChanged: () => onDifficultySelected(null),
            ),
            ...difficulties.map(
              (difficulty) => _FilterRadio(
                label: difficulty,
                selected: difficulty == selectedDifficulty,
                onChanged: () => onDifficultySelected(difficulty),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

List<String> _examTitleFilters(List<Exam> exams) {
  final titles =
      exams
          .map((exam) => exam.title.trim())
          .where((title) => title.isNotEmpty)
          .toSet()
          .toList()
        ..sort();
  return titles;
}

List<String> _difficultyFilters(List<Exam> exams) {
  final difficulties = exams
      .map((exam) => exam.difficulty.trim())
      .where((difficulty) => difficulty.isNotEmpty)
      .toSet()
      .toList();
  const order = ['Easy', 'Medium', 'Difficult'];
  difficulties.sort((a, b) {
    final aIndex = order.indexOf(a);
    final bIndex = order.indexOf(b);
    if (aIndex == -1 && bIndex == -1) return a.compareTo(b);
    if (aIndex == -1) return 1;
    if (bIndex == -1) return -1;
    return aIndex.compareTo(bIndex);
  });
  return difficulties.isEmpty ? order : difficulties;
}

class _ExamGrid extends StatelessWidget {
  const _ExamGrid();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<DashboardViewModel>();
    return StreamBuilder<List<Exam>>(
      stream: viewModel.exams(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _EmptyState(
            icon: Icons.error_outline,
            title: 'Exam data could not load',
            message:
                'Firestore returned: ${snapshot.error}. Check rules and the exams collection.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            ),
          );
        }
        final exams = snapshot.data ?? const <Exam>[];
        if (exams.isEmpty) {
          return const _EmptyState(
            icon: Icons.menu_book_outlined,
            title: 'No published exams yet',
            message:
                'When an admin publishes an exam, it will appear here automatically.',
          );
        }
        return _ExamGridBody(exams: exams);
      },
    );
  }
}

class _ExamGridBody extends StatefulWidget {
  const _ExamGridBody({required this.exams});

  final List<Exam> exams;

  @override
  State<_ExamGridBody> createState() => _ExamGridBodyState();
}

class _ExamGridBodyState extends State<_ExamGridBody> {
  String? _selectedSubject;
  String? _selectedDifficulty;

  @override
  Widget build(BuildContext context) {
    final subjects = _examTitleFilters(widget.exams);
    final difficulties = _difficultyFilters(widget.exams);
    if (_selectedSubject != null && !subjects.contains(_selectedSubject)) {
      _selectedSubject = null;
    }
    if (_selectedDifficulty != null &&
        !difficulties.contains(_selectedDifficulty)) {
      _selectedDifficulty = null;
    }
    final filteredExams = widget.exams.where((exam) {
      final subjectMatches =
          _selectedSubject == null || exam.title.trim() == _selectedSubject;
      final difficultyMatches =
          _selectedDifficulty == null ||
          exam.difficulty.trim() == _selectedDifficulty;
      return subjectMatches && difficultyMatches;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final showFilters = constraints.maxWidth >= 920;
        final crossAxisCount = constraints.maxWidth >= 980
            ? 3
            : constraints.maxWidth >= 620
            ? 2
            : 1;
        final grid = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${filteredExams.length}',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const TextSpan(text: ' Mock Tests Found'),
                      ],
                    ),
                    style: const TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                ),
                if (constraints.maxWidth >= 420)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Sort by:',
                        style: TextStyle(
                          color: AppColors.outline,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: 'Most Recent',
                        underline: const SizedBox.shrink(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Most Recent',
                            child: Text('Most Recent'),
                          ),
                          DropdownMenuItem(
                            value: 'Popularity',
                            child: Text('Popularity'),
                          ),
                          DropdownMenuItem(
                            value: 'Duration',
                            child: Text('Duration'),
                          ),
                        ],
                        onChanged: (_) {},
                      ),
                    ],
                  ),
              ],
            ),
            if (constraints.maxWidth < 420) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: DropdownButton<String>(
                  value: 'Most Recent',
                  underline: const SizedBox.shrink(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Most Recent',
                      child: Text('Most Recent'),
                    ),
                    DropdownMenuItem(
                      value: 'Popularity',
                      child: Text('Popularity'),
                    ),
                    DropdownMenuItem(
                      value: 'Duration',
                      child: Text('Duration'),
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (!showFilters) ...[
              _LibraryFilterChips(
                subjects: subjects,
                difficulties: difficulties,
                selectedSubject: _selectedSubject,
                selectedDifficulty: _selectedDifficulty,
                onSubjectSelected: (value) {
                  setState(() => _selectedSubject = value);
                },
                onDifficultySelected: (value) {
                  setState(() => _selectedDifficulty = value);
                },
              ),
              const SizedBox(height: 16),
            ],
            if (filteredExams.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: _EmptyState(
                  icon: Icons.filter_alt_off_outlined,
                  title: 'No exams found',
                  message: 'Try another subject or difficulty filter.',
                ),
              )
            else
              GridView.builder(
                itemCount: filteredExams.length + 1,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  mainAxisExtent: constraints.maxWidth < 420
                      ? 330
                      : showFilters
                      ? 318
                      : 330,
                ),
                itemBuilder: (context, index) {
                  if (index == filteredExams.length) {
                    return const _RequestSubjectCard();
                  }
                  return _ExamCard(exam: filteredExams[index]);
                },
              ),
            const SizedBox(height: 32),
            const _Pagination(),
          ],
        );
        if (!showFilters) return grid;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 264,
              child: _FiltersPanel(
                subjects: subjects,
                difficulties: difficulties,
                selectedSubject: _selectedSubject,
                selectedDifficulty: _selectedDifficulty,
                onSubjectSelected: (value) {
                  setState(() => _selectedSubject = value);
                },
                onDifficultySelected: (value) {
                  setState(() => _selectedDifficulty = value);
                },
              ),
            ),
            const SizedBox(width: 28),
            Expanded(child: grid),
          ],
        );
      },
    );
  }
}

class _LibraryFilterChips extends StatelessWidget {
  const _LibraryFilterChips({
    required this.subjects,
    required this.difficulties,
    required this.selectedSubject,
    required this.selectedDifficulty,
    required this.onSubjectSelected,
    required this.onDifficultySelected,
  });

  final List<String> subjects;
  final List<String> difficulties;
  final String? selectedSubject;
  final String? selectedDifficulty;
  final ValueChanged<String?> onSubjectSelected;
  final ValueChanged<String?> onDifficultySelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChip(
          label: const Text('All Exams'),
          selected: selectedSubject == null,
          onSelected: (_) => onSubjectSelected(null),
        ),
        for (final subject in subjects.take(6))
          FilterChip(
            label: Text(subject),
            selected: selectedSubject == subject,
            onSelected: (_) => onSubjectSelected(subject),
          ),
        FilterChip(
          label: const Text('All Difficulty'),
          selected: selectedDifficulty == null,
          onSelected: (_) => onDifficultySelected(null),
        ),
        for (final difficulty in difficulties)
          FilterChip(
            label: Text(difficulty),
            selected: selectedDifficulty == difficulty,
            onSelected: (_) => onDifficultySelected(difficulty),
          ),
      ],
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.exam});

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final footer = exam.passRate > 0
        ? '${exam.passRate}% PASS RATE'
        : (exam.footer ?? '${exam.totalMcqs} MCQs');

    return Material(
      color: AppColors.surfaceContainerLowest,
      elevation: 1,
      shadowColor: AppColors.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.surfaceContainerHigh),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _handleStartExam(context, exam),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: exam.iconBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(exam.icon, color: exam.iconColor, size: 30),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 20,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _CategoryPill(exam.category),
                      ],
                    ),
                  ),
                  if (exam.featured) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'FEATURED',
                        style: TextStyle(
                          color: AppColors.onPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _Metric(label: 'Difficulty', value: exam.difficulty),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Metric(
                      label: 'Questions',
                      value: '${exam.questions}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Metric(label: 'Duration', value: exam.duration),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(child: _ExamFooterLabel(footer)),
                  TextButton.icon(
                    onPressed: () => _handleStartExam(context, exam),
                    label: const Text('Start Test'),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.secondary,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: AppColors.onPrimaryFixedVariant,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ExamFooterLabel extends StatelessWidget {
  const _ExamFooterLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final isPassRate = label.toUpperCase().contains('PASS RATE');
    if (isPassRate) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.secondaryContainer.withValues(alpha: 0.38),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.secondary,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: AppColors.outline, fontSize: 12),
    );
  }
}

Future<void> _handleStartExam(BuildContext context, Exam exam) async {
  final viewModel = context.read<DashboardViewModel>();
  final uid = context.read<AuthViewModel>().currentUser?.uid;
  if (uid == null) return;

  final hasQuestions = await viewModel.canStartExam(exam);
  if (!context.mounted) return;

  if (!hasQuestions) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test is not ready yet'),
        content: Text(
          '${exam.title} is published, but questions have not been uploaded by the admin yet. Please check again later.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Okay'),
          ),
        ],
      ),
    );
    return;
  }

  final completedAttempts = await viewModel.completedAttemptsForExam(
    uid: uid,
    examId: exam.id,
  );
  if (!context.mounted) return;

  final requiresPayment = completedAttempts >= 5;
  String? paymentId;
  if (requiresPayment) {
    paymentId = await viewModel.approvedPaymentIdForExam(
      uid: uid,
      examId: exam.id,
    );
    if (!context.mounted) return;
    if (paymentId == null) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => _PaymentPage(exam: exam)));
      return;
    }
  }

  final shouldStart = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Start ${exam.title}?'),
      content: Text(
        requiresPayment
            ? 'Your payment is approved for this exam. Once the mock test starts, this paid attempt will be used. Do you want to begin now?'
            : 'This is free attempt ${completedAttempts + 1} of 5 for this exam. Once the mock test starts, your progress will be tracked. Do you want to begin now?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('No'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Yes, start'),
        ),
      ],
    ),
  );

  if (shouldStart == true && context.mounted) {
    if (requiresPayment && paymentId != null) {
      await viewModel.markPaymentUsed(uid: uid, paymentId: paymentId);
      if (!context.mounted) return;
    }
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => _MockTestScreen(exam: exam)));
  }
}

class _PaymentPage extends StatelessWidget {
  const _PaymentPage({required this.exam});

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: Text('Payment for ${exam.title}'),
        backgroundColor: AppColors.surface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: _PaymentContent(exam: exam),
      ),
    );
  }
}

class _MockTestScreen extends StatefulWidget {
  const _MockTestScreen({required this.exam});

  final Exam exam;

  @override
  State<_MockTestScreen> createState() => _MockTestScreenState();
}

class _MockTestScreenState extends State<_MockTestScreen> {
  late final Future<List<Question>> _questionsFuture;
  final Map<int, int> _selectedAnswers = {};
  final DateTime _startedAt = DateTime.now();
  int _currentIndex = 0;

  Exam get exam => widget.exam;

  @override
  void initState() {
    super.initState();
    _questionsFuture = context
        .read<DashboardViewModel>()
        .preparedQuestionsForExam(exam);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmLeaveExam(context);
        if (leave == true && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: FutureBuilder<List<Question>>(
          future: _questionsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final questions = snapshot.data ?? const <Question>[];
            if (questions.isEmpty) {
              return const Center(
                child: _EmptyState(
                  icon: Icons.quiz_outlined,
                  title: 'No questions found',
                  message:
                      'No matching questions were found for this exam or subject.',
                ),
              );
            }
            final question = questions[_currentIndex];
            return Column(
              children: [
                _ExamHeader(
                  exam: exam,
                  question: question,
                  currentIndex: _currentIndex,
                  total: questions.length,
                  onFinish: () => _finishExam(context, questions),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final showNavigator = constraints.maxWidth >= 980;
                      return Row(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(32),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 820,
                                  ),
                                  child: _QuestionPanel(
                                    question: question,
                                    currentIndex: _currentIndex,
                                    total: questions.length,
                                    selectedAnswer:
                                        _selectedAnswers[_currentIndex],
                                    onSelected: (answerIndex) {
                                      setState(() {
                                        _selectedAnswers[_currentIndex] =
                                            answerIndex;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (showNavigator)
                            SizedBox(
                              width: 320,
                              child: _QuestionNavigator(
                                total: questions.length,
                                currentIndex: _currentIndex,
                                selectedAnswers: _selectedAnswers,
                                onSelected: (index) {
                                  setState(() => _currentIndex = index);
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                _ExamFooter(
                  currentIndex: _currentIndex,
                  total: questions.length,
                  onPrevious: _currentIndex == 0
                      ? null
                      : () => setState(() => _currentIndex--),
                  onNext: _currentIndex == questions.length - 1
                      ? () => _finishExam(context, questions)
                      : () => setState(() => _currentIndex++),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _finishExam(
    BuildContext context,
    List<Question> questions,
  ) async {
    final shouldFinish = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finish this mock test?'),
        content: Text(
          'You answered ${_selectedAnswers.length} of ${questions.length} questions. Do you want to submit your result now?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes, submit'),
          ),
        ],
      ),
    );
    if (shouldFinish != true || !context.mounted) return;

    final uid = context.read<AuthViewModel>().currentUser?.uid;
    if (uid != null) {
      await context.read<DashboardViewModel>().saveTestResult(
        uid: uid,
        exam: exam,
        questions: questions,
        selectedAnswers: _selectedAnswers,
        durationMinutes: DateTime.now().difference(_startedAt).inMinutes + 1,
      );
    }
    if (!context.mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mock test submitted. Analytics updated.')),
    );
  }

  Future<bool?> _confirmLeaveExam(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave this mock test?'),
        content: const Text(
          'Your current answers may not be saved. Are you sure you want to go back?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No, stay'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes, leave'),
          ),
        ],
      ),
    );
  }
}

class _ExamHeader extends StatelessWidget {
  const _ExamHeader({
    required this.exam,
    required this.question,
    required this.currentIndex,
    required this.total,
    required this.onFinish,
  });

  final Exam exam;
  final Question question;
  final int currentIndex;
  final int total;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.school, color: AppColors.primary),
          const SizedBox(width: 8),
          const Text(
            'EduPrep Pro',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 18),
          const SizedBox(height: 28, child: VerticalDivider()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${question.subject} • Question ${currentIndex + 1} of $total',
                  style: const TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.timer_outlined, color: AppColors.primaryFixedDim),
                SizedBox(width: 8),
                Text(
                  'Live',
                  style: TextStyle(
                    color: AppColors.primaryFixedDim,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(onPressed: onFinish, child: const Text('Finish Exam')),
        ],
      ),
    );
  }
}

class _QuestionPanel extends StatelessWidget {
  const _QuestionPanel({
    required this.question,
    required this.currentIndex,
    required this.total,
    required this.selectedAnswer,
    required this.onSelected,
  });

  final Question question;
  final int currentIndex;
  final int total;
  final int? selectedAnswer;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Question ${currentIndex + 1} of $total',
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            _StatusPill(question.difficulty),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          question.subject,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
        _AnalyticsCard(
          child: Text(
            question.prompt,
            style: const TextStyle(fontSize: 18, height: 1.55),
          ),
        ),
        const SizedBox(height: 18),
        for (var index = 0; index < question.options.length; index++) ...[
          _OptionCard(
            letter: String.fromCharCode(65 + index),
            text: question.options[index],
            selected: selectedAnswer == index,
            onTap: () => onSelected(index),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.secondaryContainer.withValues(alpha: .25)
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.secondary : AppColors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? AppColors.secondary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.secondary : AppColors.outline,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  letter,
                  style: TextStyle(
                    color: selected
                        ? AppColors.onPrimary
                        : AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
          ],
        ),
      ),
    );
  }
}

class _QuestionNavigator extends StatelessWidget {
  const _QuestionNavigator({
    required this.total,
    required this.currentIndex,
    required this.selectedAnswers,
    required this.onSelected,
  });

  final int total;
  final int currentIndex;
  final Map<int, int> selectedAnswers;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border(left: BorderSide(color: AppColors.outlineVariant)),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Question Navigator',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.builder(
              itemCount: total,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final isCurrent = index == currentIndex;
                final answered = selectedAnswers.containsKey(index);
                return InkWell(
                  onTap: () => onSelected(index),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppColors.secondaryContainer
                          : answered
                          ? AppColors.secondary
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isCurrent
                            ? AppColors.secondary
                            : AppColors.outlineVariant,
                        width: isCurrent ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: answered && !isCurrent
                              ? AppColors.onPrimary
                              : AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamFooter extends StatelessWidget {
  const _ExamFooter({
    required this.currentIndex,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentIndex;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(top: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
            label: const Text('Previous Question'),
          ),
          const Spacer(),
          Text(
            '${currentIndex + 1} / $total',
            style: const TextStyle(color: AppColors.onSurfaceVariant),
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: onNext,
            icon: Icon(
              currentIndex == total - 1 ? Icons.check : Icons.chevron_right,
            ),
            label: Text(currentIndex == total - 1 ? 'Finish' : 'Next Question'),
          ),
        ],
      ),
    );
  }
}

class _RequestSubjectCard extends StatelessWidget {
  const _RequestSubjectCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceContainerHigh, width: 2),
      ),
      child: const Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, size: 56, color: AppColors.outline),
            SizedBox(height: 16),
            Text(
              'Request a Subject',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Can't find what you're looking for? Let our academic team know.",
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.outline,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 14),
        ...children,
      ],
    );
  }
}

class _FilterCheck extends StatelessWidget {
  const _FilterCheck({
    required this.label,
    required this.onChanged,
    this.checked = false,
  });

  final String label;
  final VoidCallback onChanged;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: checked,
                onChanged: (_) => onChanged(),
                visualDensity: VisualDensity.compact,
                side: const BorderSide(color: AppColors.onSurfaceVariant),
                activeColor: AppColors.primary,
                checkColor: AppColors.onPrimary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: checked
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                  fontSize: 16,
                  fontWeight: checked ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRadio extends StatelessWidget {
  const _FilterRadio({
    required this.label,
    required this.onChanged,
    this.selected = false,
  });

  final String label;
  final VoidCallback onChanged;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: selected ? AppColors.secondary : AppColors.outline,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant,
                fontSize: 16,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipLabel extends StatelessWidget {
  const _ChipLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 160),
        child: Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.onPrimaryFixedVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Pagination extends StatelessWidget {
  const _Pagination();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _PageButton(icon: Icons.chevron_left),
        _PageButton(label: '1', selected: true),
        _PageButton(label: '2'),
        _PageButton(label: '3'),
        Text('...', style: TextStyle(color: AppColors.outline)),
        _PageButton(label: '12'),
        _PageButton(icon: Icons.chevron_right),
      ],
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({this.label, this.icon, this.selected = false});

  final String? label;
  final IconData? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: selected
            ? null
            : Border.all(color: AppColors.surfaceContainerHigh),
      ),
      child: Center(
        child: icon == null
            ? Text(
                label!,
                style: TextStyle(
                  color: selected
                      ? AppColors.onPrimary
                      : AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
              )
            : Icon(icon, color: AppColors.onSurfaceVariant),
      ),
    );
  }
}
