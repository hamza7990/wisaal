/// Who is speaking. "You" is the deaf or hard-of-hearing person.
enum Turn { you, they }

/// How the person is typing: keyboard, voice or sign.
enum Modality { text, speech, sign }

/// State of a device permission (microphone or camera).
enum MediaAccess { idle, requesting, granted, denied }

/// Which list a manager screen edits.
enum ManagerKind { quick, context }

class Message {
  const Message({required this.side, required this.text});

  final Turn side;
  final String text;
}

class Entry {
  const Entry({required this.id, required this.text});

  final String id;
  final String text;
}

extension TurnLabel on Turn {
  String get label => this == Turn.you ? 'You' : 'They';
}

extension ModalityLabel on Modality {
  String get label => switch (this) {
    Modality.text => 'Text',
    Modality.speech => 'Speech',
    Modality.sign => 'Sign',
  };
}
