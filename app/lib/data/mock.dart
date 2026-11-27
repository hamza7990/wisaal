import 'models.dart';

/// The conversation shown when the app opens.
const List<Message> mockConversation = [
  Message(side: Turn.they, text: 'Hi, how can I help you today?'),
  Message(
    side: Turn.you,
    text: 'Hi. I am deaf, I will type. I need something for a sore throat.',
  ),
  Message(
    side: Turn.they,
    text: 'Sure. Is it a dry throat, or do you have a cough too?',
  ),
  Message(side: Turn.you, text: 'Dry. No cough. Since yesterday.'),
  Message(
    side: Turn.they,
    text: 'These lozenges work well. Take one every three hours.',
  ),
];

/// Statement suggestions offered in the Text modality.
const List<String> mockSuggestions = [
  'I have a slight fever',
  'No, I have no allergies',
];

/// Seed data for the Quick statements manager.
Map<String, List<Entry>> seedQuickGroups() => {
  'About me': const [
    Entry(id: 'about-1', text: 'I am deaf, I will type'),
    Entry(id: 'about-2', text: 'Can you write it down please?'),
    Entry(id: 'about-3', text: 'Please face me when you speak.'),
    Entry(id: 'about-4', text: 'Please get my attention before speaking.'),
  ],
  'At the pharmacy': const [
    Entry(id: 'pharmacy-1', text: 'Do I need a prescription?'),
    Entry(id: 'pharmacy-2', text: 'How many times a day?'),
    Entry(id: 'pharmacy-3', text: 'Can I take it with food?'),
    Entry(id: 'pharmacy-4', text: 'Does it have side effects?'),
    Entry(id: 'pharmacy-5', text: 'Is there a cheaper option?'),
  ],
  'Emergencies': const [],
  'Directions': const [
    Entry(id: 'directions-1', text: 'Where is the nearest station?'),
    Entry(id: 'directions-2', text: 'Please show me on the map.'),
    Entry(id: 'directions-3', text: 'Which way should I go?'),
    Entry(id: 'directions-4', text: 'Is it within walking distance?'),
  ],
  'Prescription details': const [
    Entry(id: 'prescription-1', text: 'When should I take this medicine?'),
    Entry(id: 'prescription-2', text: 'How should I store it?'),
  ],
};

const List<String> seedQuickRoots = [
  'About me',
  'At the pharmacy',
  'Emergencies',
  'Directions',
];

const Map<String, List<String>> seedQuickNested = {
  'At the pharmacy': ['Prescription details'],
};

/// Seed data for the Contexts manager.
Map<String, List<Entry>> seedContextGroups() => {
  'Health': const [
    Entry(id: 'health-1', text: 'Pharmacy'),
    Entry(id: 'health-2', text: 'Doctor'),
    Entry(id: 'health-3', text: 'Dentist'),
  ],
  'Travel': const [Entry(id: 'travel-1', text: 'Taxi')],
  'Money': const [Entry(id: 'money-1', text: 'Bank')],
  'Health services': const [
    Entry(id: 'health-service-1', text: 'Hospital'),
    Entry(id: 'health-service-2', text: 'Urgent care'),
  ],
};

const List<String> seedContextRoots = ['Health', 'Travel', 'Money'];

const Map<String, List<String>> seedContextNested = {
  'Health': ['Health services'],
};

/// Sign languages offered in Settings.
const List<String> signLanguages = ['ASL', 'BSL', 'Auslan'];

/// Stands in for the platform permission prompt in this UI build.
Future<MediaAccess> mockRequestAccess() async {
  await Future<void>.delayed(const Duration(milliseconds: 700));
  return MediaAccess.granted;
}
