import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../form_helpers.dart';

// Store these names in Firestore; use fixed Flutter icons to display them.
const serviceIcons = <String, IconData>{
  'cleaning': Icons.cleaning_services_outlined,
  'repair': Icons.build_outlined,
  'delivery': Icons.local_shipping_outlined,
  'support': Icons.support_agent,
};

class ServicePage extends StatefulWidget {
  const ServicePage({super.key, required this.auth, required this.firestore});
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  late final CollectionReference<Map<String, dynamic>> services;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> serviceStream;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    // Database path: users / the logged-in user's UID / services.
    services = widget.firestore
        .collection('users')
        .doc(widget.auth.currentUser!.uid)
        .collection('services');
    serviceStream = services.orderBy('title').snapshots();
  }

  void showMessage(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> openForm([
    DocumentSnapshot<Map<String, dynamic>>? document,
  ]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ServiceFormDialog(services: services, document: document),
    );
    if (saved == true) {
      showMessage(document == null ? 'Service added.' : 'Service updated.');
    }
  }

  Future<void> deleteService(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete service?'),
        content: Text(
          'Remove "${document.data()!['title']}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      // DELETE: remove the document from Firestore.
      await document.reference.delete();
      showMessage('Service deleted.');
    } on FirebaseException catch (error) {
      showMessage(firebaseMessage(error));
    } catch (_) {
      showMessage('Could not delete the service. Please try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> logout() async {
    setState(() => busy = true);
    try {
      await widget.auth.signOut();
      // The auth listener in main.dart returns to HomePage.
    } on FirebaseAuthException catch (error) {
      showMessage(firebaseMessage(error));
    } catch (_) {
      showMessage('Could not log out. Please try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Services'),
      actions: [
        IconButton(
          tooltip: 'Logout',
          onPressed: busy ? null : logout,
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Logged in: ${widget.auth.currentUser?.email ?? ""}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text('My services', style: TextStyle(fontSize: 22)),
                  ),
                  FilledButton.icon(
                    onPressed: busy ? null : () => openForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Service'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (busy) const LinearProgressIndicator(),
              // READ: the list updates when Firestore data changes.
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: serviceStream,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      return Center(
                        child: Text(
                          error is FirebaseException ? firebaseMessage(error) : 'Could not load services. Check your connection.',
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final documents = snapshot.data!.docs;
                    if (documents.isEmpty) {
                      return const Center(child: Text('No services yet'));
                    }
                    return ListView.separated(
                      itemCount: documents.length,
                      separatorBuilder: (_, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final document = documents[index];
                        final data = document.data();
                        return Card(
                          key: ValueKey(document.id),
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                            side: const BorderSide(color: Colors.grey),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      serviceIcons[data['icon']] ??
                                          Icons.support_agent,
                                      color: Colors.teal,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        data['title'] as String,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(data['description'] as String),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: busy
                                          ? null
                                          : () => openForm(document),
                                      icon: const Icon(Icons.edit, size: 18),
                                      label: const Text('Edit'),
                                    ),
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                      onPressed: busy
                                          ? null
                                          : () => deleteService(document),
                                      icon: const Icon(Icons.delete, size: 18),
                                      label: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// A single form handles both CREATE and UPDATE.
class ServiceFormDialog extends StatefulWidget {
  const ServiceFormDialog({super.key, required this.services, this.document});
  final CollectionReference<Map<String, dynamic>> services;
  final DocumentSnapshot<Map<String, dynamic>>? document;

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController title;
  late final TextEditingController description;
  late String selectedIcon;
  bool saving = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    final data = widget.document?.data();
    title = TextEditingController(text: data?['title'] as String? ?? '');
    description = TextEditingController(
      text: data?['description'] as String? ?? '',
    );
    final icon = data?['icon'] as String? ?? 'cleaning';
    selectedIcon = serviceIcons.containsKey(icon) ? icon : 'cleaning';
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving || !formKey.currentState!.validate()) return;
    setState(() {
      saving = true;
      errorMessage = null;
    });
    try {
      final data = {
        'title': title.text.trim(),
        'description': description.text.trim(),
        'icon': selectedIcon,
      };
      if (widget.document == null) {
        await widget.services.add(data); // CREATE
      } else {
        await widget.document!.reference.update(data); // UPDATE
      }
      if (mounted) Navigator.pop(context, true);
    } on FirebaseException catch (error) {
      if (mounted) setState(() => errorMessage = firebaseMessage(error));
    } catch (_) {
      if (mounted) {
        setState(() => errorMessage = 'Could not save. Please try again.');
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: AlertDialog(
      title: Text(widget.document == null ? 'Add Service' : 'Edit Service'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('serviceTitle'),
                  controller: title,
                  enabled: !saving,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('serviceDescription'),
                  controller: description,
                  enabled: !saving,
                  maxLength: 300,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Description is required'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const Key('serviceIcon'),
                  initialValue: selectedIcon,
                  decoration: const InputDecoration(labelText: 'Icon'),
                  items: serviceIcons.entries
                      .map(
                        (entry) => DropdownMenuItem(
                          value: entry.key,
                          child: Row(
                            children: [
                              Icon(entry.value),
                              const SizedBox(width: 10),
                              Text(entry.key),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: saving
                      ? null
                      : (value) => setState(() => selectedIcon = value!),
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: saving ? null : save,
          child: Text(saving ? 'Saving...' : 'Save'),
        ),
      ],
    ),
  );
}
