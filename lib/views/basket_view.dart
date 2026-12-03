import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/booking_item.dart';
import 'package:southsea_cinema/models/cart_item.dart';
import 'package:southsea_cinema/repository/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  final BasketRepository basket = BasketRepository.instance;
  List<Booking> _bookings = [];
  Map<int, List<BookingItem>> _bookingItems = {};
  bool _loadingBookings = true;
  String _bookingsError = '';
  String _confirmationMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final List<Booking> bookings =
          await CinemaDatabase.instance.getAllBookings();
      final Map<int, List<BookingItem>> itemsByBooking =
          await CinemaDatabase.instance.getItemsByBooking();
      if (!mounted) {
        return;
      }
      setState(() {
        _bookings = bookings;
        _bookingItems = itemsByBooking;
        _bookingsError = '';
        _loadingBookings = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _bookingsError = 'Could not load bookings: $error';
        _loadingBookings = false;
      });
    }
  }

  String _buildSummary(List<CartItem> items) {
    final List<String> parts = [];
    for (final CartItem item in items) {
      parts.add('${item.quantity} x ${item.movie.title}');
    }
    return parts.join(', ');
  }

  List<BookingItem> _buildBookingItems(List<CartItem> items) {
    final List<BookingItem> bookingItems = [];
    for (final CartItem item in items) {
      bookingItems.add(
        BookingItem(
          movieId: item.movie.id,
          movieTitle: item.movie.title,
          unitPrice: item.movie.ticketPrice,
          quantity: item.quantity,
        ),
      );
    }
    return bookingItems;
  }

  String _formatDate(DateTime now) {
    final String day = now.day.toString().padLeft(2, '0');
    final String month = now.month.toString().padLeft(2, '0');
    final String hour = now.hour.toString().padLeft(2, '0');
    final String minute = now.minute.toString().padLeft(2, '0');
    return '$day/$month/${now.year} $hour:$minute';
  }

  Future<void> _checkout() async {
    final List<CartItem> items = basket.getItems();
    if (items.isEmpty) {
      setState(() {
        _confirmationMessage = 'Your basket is empty';
      });
      return;
    }

    final String summary = _buildSummary(items);
    final List<BookingItem> bookingItems = _buildBookingItems(items);
    final double total = basket.getTotalDue();
    final String date = _formatDate(DateTime.now());

    try {
      final CinemaDatabase database = CinemaDatabase.instance;
      final int bookingNumber = await database.getNextBookingNumber();
      final Booking booking = Booking(
        bookingNumber: bookingNumber,
        summary: summary,
        total: total,
        date: date,
      );

      await database.insertBookingWithItems(booking, bookingItems);
      basket.clear();
      if (!mounted) {
        return;
      }
      setState(() {
        _confirmationMessage = 'Booking $bookingNumber saved';
      });
      await _loadBookings();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _confirmationMessage = 'Could not save your booking: $error';
      });
    }
  }

  Widget _buildBookingCard(Booking booking) {
    List<BookingItem> items = [];
    final int? bookingId = booking.id;
    if (bookingId != null) {
      final List<BookingItem>? found = _bookingItems[bookingId];
      if (found != null) {
        items = found;
      }
    }

    final List<Widget> details = [];
    if (items.isEmpty) {
      details.add(Text(booking.summary));
    } else {
      for (final BookingItem item in items) {
        final String price = item.unitPrice.toStringAsFixed(2);
        final String lineTotal = item.lineTotal.toStringAsFixed(2);
        details.add(
          Text(
            '${item.quantity} x ${item.movieTitle} - £$price each: £$lineTotal',
          ),
        );
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Booking #${booking.bookingNumber}',
                style: const TextStyle(
                  color: cinemaBrand,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '£${booking.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: cinemaBrand,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ...details,
          const SizedBox(height: 4),
          Text(
            booking.date,
            style: const TextStyle(color: cinemaFontMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsSection() {
    if (_loadingBookings) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_bookingsError.isNotEmpty) {
      return Text(_bookingsError);
    } else if (_bookings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(
            'No bookings yet',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    final List<Widget> cards = [];
    for (final Booking booking in _bookings) {
      cards.add(_buildBookingCard(booking));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: cards,
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<CartItem> items = basket.getItems();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Basket'),
      ),
      drawer: const NavDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MY ORDER',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                items.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(
                          child: Text(
                            'Your basket is empty',
                            style: TextStyle(
                              fontSize: 20,
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final CartItem item = items[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            color: Theme.of(context).colorScheme.surface,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    '${item.quantity} Tickets',
                                    style: const TextStyle(
                                      color: cinemaBrand,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.movie.title,
                                        style: const TextStyle(
                                          color: cinemaBrand,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.movie.screeningTime,
                                        style: const TextStyle(
                                          color: cinemaBrand,
                                        ),
                                      ),
                                      Text(
                                        item.movie.runtime,
                                        style: const TextStyle(
                                          color: cinemaBrand,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '£${item.lineTotal.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          color: cinemaBrand,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        color: cinemaBrand,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.white,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              basket.removeItem(index);
                                            });
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                const SizedBox(height: 16),
                Text(
                  'Tickets: ${basket.totalItemCount}',
                  style: const TextStyle(
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Subtotal: £${basket.getSubtotal().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Service Charge: £${basket.getServiceCharge().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Total Due: £${basket.getTotalDue().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Checkout',
                  onPressed: () {
                    _checkout();
                  },
                ),
                if (_confirmationMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _confirmationMessage,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                const Text(
                  'PAST BOOKINGS',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildBookingsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
