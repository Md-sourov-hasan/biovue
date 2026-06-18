import 'package:flutter/material.dart';

import 'view_product_model.dart';

class ViewProductScreenVariables {
  ViewProductScreenVariables._();

  static const Color backgroundColor = Color(0xFFF4F5F7);
  static const Color primaryTextColor = Color(0xFF161E30);
  static const Color secondaryTextColor = Color(0xFF6F7888);
  static const Color bodyTextColor = Color(0xFF3E485B);
  static const double maxContentWidth = 760;

  static const String defaultDescription =
      'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s, '
      'when an unknown printer took a galley of type and scrambled it to make a type specimen book.';
}

const ViewProductModel viewProductDummyData = ViewProductModel(
  name: 'Premium Whey Protein',
  url: 'premiumsupplements.com/whey',
  price: 49.99,
  imageUrl:
      'https://images.unsplash.com/photo-1593095948071-474c5cc2989d?auto=format&fit=crop&w=1200&q=80',
  description: ViewProductScreenVariables.defaultDescription,
);
