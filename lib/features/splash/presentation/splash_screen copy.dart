// import 'dart:math' as math;
// import 'dart:ui';
// import 'package:biovue/features/splash/controllers/splash_controller.dart';
// import 'package:biovue/routes/app_routes.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key, this.onFinished});

//   final VoidCallback? onFinished;

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with TickerProviderStateMixin {
//   late final SplashController c;

//   // entrance + float
//   late final AnimationController intro;
//   late final Animation<double> fade;
//   late final Animation<double> slideY;
//   late final AnimationController floaty;

//   @override
//   void initState() {
//     super.initState();

//     c = SplashController(vsync: this);

//     intro = AnimationController(
//         vsync: this, duration: const Duration(milliseconds: 1200));
//     fade = CurvedAnimation(parent: intro, curve: Curves.easeOut);
//     slideY = Tween<double>(begin: 10, end: 0).animate(
//       CurvedAnimation(parent: intro, curve: Curves.easeOutCubic),
//     );

//     floaty =
//         AnimationController(vsync: this, duration: const Duration(seconds: 6))
//           ..repeat();

//     intro.forward();
//     c.start(
//       delay: const Duration(seconds: 5),
//       onDone: () {
//         if (!mounted) return;
//         // Get.offNamed(AppRoute.getLoginScreen());
//         widget.onFinished?.call();
//       },
//     );
//   }

//   @override
//   void dispose() {
//     c.dispose();
//     intro.dispose();
//     floaty.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     const primary = Color(0xFF003366);
//     const secondary = Color(0xFFA8E6CF);

//     return Scaffold(
//       body: Stack(
//         children: [
//           Positioned.fill(
//             child: Image.network(
//               'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?auto=format&fit=crop&q=80&w=2000',
//               fit: BoxFit.cover,
//             ),
//           ),
//           Positioned.fill(
//             child: Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Color(0x66003366),
//                     Color(0x33003366),
//                     Color(0x99003366),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           Positioned.fill(
//             child: BackdropFilter(
//               filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
//               child: const SizedBox.shrink(),
//             ),
//           ),
//           SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//               child: Stack(
//                 children: [
//                   Positioned(
//                     top: 0,
//                     left: 0,
//                     right: 0,
//                     child: _StatusBarRow(),
//                   ),
//                   Column(
//                     children: [
//                       const Spacer(),
//                       AnimatedBuilder(
//                         animation: Listenable.merge([intro, floaty]),
//                         builder: (_, __) {
//                           final floatOffset =
//                               math.sin(floaty.value * math.pi * 2) * -10;
//                           return Opacity(
//                             opacity: fade.value,
//                             child: Transform.translate(
//                               offset: Offset(0, slideY.value + floatOffset),
//                               child: Column(
//                                 children: const [
                                 
//                                   SizedBox(height: 18),
//                                   Text(
//                                     'BioVue',
//                                     style: TextStyle(
//                                       fontSize: 44,
//                                       fontWeight: FontWeight.w800,
//                                       fontStyle: FontStyle.italic,
//                                       letterSpacing: -0.5,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                                   SizedBox(height: 6),
//                                   Text(
//                                     'DIGITAL WELLNESS',
//                                     style: TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.w600,
//                                       letterSpacing: 3.2,
//                                       color: secondary,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                       const Spacer(),
//                       SizedBox(
//                         width: 220,
//                         height: 6,
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(999),
//                           child: ColoredBox(
//                             color: Colors.white.withOpacity(0.20),
//                             child: AnimatedBuilder(
//                               animation: c.progress,
//                               builder: (_, __) {
//                                 final t = c.progress.value;
//                                 final dx = lerpDouble(-1.0, 2.0, t)!;
//                                 return Align(
//                                   alignment: Alignment(dx, 0),
//                                   child: FractionallySizedBox(
//                                     widthFactor: 1 / 3,
//                                     child: DecoratedBox(
//                                       decoration: BoxDecoration(
//                                         color: secondary,
//                                         borderRadius:
//                                             BorderRadius.circular(999),
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 22),
//                       Column(
//                         children: [
//                           Text(
//                             'PREMIUM HEALTH ARCHITECTURE',
//                             style: TextStyle(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                               letterSpacing: 1.6,
//                               color: Colors.white.withOpacity(0.8),
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.shield_outlined,
//                                   size: 16,
//                                   color: Colors.white.withOpacity(0.6)),
//                               const SizedBox(width: 16),
//                               Icon(Icons.verified_outlined,
//                                   size: 16,
//                                   color: Colors.white.withOpacity(0.6)),
//                               const SizedBox(width: 16),
//                               Icon(Icons.lock_outline,
//                                   size: 16,
//                                   color: Colors.white.withOpacity(0.6)),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 18),
//                       Container(
//                         width: 130,
//                         height: 6,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.30),
//                           borderRadius: BorderRadius.circular(999),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _StatusBarRow extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 6),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: const [
//           Text(
//             '9:41',
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//           Row(
//             children: [
//               Icon(Icons.signal_cellular_alt, size: 14, color: Colors.white),
//               SizedBox(width: 6),
//               Icon(Icons.wifi, size: 14, color: Colors.white),
//               SizedBox(width: 6),
//               Icon(Icons.battery_full, size: 18, color: Colors.white),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _LogoBubble extends StatelessWidget {
//   const _LogoBubble({required this.primary, required this.secondary});

