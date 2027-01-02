import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/bike_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/settings_controller.dart';
import '../design_system/components/app_paper.dart';
import '../design_system/theme/app_palette.dart';
import '../design_system/tokens/app_metrics.dart';
import '../design_system/tokens/app_typography.dart';
import '../localization/localized_text.dart';
import '../models/app_settings.dart';
import '../models/timeline_item.dart';
import '../utils/formatters.dart';
import '../utils/units.dart';
import 'expense_form_view.dart';
import 'fuel_entry_form_view.dart';
import 'maintenance_form_view.dart';
import 'note_form_view.dart';
import 'widgets/add_record_menu.dart';
import 'widgets/app_routes.dart';

enum LogFilter { all, fuel, service, costs, notes }

/// Every record of the bike on one line of time.
class LogView extends StatefulWidget {
  const LogView({super.key});

  @override
  State<LogView> createState() => _LogViewState();
}

class _LogViewState extends State<LogView> {
  final _search = TextEditingController();

  /// The search field and chips scroll sideways. Without a bucket of their own
  /// they would overwrite the list's remembered position.
  final _headerStorage = PageStorageBucket();
  LogFilter _filter = LogFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(TimelineItem item, String query) {
    final kind = switch (_filter) {
      LogFilter.all => true,
      LogFilter.fuel => item is FuelItem,
      LogFilter.service => item is ServiceItem,
      LogFilter.costs => item is ExpenseItem,
      LogFilter.notes => item is NoteItem,
    };
    if (!kind) return false;
    if (query.isEmpty) return true;
    return item.searchable.nonNulls.any(
      (text) =>
          text.toLowerCase().contains(query) ||
          text.tx.toLowerCase().contains(query),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bikes = Get.find<BikeController>();
    final dashboard = Get.find<DashboardController>();
    final settings = Get.find<SettingsController>();

    return Obx(() {
      final units = Units.of(bikes.activeBike);
      final preferences = settings.settings.value;
      final query = _search.text.trim().toLowerCase();
      final all = dashboard.timeline;
      final items = all.where((item) => _matches(item, query)).toList();

      // Flat list of headers and rows so long histories stay lazy.
      final rows = <Object>[];
      DateTime? month;
      for (final item in items) {
        final itemMonth = DateTime(item.date.year, item.date.month);
        if (itemMonth != month) {
          month = itemMonth;
          final total = items
              .where(
                (other) =>
                    other.date.year == itemMonth.year &&
                    other.date.month == itemMonth.month,
              )
              .fold(0.0, (sum, other) => sum + (other.cost ?? 0));
          rows.add((month: itemMonth, total: total));
        }
        rows.add(item);
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth > 760
              ? (constraints.maxWidth - 720) / 2
              : AppSpacing.screenPadding;
          return CustomScrollView(
            key: const PageStorageKey('log-scroll'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, AppSpacing.md, side, 0),
                sliver: SliverList.list(
                  children: [
                    PaperHeader(
                      title: 'Log',
                      subtitle: bikes.activeBike?.name,
                      actions: const [AddRecordButton()],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    PageStorage(
                      bucket: _headerStorage,
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search the log'.tx,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Clear search'.tx,
                                  onPressed: () => setState(_search.clear),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PageStorage(
                      bucket: _headerStorage,
                      child: PaperChips<LogFilter>(
                        options: const [
                          (LogFilter.all, 'All'),
                          (LogFilter.fuel, 'Fuel'),
                          (LogFilter.service, 'Service'),
                          (LogFilter.costs, 'Costs'),
                          (LogFilter.notes, 'Notes'),
                        ],
                        selected: _filter,
                        onSelected: (value) => setState(() => _filter = value),
                      ),
                    ),
                    if (items.isEmpty)
                      PaperEmpty(
                        message: all.isEmpty
                            ? 'Nothing logged yet. Tap + to add the first record.'
                            : 'Nothing matches that.',
                      ),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, 0, side, AppSpacing.xxxxl),
                sliver: SliverList.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) => switch (rows[index]) {
                    final TimelineItem item => TimelineRow(
                      item: item,
                      units: units,
                      settings: preferences,
                    ),
                    (month: final DateTime month, total: final double total) =>
                      _MonthHeader(
                        month: month,
                        total: total == 0
                            ? null
                            : AppFormatters.roughMoney(preferences, total),
                      ),
                    _ => const SizedBox.shrink(),
                  },
                ),
              ),
            ],
          );
        },
      );
    });
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month, required this.total});

  final DateTime month;
  final String? total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xxl,
        bottom: AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.md,
          children: [
            Text(AppFormatters.month(month), style: text.headlineSmall),
            if (total != null)
              Text(
                total!,
                style: text.titleMedium?.copyWith(
                  color: appPaletteOf(context).secondaryText,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class TimelineRow extends StatelessWidget {
  const TimelineRow({
    super.key,
    required this.item,
    required this.units,
    required this.settings,
  });

  final TimelineItem item;
  final Units units;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final (String title, List<String?> details, Widget page) = switch (item) {
      FuelItem(:final entry) => (
        entry.stationName ?? 'Refuel'.tx,
        [
          units.fuel(entry.fuelQuantity),
          if (!entry.isFullTank) 'Partial'.tx,
          if (entry.mileage != null) units.mileage(entry.mileage!),
          units.distance(entry.odometer),
        ],
        FuelEntryFormView(entry: entry),
      ),
      ServiceItem(:final entry) => (
        entry.title.tx,
        [units.distance(entry.odometer), entry.workshop, entry.notes],
        MaintenanceFormView(entry: entry),
      ),
      ExpenseItem(:final expense) => (
        expense.category.label.tx,
        [expense.note],
        ExpenseFormView(expense: expense),
      ),
      NoteItem(:final note) => (
        note.text ?? 'Odometer reading'.tx,
        [if (note.odometer != null) units.distance(note.odometer!)],
        NoteFormView(note: note),
      ),
    };
    final subtitle = details.nonNulls.join(' · ');
    final cost = item.cost;
    return Column(
      children: [
        const Divider(height: 1),
        PaperRow(
          leading: _Day(date: item.date, item: item),
          title: title,
          subtitle: subtitle.isEmpty ? null : subtitle,
          value: cost == null ? null : AppFormatters.roughMoney(settings, cost),
          onTap: () => openPage<void>(context, page),
        ),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.date, required this.item});

  final DateTime date;
  final TimelineItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = appPaletteOf(context);
    final (icon, kind) = switch (item) {
      FuelItem() => (Icons.local_gas_station_outlined, 'Fuel'),
      ServiceItem() => (Icons.build_outlined, 'Service'),
      ExpenseItem() => (Icons.payments_outlined, 'Cost'),
      NoteItem() => (Icons.notes_rounded, 'Note'),
    };
    return Semantics(
      label: '${kind.tx}, ${AppFormatters.dayAndMonth(date)}',
      excludeSemantics: true,
      child: SizedBox(
        width: 36,
        child: Column(
          children: [
            Text(
              AppFormatters.count(date.day),
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.3),
              style: AppTypography.metric(text.titleLarge),
            ),
            Icon(icon, size: AppIconSize.sm, color: palette.secondaryText),
          ],
        ),
      ),
    );
  }
}
