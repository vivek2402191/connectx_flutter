import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:provider/provider.dart';
import '../models/listener_model.dart';
import '../services/api_service.dart';
import '../providers/app_provider.dart';
import 'chat_screen.dart';
import 'call_screen.dart';

class ListenerDetailScreen extends StatefulWidget {
  final ListenerModel listener;
  const ListenerDetailScreen({super.key, required this.listener});

  @override
  State<ListenerDetailScreen> createState() => _ListenerDetailScreenState();
}

class _ListenerDetailScreenState extends State<ListenerDetailScreen> {
  List<Map<String, dynamic>> _reviews = [];
  bool _loadingReviews = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final data = await ApiService().getReviews(widget.listener.id);
      if (data['success'] == true && mounted) {
        setState(() => _reviews = List<Map<String, dynamic>>.from(data['reviews']));
      }
    } catch (e) {
      print('Error loading reviews: $e');
    } finally {
      if (mounted) setState(() => _loadingReviews = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.listener;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(l),
              _buildInfoCards(l),
              _buildAbout(l),
              _buildReviews(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(l),
    );
  }

  Widget _buildHeader(ListenerModel l) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              const Icon(Icons.favorite_border, color: Color(0xFFFF6584)),
            ],
          ),
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFFF0EFFF),
            child: Text(
              l.fullName.isNotEmpty ? l.fullName[0].toUpperCase() : '?',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6C63FF),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3436),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l.specialization ?? 'General Counselor',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFFB0AEC0),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 20),
              const SizedBox(width: 4),
              Text(
                l.ratingDisplay,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3436),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(${l.totalReviews} reviews)',
                style: const TextStyle(color: Color(0xFFB0AEC0), fontSize: 14),
              ),
              const SizedBox(width: 16),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: l.isOnline ? Colors.green : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                l.isOnline ? 'Online' : 'Offline',
                style: TextStyle(
                  color: l.isOnline ? Colors.green : Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCards(ListenerModel l) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          _infoCard(Icons.work_outline, '${l.experienceYears} yrs', 'Experience'),
          const SizedBox(width: 12),
          _infoCard(Icons.headphones, '${l.totalSessions}', 'Sessions'),
          const SizedBox(width: 12),
          _infoCard(Icons.monetization_on, l.feeDisplay, 'Fee'),
        ],
      ),
    );
  }

  Widget _infoCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0EFFF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF6C63FF), size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Color(0xFFB0AEC0)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAbout(ListenerModel l) {
    if (l.about == null || l.about!.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'About',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3436),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l.about!,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF636E72),
              height: 1.5,
            ),
          ),
          if (l.languages != null) ...[
            const SizedBox(height: 16),
            const Text(
              'Languages',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: (l.languages!.split(',').map((lang) {
                return Chip(
                  label: Text(lang.trim()),
                  backgroundColor: const Color(0xFFF0EFFF),
                  labelStyle: const TextStyle(color: Color(0xFF6C63FF), fontSize: 12),
                );
              })).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReviews() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reviews',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3436),
            ),
          ),
          const SizedBox(height: 12),
          if (_loadingReviews)
            const Center(child: CircularProgressIndicator())
          else if (_reviews.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No reviews yet',
                style: TextStyle(color: Color(0xFFB0AEC0)),
              ),
            )
          else
            ...(_reviews.map((r) => _buildReviewItem(r))),
        ],
      ),
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(blurRadius: 10, color: Colors.black6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFF0EFFF),
            child: Text(
              (review['full_name'] as String? ?? '?')[0].toUpperCase(),
              style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  review['full_name'] ?? 'Anonymous',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D3436),
                  ),
                ),
                const SizedBox(height: 4),
                RatingBarIndicator(
                  rating: (review['rating'] ?? 0).toDouble(),
                  itemSize: 16,
                  itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.amber),
                ),
                if (review['review'] != null && (review['review'] as String).isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    review['review'],
                    style: const TextStyle(color: Color(0xFF636E72), fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ListenerModel l) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(blurRadius: 20, color: Colors.black12, offset: Offset(0, -5)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      otherUserId: l.userId,
                      otherUserName: l.fullName,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Chat'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF6C63FF),
                side: const BorderSide(color: Color(0xFF6C63FF)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CallScreen(
                      otherUserId: l.userId,
                      otherUserName: l.fullName,
                      isVideo: false,
                      listenerFee: l.consultationFee,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.phone),
              label: const Text('Call'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