//   final Color primary;
//   final Color secondary;

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       clipBehavior: Clip.none,
//       children: [
//         Container(
//           padding: const EdgeInsets.all(22),
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.10),
//             borderRadius: BorderRadius.circular(999),
//             border: Border.all(color: Colors.white.withOpacity(0.30)),
//             boxShadow: const [
//               BoxShadow(
//                 blurRadius: 24,
//                 offset: Offset(0, 10),
//                 color: Colors.black12,
//               )
//             ],
//           ),
//           child: SizedBox(
//             height: 140,
//             child: AspectRatio(
//               aspectRatio: 1,
//               child: Image.network(
//                 'https://lh3.googleusercontent.com/aida-public/AB6AXuDprvaFFvXoR6bq0_XtN7dUip2oleUnTOV_qkQM096DgQ1XZUod7UBq9Qbrhx1XzApb67rWW5Jit0YiSA_pnEkEqf-tzNAmM1V0eiaTXFi0ixHU_z9ss2D2k5pXU8BVeSDjTjykOX0Qc78orhMcNEuE68kuoAKWqctqutBszjNZlUklWSef1e5_hcsUSYMagnJ5BeQROx9qTcbp6SxzFNQHV7aapZs268RnA9qh6hCU_q0ohhb2Nzc9W8zrWEZ7ptB3MTfFEq44LNY',
//                 fit: BoxFit.contain,
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: 70,
//           left: 130,
//           child: _PulseDot(color: secondary.withOpacity(0.60)),
//         ),
//       ],
//     );
//   }
// }

// class _PulseDot extends StatefulWidget {
//   const _PulseDot({required this.color});
//   final Color color;

//   @override
//   State<_PulseDot> createState() => _PulseDotState();
// }

// class _PulseDotState extends State<_PulseDot>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController a =
//       AnimationController(vsync: this, duration: const Duration(seconds: 3))
//         ..repeat(reverse: true);

//   @override
//   void dispose() {
//     a.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: a,
//       builder: (_, __) {
//         final s = lerpDouble(1.0, 1.05, a.value)!;
//         final o = lerpDouble(1.0, 0.8, a.value)!;
//         return Opacity(
//           opacity: o,
//           child: Transform.scale(
//             scale: s,
//             child: Container(
//               width: 16,
//               height: 16,
//               decoration: BoxDecoration(
//                 color: widget.color,
//                 shape: BoxShape.circle,
//                 boxShadow: [BoxShadow(blurRadius: 12, color: widget.color)],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
