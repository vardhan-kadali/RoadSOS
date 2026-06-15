import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/utils/helpers.dart';

class EmergencyContactsScreen
    extends StatefulWidget {

  const EmergencyContactsScreen({
    super.key,
  });

  @override
  State<EmergencyContactsScreen>
      createState() =>
          _EmergencyContactsScreenState();
}

class _EmergencyContactsScreenState
    extends State<EmergencyContactsScreen> {

  List<Contact> contacts = [];

  List<Contact> emergencyContacts = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    fetchContacts();
  }

  // FETCH PHONE CONTACTS
  Future<void> fetchContacts() async {

    if (await FlutterContacts
        .requestPermission()) {
      if (!mounted) return;

      final fetchedContacts =
          await FlutterContacts
              .getContacts(
        withProperties: true,
      );

      if (!mounted) return;
      setState(() {
        contacts = fetchedContacts;
        isLoading = false;
      });

    } else {

      if (!mounted) return;

      Helpers.showSnackBar(
        context,
        "Contacts permission denied",
      );

      setState(() {
        isLoading = false;
      });
    }
  }

  // ADD EMERGENCY CONTACT
  void addEmergencyContact(
      Contact contact) {

    if (emergencyContacts.contains(contact)) {

      Helpers.showSnackBar(
        context,
        "Already added",
      );

      return;
    }

    setState(() {
      emergencyContacts.add(contact);
    });

    Helpers.showSnackBar(
      context,
      "Emergency contact added",
    );
  }

  // REMOVE CONTACT
  void removeEmergencyContact(
      Contact contact) {

    setState(() {
      emergencyContacts.remove(contact);
    });

    Helpers.showSnackBar(
      context,
      "Contact removed",
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text(
          "Emergency Contacts",
        ),
      ),

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(
                color: AppColors.red,
              ),
            )

          : Column(
              children: [

                const SizedBox(height: 20),

                const Padding(
                  padding:
                      EdgeInsets.symmetric(
                    horizontal: 24,
                  ),

                  child: Align(
                    alignment:
                        Alignment.centerLeft,

                    child: Text(
                      "Selected Emergency Contacts",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  height: 120,

                  child: emergencyContacts
                          .isEmpty

                      ? const Center(
                          child: Text(
                            "No emergency contacts selected",
                            style: TextStyle(
                              color:
                                  Colors.white60,
                            ),
                          ),
                        )

                      : ListView.builder(
                          scrollDirection:
                              Axis.horizontal,

                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 24,
                          ),

                          itemCount:
                              emergencyContacts
                                  .length,

                          itemBuilder:
                              (context, index) {

                            final contact =
                                emergencyContacts[
                                    index];

                            return Container(
                              width: 100,
                              margin:
                                  const EdgeInsets
                                      .only(
                                right: 16,
                              ),

                              child: Column(
                                children: [

                                  CircleAvatar(
                                    radius: 32,

                                    backgroundColor:
                                        AppColors
                                            .red
                                            .withValues(
                                                alpha: .2),

                                    child: const Icon(
                                      Icons.person,
                                      color:
                                          AppColors
                                              .red,
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 10),

                                  Text(
                                    contact.displayName,

                                    maxLines: 1,

                                    overflow:
                                        TextOverflow
                                            .ellipsis,

                                    style:
                                        const TextStyle(
                                      color: Colors
                                          .white,
                                    ),
                                  ),

                                  IconButton(
                                    onPressed: () {
                                      removeEmergencyContact(
                                          contact);
                                    },

                                    icon: const Icon(
                                      Icons.close,
                                      color:
                                          Colors.red,
                                      size: 18,
                                    ),
                                  )
                                ],
                              ),
                            );
                          },
                        ),
                ),

                const SizedBox(height: 10),

                Expanded(
                  child: ListView.builder(

                    padding:
                        const EdgeInsets.all(
                      24,
                    ),

                    itemCount: contacts.length,

                    itemBuilder:
                        (context, index) {

                      final contact =
                          contacts[index];

                      String phone = "";

                      if (contact
                          .phones.isNotEmpty) {

                        phone = contact
                            .phones.first.number;
                      }

                      return Padding(
                        padding:
                            const EdgeInsets.only(
                          bottom: 16,
                        ),

                        child: GestureDetector(
                          onTap: () {
                            addEmergencyContact(
                                contact);
                          },

                          child: GlassCard(
                            child: Row(
                              children: [

                                CircleAvatar(
                                  radius: 28,

                                  backgroundColor:
                                      AppColors
                                          .red
                                          .withValues(
                                              alpha: .2),

                                  child: const Icon(
                                    Icons.person,
                                    color:
                                        AppColors
                                            .red,
                                  ),
                                ),

                                const SizedBox(
                                    width: 18),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,

                                    children: [

                                      Text(
                                        contact
                                            .displayName,

                                        style:
                                            const TextStyle(
                                          color:
                                              Colors
                                                  .white,
                                          fontSize:
                                              16,
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                        ),
                                      ),

                                      const SizedBox(
                                          height:
                                              5),

                                      Text(
                                        phone,

                                        style:
                                            const TextStyle(
                                          color: Colors
                                              .white60,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const Icon(
                                  Icons.add_circle,
                                  color:
                                      AppColors.red,
                                )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
