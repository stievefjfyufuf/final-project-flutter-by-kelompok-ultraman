import 'dart:async';
import 'package:schedule/pages/service/play_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lottie/lottie.dart';
import 'package:schedule/pages/lucky_page/lucky_model.dart';
import 'package:schedule/pages/service/todo_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LuckyPage extends StatefulWidget {
  const LuckyPage({super.key});

  @override
  State<LuckyPage> createState() => _LuckyPageState();
}

class _LuckyPageState extends State<LuckyPage> {
  StreamController<int> controller = StreamController<int>.broadcast();
  String selectedlucky = '';
  String infolucky = '';
  int countspin = 0;
  int durationReset = 5;
  bool isSpining = false;
  DateTime now = DateTime.now();
  DateTime? lastResetTime;
  final int maxspin = 3;
  final _box = Hive.box<LuckyBox>('lucky_box');
  bool? enableSound;

  @override
  void initState() {
    super.initState();
    controller.stream.listen((index) {
      setState(() {
        selectedlucky = wheelitems[index];
      });
    });
    load();
    _load();
  }

  @override
  void dispose() {
    controller.close();
    super.dispose();
  }

  void updatedlucky() async {
    if (_box.isNotEmpty) {
      _box.putAt(
          0, LuckyBox(countspin, selectedlucky, rewardedItem, lastResetTime));
    } else {
      _box.add(LuckyBox(countspin, '', '', lastResetTime));
    }
  }

  void resetspin() async {
    if (_box.isNotEmpty) {
      _box.putAt(0,
          LuckyBox(countspin, infolucky, selectedlucky, lastResetTime = now));
    } else {
      _box.add(
          LuckyBox(countspin, infolucky, selectedlucky, lastResetTime = now));
    }
  }

  Future<void> _load() async {
    var perfs = await SharedPreferences.getInstance();
    setState(() {
      enableSound = perfs.getBool('enable_Sound');
    });
  }

  void load() async {
    if (_box.isEmpty) {
      _box.add(
          LuckyBox(countspin, infolucky, selectedlucky, lastResetTime = now));
    }
  }

  bool canReset() {
    if (lastResetTime == null) return true;
    return now.difference(lastResetTime!).inMilliseconds >= durationReset;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lucky Me'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    scrollable: true,
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('About Lucky Me'),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    //scrollable: true,
                    content: const Text(aboutlucky),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: _box.listenable(),
        builder: (context, box, child) {
          var luckyItem = box.isNotEmpty ? box.getAt(0) : null;
          lastResetTime = luckyItem!.lastResetTime;
          //selectedlucky = luckyItem.reward;
          return Padding(
            padding:
                const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 20),
            child: ListView(
              children: [
                // Container pertama di bagian atas
                Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade200,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade100, width: 5),
                  ),
                  child: Text(
                    'Play the Fortune Wheel',
                    style: TextStyle(
                        fontSize: 16.0,
                        color: ThemeData().colorScheme.secondary),
                  ),
                ),

                const SizedBox(height: 20), // Use SizedBox instead of Spacer

                // Reset button
                Container(
                  alignment: Alignment.topRight,
                  child: ElevatedButton(
                    onPressed: (canReset())
                        ? () {
                            setState(() {
                              countspin = 0;
                              resetspin();
                            });
                          }
                        : null,
                    child: const Text('Reset?'),
                  ),
                ),

                const SizedBox(height: 20), // Use SizedBox instead of Spacer

                SizedBox(
                  height: 300,
                  child: FortuneWheel(
                    animateFirst: false,
                    onAnimationEnd: () {
                      Sound.playSfx(
                          path: 'sfx/winning.mp3',
                          enableSound: enableSound ?? true);
                      showDialog(
                        context: context,
                        builder: (context) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned.fill(
                                child: Lottie.asset(
                                  'assets/image/congrat3.json',
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Lottie.asset('assets/image/congrat.json',
                                  fit: BoxFit.fill),
                              AlertDialog(
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Congratulation!',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w500)),
                                    IconButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      icon: const Icon(Icons.close_rounded),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                content: (selectedlucky == wheelitems[0] ||
                                        selectedlucky == wheelitems[4])
                                    ? Row(
                                        children: [
                                          Expanded(
                                              child: Text(
                                            '$selectedlucky : ',
                                            style:
                                                const TextStyle(fontSize: 18),
                                          )),
                                          Expanded(
                                              child: Text(
                                            '"$rewardedItem"',
                                            style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w500),
                                          ))
                                        ],
                                      )
                                    : Text(
                                        selectedlucky,
                                        style: const TextStyle(fontSize: 18),
                                        textAlign: TextAlign.center,
                                      ),
                              ),
                            ],
                          );
                        },
                      );

                      setState(() {
                        infolucky = selectedlucky;
                        isSpining = false;
                        updatedlucky();
                      });
                    },
                    selected: controller.stream,
                    items: [
                      for (var i in wheelitems) FortuneItem(child: Text(i))
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Tombol spin
                Container(
                  padding:
                      const EdgeInsets.only(left: 90, right: 90, bottom: 10),
                  child: ElevatedButton(
                    onPressed: (!isSpining && luckyItem.countspin < maxspin)
                        ? () async {
                            await Sound.playSfx(
                                path: 'sfx/button_click.mp3',
                                enableSound: enableSound ?? true);
                            await Sound.playSfx(
                                path: 'sfx/spinning.mp3',
                                enableSound: enableSound ?? true);
                            setState(() {
                              isSpining = true;
                              infolucky = '';
                              selectedlucky = '';
                              controller
                                  .add(Fortune.randomInt(0, wheelitems.length));
                              countspin++;
                            });
                          }
                        : null,
                    child: luckyItem.countspin < maxspin
                        ? Text('Spin Now (${maxspin - luckyItem.countspin})')
                        : const Text('No Spins Left'),
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  alignment: Alignment.bottomCenter,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      width: 0,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          SizedBox(
                            height: 80,
                            child: Lottie.asset('assets/image/fortune.json'),
                          ),
                          Flexible(
                            child: Text(
                              'Let\'s find out your fortune today',
                              style: TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withOpacity(1.0),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        height: 5,
                        thickness: 1.0,
                        indent: 30.0,
                        endIndent: 30.0,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.5),
                      ),
                      const SizedBox(height: 3),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Text(
                          luckyItem.infolucky.isEmpty ||
                                  luckyItem.infolucky == 'Zonk'
                              ? 'You don\'t spin the wheel yet, try to spin it to see your fortune now'
                              : (luckyItem.infolucky == wheelitems[0] ||
                                      luckyItem.infolucky == wheelitems[4])
                                  ? '${luckyItem.infolucky} : ${luckyItem.reward}'
                                  : 'Your Reward is : ${luckyItem.infolucky}',
                          style: TextStyle(
                            fontSize: 15.0,
                            fontWeight: FontWeight.w500,
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withOpacity(1.0),
                          ),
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
    );
  }
}
