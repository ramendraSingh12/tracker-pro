import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/providers/providers.dart';
import 'package:tracker_pro/screens/login_page.dart';

class Homepage extends ConsumerStatefulWidget {
  const Homepage({super.key});

  @override
  ConsumerState<Homepage> createState() => _HomepageState(); // Proper generic type
}

class _HomepageState extends ConsumerState<Homepage> {
  // Current user ko safe tareeke se lene ke liye
  User? get user => FirebaseAuth.instance.currentUser;

  // State ke andar ye list declare karein
  List<Map<String, dynamic>> submissionHistory = [];

  // textediting controller
  final TextEditingController _controller = TextEditingController();

  /// to handle the pickedDate
  String? _pickedDate;

  // Submit button ke function mein data add karein
  void handleSubmission() {
    setState(() {
      submissionHistory.add({
        'date': DateTime.now().toString(),
        'score': _controller.text, // Aapka text field data
        'progress': 0.75, // Aapka progress data
      });

      _controller.text = "";
    });
  }

  void logout() async {
    final bool? status = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Are you sure?"),
        content: const Text("Do you really want to logout?"),
        actions: [
          TextButton(
            // Dialogs mein TextButton zyada clean lagte hain
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.green)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (status ?? false) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return; // ✅ Navigation se pehle safety check

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false, // Taaki user back karke wapas na aa sake
      );
    }
  }

  Future<void> deleteAccount() async {
    final bool? status = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Account?"),
        content: const Text(
          "This action is permanent and might require a recent login.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Delete Everything",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (status ?? false) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          // 1. Firestore data delete karo
          await FirebaseFirestore.instance
              .collection("users")
              .doc(currentUser.uid)
              .delete();

          // 2. Auth user delete karo
          await currentUser.delete();

          if (!mounted) return;
          Helper.messenger(context, "Account Deleted Successfully");

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        if (e.code == 'requires-recent-login') {
          Helper.messenger(
            context,
            "Please logout and login again to delete account.",
          );
        } else {
          Helper.messenger(context, e.message ?? "Delete failed");
        }
      } catch (error) {
        if (!mounted) return;
        Helper.messenger(context, error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if user exists (Safety)
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    _pickedDate = ref.watch(dateProvider).toString();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent, // Transparent background
        flexibleSpace: Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange.shade400, Colors.deepOrange.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.bolt_rounded,
              color: Colors.white,
            ), // Ek dynamic icon
            const SizedBox(width: 8),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
                children: [
                  const TextSpan(
                    text: "TRACKER",
                    style: TextStyle(color: Colors.white),
                  ),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.top,
                    child: Transform.translate(
                      offset: const Offset(2, -8),
                      child: const Text(
                        "PRO",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        centerTitle: true,
        // Drawer icon ko bhi color dena zaroori hai
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: _customDrawerBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              /// grod for four element to keep in check
              gridViewBar(),

              /// total question attempt values
              textFormFieldBar(),

              /// submit button
              submitButtonBar(),

              /// circle progress bar
              circleProgressBar(), // value should be start with '0.' e.g. 0.14

              const Divider(height: 40, thickness: 2), // Ek separator line
              /// history bar
              const Text(
                "History",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              // History List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: submissionHistory.length,
                itemBuilder: (context, index) {
                  final item = submissionHistory[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(child: Text("${index + 1}")),
                      title: Text("Score: ${item['score']}"),
                      subtitle: Text(
                        "Time: ${item['date'].toString().substring(11, 16)}",
                      ), // Only time
                      // Edit aur Delete Buttons
                      trailing: Row(
                        mainAxisSize: MainAxisSize
                            .min, // Zaroori hai Row ko limit karne ke liye
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => editEntry(index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteEntry(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Drawer _customDrawerBar() {
    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // 1. Premium Gradient Header
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange.shade400, Colors.deepOrange.shade700],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            accountName: Text(
              user?.displayName ?? "User",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: Text(user?.email ?? "No Email"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: user?.photoURL != null
                    ? NetworkImage(user!.photoURL!)
                    : null,
                child: user?.photoURL == null
                    ? const Icon(Icons.person, size: 40, color: Colors.orange)
                    : null,
              ),
            ),
            otherAccountsPictures: [_themeToggler()], // Refactored toggle
          ),

          // 2. Navigation Items
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  _drawerTile(
                    icon: Icons.home_rounded,
                    title: "Dashboard",
                    onTap: () => Navigator.pop(context),
                    isSelected: true, // Example highlight
                  ),
                  _drawerTile(
                    icon: Icons.settings_rounded,
                    title: "Settings",
                    onTap: () {},
                  ),
                  _drawerTile(
                    icon: Icons.analytics_rounded,
                    title: "Statistics",
                    onTap: () {},
                  ),
                  const Divider(),
                  _drawerTile(
                    icon: Icons.logout_rounded,
                    title: "Log Out",
                    onTap: logout,
                    color: Colors.blueGrey,
                  ),
                ],
              ),
            ),
          ),

          // 3. Danger Zone (Footer)
          const Divider(),
          _drawerTile(
            icon: Icons.delete_forever_rounded,
            title: "Delete Account",
            onTap: deleteAccount,
            color: Colors.red,
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  // Reusable Tile Widget for cleaner code
  Widget _drawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
    bool isSelected = false,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color ?? (isSelected ? Colors.orange : null)),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: Colors.orange.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  // Separated Theme Toggler Logic
  Widget _themeToggler() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, anim) =>
          ScaleTransition(scale: anim, child: child),
      child: IconButton(
        key: ValueKey(ref.watch(themeProvider)),
        onPressed: () {
          final current = ref.read(themeProvider);
          ref.read(themeProvider.notifier).state = current == ThemeMode.dark
              ? ThemeMode.light
              : ThemeMode.dark;
        },
        icon: Icon(
          ref.watch(themeProvider) == ThemeMode.dark
              ? Icons.light_mode
              : Icons.dark_mode,
          color: Colors.white,
        ),
      ),
    );
  }

  Padding submitButtonBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        width: double.infinity, // Poori width lene ke liye
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: const LinearGradient(
            colors: [Colors.orange, Colors.deepOrange],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent, // Gradient dikhane ke liye
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          onPressed: () {
            // Aapka logic yahan aayega
            handleSubmission(); // call to add and delete element from the history details
          },
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "SUBMIT TASK",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(width: 10),
              Icon(Icons.rocket_launch_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  // Data edit karne ke liye function
  void editEntry(int index) {
    // Example: TextField ki value controller mein set karein aur purana data delete kar dein
    // Ya fir ek Dialog box open karke nayi value lein
    final TextEditingController editController = TextEditingController(
      text: submissionHistory[index]['score'],
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Score"),
        content: TextField(controller: editController),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                submissionHistory[index]['score'] = editController.text;
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // Data delete karne ke liye function
  void deleteEntry(int index) {
    setState(() {
      submissionHistory.removeAt(index);
    });
  }

  Padding textFormFieldBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: TextFormField(
        controller: _controller,
        keyboardType: TextInputType.number,
        // InputFormatters add karein taaki user galti se bhi text na likh paye
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          labelText: "Total Questions Attempted",
          hintText: "For: $_pickedDate",
          hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)),
          prefixIcon: const Icon(Icons.edit_note_rounded, color: Colors.orange),

          // Suffix Icon logic improved
          suffixIcon: Padding(
            padding: const EdgeInsets.only(
              right: 8.0,
            ), // Container ki jagah simple padding
            child: IconButton(
              onPressed: () async {
                final DateTime? pickedDate = await Helper.pickDate(context);

                // NULL CHECK: User cancel kare toh crash na ho
                if (pickedDate != null) {
                  ref.watch(dateProvider.notifier).state = pickedDate;
                }
              },
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: Colors.orange,
                  size: 21,
                ),
              ),
            ),
          ),

          // Borders aur Colors (Cleaned up)
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.orange, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            // Error state bhi handle karein
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          filled: true,
          fillColor: Colors.orange.withValues(
            alpha: 0.03,
          ), // Light tint better lagta hai
          labelStyle: const TextStyle(color: Colors.grey),
          floatingLabelStyle: const TextStyle(
            color: Colors.orange,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Center circleProgressBar({double value = 0.0}) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        height: 220, // Size thoda set kiya
        width: 220,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05), // Background halka rakha
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment:
              Alignment.center, // Saare widgets ko beech mein lane ke liye
          children: [
            // 1. Background Circle (Jo khali dikhega)
            SizedBox(
              height: 200,
              width: 200,
              child: CircularProgressIndicator(
                value: 1.0, // Full circle
                strokeWidth: 12,
                color: Colors.grey.withValues(alpha: 0.2), // Light grey track
              ),
            ),
            // 2. Actual Progress Circle with Animation
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: value), // 0.2 matlab 20%
              duration: const Duration(milliseconds: 1500),
              builder: (context, value, child) {
                return SizedBox(
                  height: 200,
                  width: 200,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 12,
                    strokeCap: StrokeCap
                        .round, // Progress ke edges round dikhenge (Premium look)
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.orange,
                    ),
                  ),
                );
              },
            ),
            // 3. Middle Text
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Progress",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                Text(
                  "${(value * 100).toInt()}%", // Progress value here
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // custom function for UI
  Widget buildTrackerCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        // withValues ka use yahan karein
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.05)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),

            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  GridView gridViewBar() {
    return GridView(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
      ),
      children: [
        buildTrackerCard(
          "Target",
          "4800 Question",
          Icons.track_changes,
          Colors.purple,
        ),
        buildTrackerCard(
          "Daily Task",
          "300/day",
          Icons.directions_walk,
          Colors.yellow,
        ),
        buildTrackerCard(
          "Questions attempt",
          "0",
          Icons.bedtime,
          Colors.orange,
        ),
        buildTrackerCard(
          "Left question Today",
          "0",
          Icons.local_fire_department,
          Colors.indigo,
        ),
      ],
    );
  }
}
