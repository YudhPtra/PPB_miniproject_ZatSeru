import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/element_model.dart';

class ElementCard extends StatelessWidget {
  final ElementModel element;
  final VoidCallback onTap;

  const ElementCard({super.key, required this.element, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: element.color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: element.color.withValues(alpha: 0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: element.color.withValues(alpha: 0.4),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${element.atomicNumber}',
                style: GoogleFonts.nunito(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              Text(
                element.symbol,
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                  height: 1.1,
                ),
              ),
              Text(
                element.name,
                style: GoogleFonts.nunito(
                  fontSize: 7,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                element.atomicMass.toStringAsFixed(2),
                style: GoogleFonts.nunito(
                  fontSize: 7,
                  color: Colors.black45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}