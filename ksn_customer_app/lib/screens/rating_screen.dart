import 'package:flutter/material.dart';
import '../services/api_service.dart';


class RatingScreen extends StatefulWidget {
  final int bookingId;

  const RatingScreen({super.key, required this.bookingId});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int rating = 5;
  String review = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      body: Column(
        children: [
          Container(
            color: const Color(0xFFFF6B35),
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Rate Service',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Nunito')),
              ),
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [

                  const Text("⭐ Rate your experience",
                      style: TextStyle(fontFamily: 'Nunito')),

                  Slider(
                    value: rating.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    onChanged: (val) =>
                        setState(() => rating = val.toInt()),
                  ),

                  TextField(
                    decoration: const InputDecoration(
                      labelText: "Write review",
                    ),
                    onChanged: (v) => review = v,
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () async {
                      await ApiService.submitRating(
                        bookingId: widget.bookingId,
                        workerId: 0,
                        rating: rating,
                        review: review,
                      );

                      Navigator.popUntil(
                          context, (route) => route.isFirst);
                    },
                    child: const Text("Submit"),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}