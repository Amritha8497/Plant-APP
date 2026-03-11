import 'package:flutter/material.dart';
import 'package:plants_app/Model/orderModel.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

class CalendarView extends StatefulWidget {
  final List<OrderModel> orders;
  const CalendarView({Key? key, required this.orders}) : super(key: key);

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  static const Color primaryGreen = Color(0xFF2E8B57);
  static const Color darkGreen = Color(0xFF173B2E);
  static const Color softGreen = Color(0xFFE8F5E9);

  DateTime _focused = DateTime.now();
  DateTime? _selected;

  late Map<DateTime, List<OrderModel>> _eventsByDate;

  @override
  void initState() {
    super.initState();
    _buildEvents();
  }

  @override
  void didUpdateWidget(CalendarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.orders != widget.orders) {
      setState(() => _buildEvents());
    }
  }

  void _buildEvents() {
    _eventsByDate = _groupByDate(widget.orders);
    final todayKey = _dateOnly(DateTime.now());
    if (_eventsByDate.containsKey(todayKey)) {
      _selected = todayKey;
    }
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Map<DateTime, List<OrderModel>> _groupByDate(List<OrderModel> orders) {
    final map = <DateTime, List<OrderModel>>{};
    for (var o in orders) {
      final key = _dateOnly(o.startDate);
      map.putIfAbsent(key, () => []).add(o);
    }
    return map;
  }

  List<OrderModel> _eventsFor(DateTime day) =>
      _eventsByDate[_dateOnly(day)] ?? [];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildCalendar(),
        if (_selected != null) _buildDateBadge(),
        _buildDayOrders(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildCalendar() {
    return TableCalendar<OrderModel>(
      firstDay: DateTime(2020),
      lastDay: DateTime(2030),
      focusedDay: _focused,
      selectedDayPredicate: (day) => isSameDay(_selected, day),
      eventLoader: _eventsFor,
      calendarFormat: CalendarFormat.month,
      availableCalendarFormats: const {CalendarFormat.month: 'Month'},
      onDaySelected: (selectedDay, focusedDay) {
        if (!isSameDay(_selected, selectedDay)) {
          setState(() {
            _selected = selectedDay;
            _focused = focusedDay;
          });
        }
      },
      onPageChanged: (focusedDay) {
        setState(() => _focused = focusedDay);
      },
      headerStyle: HeaderStyle(
        formatButtonVisible: false,
        titleCentered: true,
        leftChevronIcon:
            const Icon(Icons.chevron_left_rounded, color: darkGreen),
        rightChevronIcon:
            const Icon(Icons.chevron_right_rounded, color: darkGreen),
        titleTextStyle: const TextStyle(
          color: darkGreen,
          fontWeight: FontWeight.w700,
          fontSize: 17,
        ),
        headerPadding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(color: Colors.transparent),
      ),
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        weekendStyle: TextStyle(
          color: primaryGreen.withOpacity(0.7),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      calendarStyle: CalendarStyle(
        outsideDaysVisible: false,
        defaultTextStyle: const TextStyle(
          color: darkGreen,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        weekendTextStyle: TextStyle(
          color: Colors.grey.shade700,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        todayDecoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: primaryGreen, width: 2),
          shape: BoxShape.circle,
        ),
        todayTextStyle: const TextStyle(
          color: primaryGreen,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        selectedDecoration: const BoxDecoration(
          color: primaryGreen,
          shape: BoxShape.circle,
        ),
        selectedTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        markerSize: 6,
        markersMaxCount: 3,
        cellMargin: const EdgeInsets.all(4),
      ),
      calendarBuilders: CalendarBuilders(
        markerBuilder: (context, date, events) {
          if (events.isEmpty) return const SizedBox();
          return Positioned(
            bottom: 4,
            child: _buildDots(events.length),
          );
        },
      ),
    );
  }

  Widget _buildDateBadge() {
    final count = _eventsFor(_selected!).length;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: softGreen,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryGreen.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_rounded, color: primaryGreen, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              DateFormat('EEEE, dd MMM yyyy').format(_selected!),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: darkGreen,
              ),
            ),
          ),
          if (count > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$count order${count > 1 ? 's' : ''}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayOrders() {
    final events = _selected == null ? <OrderModel>[] : _eventsFor(_selected!);

    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            children: [
              Icon(
                _selected == null
                    ? Icons.touch_app_rounded
                    : Icons.event_busy_rounded,
                size: 40,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 10),
              Text(
                _selected == null
                    ? 'Tap a date to view orders'
                    : 'No orders on this date',
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: events.length,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemBuilder: (context, index) => _orderCard(events[index]),
    );
  }

  Widget _buildDots(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count > 3 ? 3 : count,
        (index) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 1.5),
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: index == 0 ? primaryGreen : primaryGreen.withOpacity(0.45),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _orderCard(OrderModel order) {
    final growDays = order.supplyDate.difference(order.startDate).inDays;
    final elapsed = DateTime.now().difference(order.startDate).inDays;
    final progress = growDays > 0 ? (elapsed / growDays).clamp(0.0, 1.0) : 1.0;
    final isComplete = elapsed >= growDays;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isComplete
              ? Colors.orange.withOpacity(0.3)
              : primaryGreen.withOpacity(0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: softGreen,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_florist_rounded,
                    color: primaryGreen,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    order.plantName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: darkGreen,
                    ),
                  ),
                ),
                // Status badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isComplete
                        ? Colors.orange.withOpacity(0.12)
                        : primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isComplete ? Colors.orange : primaryGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isComplete ? 'Due Soon' : 'Growing',
                        style: TextStyle(
                          color: isComplete ? Colors.orange : primaryGreen,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Info chips
            Row(
              children: [
                _infoChip(
                  icon: Icons.shopping_basket_outlined,
                  label: 'Qty',
                  value: '${order.qty}',
                ),
                const SizedBox(width: 8),
                _infoChip(
                  icon: Icons.timer_outlined,
                  label: 'Growing',
                  value: '$growDays days',
                ),
                const SizedBox(width: 8),
                _infoChip(
                  icon: Icons.local_shipping_outlined,
                  label: 'Supply',
                  value: DateFormat('dd MMM').format(order.supplyDate),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Growing progress',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 11,
                        color: isComplete ? Colors.orange : primaryGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isComplete ? Colors.orange : primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F9F6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 11, color: Colors.grey.shade500),
                const SizedBox(width: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: darkGreen,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
