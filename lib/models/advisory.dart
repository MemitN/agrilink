enum ChatSender { farmer, officer }

class ChatMessage {
  final String text;
  final ChatSender sender;
  final DateTime timestamp;

  const ChatMessage({required this.text, required this.sender, required this.timestamp});
}

class ExtensionOfficer {
  final String name;
  final String specialty;
  final String county;
  final bool isOnline;
  final double rating;

  const ExtensionOfficer({
    required this.name,
    required this.specialty,
    required this.county,
    required this.isOnline,
    required this.rating,
  });
}
