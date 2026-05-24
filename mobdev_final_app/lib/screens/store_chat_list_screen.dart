import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_provider.dart';
import 'store_chat_detail_screen.dart';

class StoreChatListScreen extends StatelessWidget {
  const StoreChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chats = context.watch<ChatProvider>().threads;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Store Chats'),
            Text(
              'Order updates & shop messages',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
      body: chats.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No store chats yet.\nCheckout to confirm orders with a shop.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: chats.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final thread = chats[i];
                final last = thread.messages.isNotEmpty
                    ? thread.messages.last
                    : null;
                final preview = last?.text ?? 'No messages yet';

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.storefront,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      thread.storeName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: thread.hasPendingOrder
                        ? Chip(
                            label: const Text('Confirm'),
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.15),
                            labelStyle: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 11,
                            ),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              StoreChatDetailScreen(threadId: thread.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
